import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_exception.dart';
import '../api/error_codes.dart';
import '../common/main_button.dart';
import '../common/panel_section.dart';
import '../common/step_flow.dart';
import '../reports/statement_dialog.dart';
import 'kyc_document_fields.dart';
import 'label_value.dart';
import 'load_failed.dart';
import 'member_api.dart';
import 'member_details_pane.dart';
import 'member_models.dart';
import 'member_status_style.dart';

/// The state of [MemberDetailsPane].
class MemberDetailsPaneState extends State<MemberDetailsPane> {
  static const _k = 'memberDetails';

  MemberProfile? _member;
  Object? _loadError;
  bool _loading = true;

  MemberKyc? _kyc;
  Object? _kycError;

  bool _uploading = false;
  bool _sending = false;
  String? _uploadError;
  bool _uploadOutcomeUnknown = false;
  bool _justUploaded = false;
  final _formKey = GlobalKey<FormState>();
  final _document = KycDocumentDraft();

  // Contact details.
  bool _editingContact = false;
  bool _savingContact = false;
  String? _contactError;
  String? _contactDone;
  final _contactForm = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _occupation = TextEditingController();

  /// An Agent's latest request for this member, or, for a Manager,
  /// a request waiting in Approvals.
  MemberUpdateRequestRecord? _request;

  @override
  void initState() {
    super.initState();
    _load();
    _loadKyc();
    _loadRequest();
  }

  @override
  void dispose() {
    _document.dispose();
    _phone.dispose();
    _address.dispose();
    _occupation.dispose();
    super.dispose();
  }

  /// Best effort: the card is extra information, so a failure just leaves
  /// it out.
  Future<void> _loadRequest() async {
    try {
      final MemberUpdateRequestRecord? request;
      if (widget.isManager) {
        final approvals = widget.approvalApi;
        if (approvals == null) return;
        final page = await approvals.listUpdates(
          MemberUpdateStatus.pending,
          size: MemberApi.myRequestsPageSize,
        );
        request =
            page.items.where((r) => r.memberId == widget.memberId).firstOrNull;
      } else {
        request = await widget.api.latestOwnRequest(widget.memberId);
      }
      if (mounted) setState(() => _request = request);
    } catch (_) {
      // Leave the card out.
    }
  }

  Future<void> _loadKyc() async {
    setState(() => _kycError = null);
    try {
      final kyc = await widget.api
          .fetchKyc(widget.memberId, signedInStaffId: widget.staffId);
      if (mounted) setState(() => _kyc = kyc);
    } catch (error) {
      if (mounted) setState(() => _kycError = error);
    }
  }

  void _startContact(MemberProfile member) {
    _phone.text = member.phoneNumber ?? '';
    _address.text = member.residentialAddress ?? '';
    _occupation.text = member.occupation ?? '';
    setState(() {
      _editingContact = true;
      _contactError = null;
      _contactDone = null;
    });
  }

  void _cancelContact() => setState(() {
        _editingContact = false;
        _contactError = null;
      });

  Future<void> _saveContact() async {
    if (_savingContact || !_contactForm.currentState!.validate()) return;
    final update = MemberContactUpdate(
      phoneNumber: _phone.text.trim(),
      residentialAddress: _address.text.trim(),
      occupation: _occupation.text.trim(),
    );
    setState(() {
      _savingContact = true;
      _contactError = null;
    });
    try {
      if (widget.isManager) {
        final member = await widget.api.updateContact(widget.memberId, update);
        if (!mounted) return;
        setState(() {
          _member = member;
          _contactDone = 'Contact details saved.';
        });
      } else {
        final request = await widget.api.requestUpdate(widget.memberId, update);
        if (!mounted) return;
        setState(() {
          _request = request;
          _contactDone = 'Change sent to a manager for approval.';
        });
      }
      setState(() => _editingContact = false);
    } catch (error) {
      if (mounted) setState(() => _contactError = memberUpdateErrorMessage(error));
    } finally {
      if (mounted) setState(() => _savingContact = false);
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final member = await widget.api.fetchMember(widget.memberId);
      if (mounted) setState(() => _member = member);
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _startUpload() => setState(() {
        _uploading = true;
        _uploadError = null;
        _justUploaded = false;
      });

  void _cancelUpload() => setState(() {
        _uploading = false;
        _uploadError = null;
        _document.clear();
      });

  Future<void> _upload() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    final document = _document.build();
    setState(() {
      _sending = true;
      _uploadError = null;
    });
    try {
      await widget.api.uploadKycDocument(
        memberId: widget.memberId,
        document: document,
      );
      _uploaded();
    } catch (error) {
      if (!mounted) return;
      if (_uploadOutcomeUnknown && _alreadySubmitted(error)) {
        // The attempt that lost its answer did reach the backend.
        _uploaded();
        return;
      }
      setState(() {
        if (error is ApiException && error.failure == ApiFailure.network) {
          _uploadOutcomeUnknown = true;
        }
        _uploadError = kycErrorMessage(error);
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _uploaded() {
    if (!mounted) return;
    setState(() {
      _uploading = false;
      _justUploaded = true;
      _uploadOutcomeUnknown = false;
      _document.clear();
    });
    _load();
    _loadKyc();
  }

  static bool _alreadySubmitted(Object error) =>
      error is ApiException && error.hasCode(ErrorCodes.kycAlreadySubmitted);

  @override
  Widget build(BuildContext context) {
    final member = _member;
    final error = _loadError;

    if (member == null && _loading) {
      return const Center(
        key: Key('$_k.loading'),
        child: CircularProgressIndicator(),
      );
    }
    if (member == null) {
      return LoadFailed(
        message: _loadErrorMessage(error),
        onRetry: _load,
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final status = member.status;
    final kyc = _kyc;

    return ListView(
      key: const Key('$_k.view'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                member.fullName,
                key: const Key('$_k.name'),
                style: textTheme.headlineSmall,
              ),
            ),
            if (widget.onClose != null)
              IconButton.outlined(
                key: const Key('$_k.close'),
                tooltip: 'Close details',
                onPressed: widget.onClose,
                icon: const Icon(Icons.close),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (status != null) membershipPill(status),
            if (kyc != null) kycPill(kyc.state, key: const Key('$_k.kycPill')),
          ],
        ),
        if (member.limited) ...[
          const SizedBox(height: 12),
          const InfoNote(
            key: Key('$_k.limited'),
            text: 'This member belongs to another branch, so only their '
                'name, phone number and accounts are shown.',
          ),
        ],
        const SizedBox(height: 16),
        PanelSection(
          key: const Key('$_k.details'),
          title: 'Details',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRows(context, member),
              ..._contactActions(context, member),
            ],
          ),
        ),
        if (_editingContact) ...[
          const SizedBox(height: 16),
          _contactCard(),
        ],
        if (_request != null) ...[
          const SizedBox(height: 16),
          _requestCard(context, _request!),
        ],
        const SizedBox(height: 16),
        PanelSection(
          key: const Key('$_k.accounts'),
          title: 'Accounts',
          child: _accounts(context, member),
        ),
        if (!member.limited) ...[
          const SizedBox(height: 16),
          _uploading ? _uploadCard() : _kycCard(context, kyc),
        ],
      ],
    );
  }

  String _loadErrorMessage(Object? error) {
    if (error is ApiException && error.failure == ApiFailure.notFound) {
      return "This member couldn't be found.";
    }
    if (error is ApiException) {
      return commonFailureMessage(error, action: 'view members');
    }
    return 'Something went wrong. Try again.';
  }

  Widget _detailRows(BuildContext context, MemberProfile member) {
    final registered = [
      if (member.registeredOn != null) isoDate(member.registeredOn!),
      if (member.registeredBy != null) 'by ${member.registeredBy}',
    ].join(' ');
    final rows = <(String, String?)>[
      ('Phone number', member.phoneNumber),
      ('Branch', member.branchName),
      (
        'Date of birth',
        member.dateOfBirth == null ? null : isoDate(member.dateOfBirth!),
      ),
      ('Occupation', member.occupation),
      ('Address', member.residentialAddress),
      ('Registered', registered.isEmpty ? null : registered),
    ];
    return Column(
      children: [
        for (final (label, value) in rows)
          if (value != null) LabelValue(label: label, value: value),
      ],
    );
  }

  List<Widget> _contactActions(BuildContext context, MemberProfile member) {
    final done = _contactDone;
    final waiting = !widget.isManager &&
        _request?.status == MemberUpdateStatus.pending;
    // Another branch's member is shown without address and occupation, and
    // a change replaces all three, so it isn't offered from that view.
    final offer = !member.limited && !_editingContact && !waiting;
    return [
      if (done != null) ...[
        const SizedBox(height: 12),
        StatusPill(
          key: const Key('$_k.contactDone'),
          label: done,
          tone: StatusTone.success,
        ),
      ],
      if (offer) ...[
        const SizedBox(height: 12),
        widget.isManager
            ? OutlinedButton.icon(
                key: const Key('$_k.editContact'),
                onPressed: () => _startContact(member),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit contact details'),
              )
            : OutlinedButton.icon(
                key: const Key('$_k.requestChange'),
                onPressed: () => _startContact(member),
                icon: const Icon(Icons.edit_note_outlined),
                label: const Text('Request a change'),
              ),
      ],
    ];
  }

  String? _required(String? value, String message) =>
      value == null || value.trim().isEmpty ? message : null;

  Widget _contactCard() {
    final error = _contactError;
    final admin = widget.isManager;
    return Form(
      key: _contactForm,
      child: PanelSection(
        key: const Key('$_k.contactForm'),
        title: admin ? 'Edit contact details' : 'Request a change',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('$_k.phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '0241234567',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter the phone number';
                }
                return MemberContactUpdate.phonePattern.hasMatch(value)
                    ? null
                    : 'Use 10 digits starting with 0';
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('$_k.address'),
              controller: _address,
              textCapitalization: TextCapitalization.words,
              decoration:
                  const InputDecoration(labelText: 'Residential address'),
              validator: (v) => _required(v, 'Enter the residential address'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('$_k.occupation'),
              controller: _occupation,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Occupation'),
              validator: (v) => _required(v, 'Enter the occupation'),
            ),
            const SizedBox(height: 12),
            InfoNote(
              text: admin
                  ? 'Saved at once. The member\'s name, date of birth and '
                      'branch can\'t be changed here.'
                  : 'A manager reviews the change before it\'s saved. '
                      'You\'ll see the outcome on this member.',
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              ErrorBanner(key: const Key('$_k.contactError'), message: error),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  key: const Key('$_k.cancelContact'),
                  onPressed: _savingContact ? null : _cancelContact,
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                MainButton(
                  key: const Key('$_k.saveContact'),
                  onPressed: _savingContact ? null : _saveContact,
                  child: _savingContact
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : Text(admin ? 'Save' : 'Send for approval'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _requestCard(BuildContext context, MemberUpdateRequestRecord r) {
    final textTheme = Theme.of(context).textTheme;
    final when = r.requestedAt == null ? null : dateAndTime(r.requestedAt!);

    if (widget.isManager) {
      return InfoNote(
        key: const Key('$_k.pendingForAdmin'),
        text: '${r.requestedBy ?? 'A staff member'} asked to change this '
            "member's contact details${when == null ? '' : ' on $when'}. "
            'Review it in Approvals, Member updates.',
      );
    }

    final pill = switch (r.status) {
      MemberUpdateStatus.pending => const StatusPill(
          label: 'Change waiting for approval', tone: StatusTone.warning),
      MemberUpdateStatus.approved => const StatusPill(
          label: 'Your change was approved', tone: StatusTone.success),
      MemberUpdateStatus.rejected => const StatusPill(
          label: 'Your change was rejected', tone: StatusTone.danger),
    };
    return PanelSection(
      key: const Key('$_k.request'),
      title: 'Your change request',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          pill,
          const SizedBox(height: 8),
          for (final (label, _, next) in r.changes)
            LabelValue(label: label, value: next ?? '—'),
          if (r.changes.isEmpty && r.status != MemberUpdateStatus.pending)
            for (final (label, value) in [
              ('Phone number', r.proposed.phoneNumber),
              ('Address', r.proposed.residentialAddress),
              ('Occupation', r.proposed.occupation),
            ])
              if (value != null) LabelValue(label: label, value: value),
          if (when != null) LabelValue(label: 'Sent', value: when),
          if (r.rejectionReason != null)
            LabelValue(label: 'Reason', value: r.rejectionReason!),
          if (r.status == MemberUpdateStatus.rejected) ...[
            const SizedBox(height: 4),
            Text(
              'You can send a new request with the details corrected.',
              style: textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _accounts(BuildContext context, MemberProfile member) {
    final textTheme = Theme.of(context).textTheme;
    if (member.accounts.isEmpty) {
      return Text('No accounts.', style: textTheme.bodyMedium);
    }
    return Column(
      children: [
        for (final account in member.accounts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 90,
                  child: Text(account.typeLabel, style: textTheme.titleSmall),
                ),
                Expanded(
                  child: Text(
                    account.accountNumber,
                    style: textTheme.bodyMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (account.status != null) accountPill(account.status!),
                if (widget.reportApi != null)
                  IconButton(
                    key: Key('$_k.statement.${account.accountNumber}'),
                    tooltip: 'Statement',
                    onPressed: () {
                      final now = DateTime.now();
                      showStatementDialog(
                        context,
                        api: widget.reportApi!,
                        accountNumber: account.accountNumber,
                        today: DateTime(now.year, now.month, now.day),
                      );
                    },
                    icon: const Icon(Icons.receipt_long_outlined),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _kycCard(BuildContext context, MemberKyc? kyc) {
    final textTheme = Theme.of(context).textTheme;
    final kycError = _kycError;

    final String text;
    if (kycError != null) {
      text = _kycErrorText(kycError);
    } else if (kyc == null) {
      text = 'Loading the ID status…';
    } else {
      text = switch (kyc.state) {
        KycState.notSubmitted => 'No ID document yet. The member\'s '
            'accounts stay inactive until one is uploaded and verified.',
        KycState.underReview =>
          'The ID document is being reviewed.',
        KycState.verified => 'The ID document has been verified.',
        KycState.rejected => 'The ID document was rejected.',
      };
    }

    return PanelSection(
      key: const Key('$_k.kyc'),
      title: 'ID document',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_justUploaded) ...[
            const StatusPill(
              key: Key('$_k.uploaded'),
              label: 'ID document sent for verification',
              tone: StatusTone.success,
            ),
            const SizedBox(height: 12),
          ],
          Text(
            text,
            key: const Key('$_k.kycText'),
            style: textTheme.bodyMedium,
          ),
          if (kycError != null && !_isOtherBranch(kycError))
            TextButton.icon(
              key: const Key('$_k.retryKyc'),
              onPressed: _loadKyc,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          if (kyc?.documentType != null)
            LabelValue(label: 'Document', value: kyc!.documentType!.label),
          if (kyc?.rejectionReason != null)
            LabelValue(label: 'Reason', value: kyc!.rejectionReason!),
          if (kyc != null &&
              kyc.state == KycState.rejected &&
              !kyc.canUpload) ...[
            const SizedBox(height: 8),
            Text(
              'Only the staff member who registered this member can upload '
              'a new one.',
              style: textTheme.bodySmall,
            ),
          ],
          if (kyc != null && kyc.canUpload) ...[
            const SizedBox(height: 16),
            MainButton(
              key: const Key('$_k.upload'),
              onPressed: _startUpload,
              child: Text(kyc.state == KycState.rejected
                  ? 'Upload a new ID document'
                  : 'Upload ID document'),
            ),
          ],
        ],
      ),
    );
  }

  static bool _isOtherBranch(Object error) =>
      error is ApiException &&
      error.hasCode(ErrorCodes.memberNotInYourBranch);

  String _kycErrorText(Object error) {
    if (_isOtherBranch(error)) {
      return "This member is from another branch, so only their branch's "
          'staff and managers can see their ID document.';
    }
    if (error is ApiException) {
      return commonFailureMessage(error, action: 'view ID documents');
    }
    return "The ID status couldn't be loaded. Try again.";
  }

  Widget _uploadCard() {
    final error = _uploadError;
    return Form(
      key: _formKey,
      child: PanelSection(
        key: const Key('$_k.uploadForm'),
        title: 'Upload ID document',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KycDocumentFields(
              draft: _document,
              keyPrefix: _k,
              pickImage: widget.pickImage,
              acceptDrops: widget.acceptDrops,
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              ErrorBanner(key: const Key('$_k.uploadError'), message: error),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  key: const Key('$_k.cancelUpload'),
                  onPressed: _sending ? null : _cancelUpload,
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                MainButton(
                  key: const Key('$_k.sendUpload'),
                  onPressed: _sending ? null : _upload,
                  child: _sending
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text('Uploading…'),
                          ],
                        )
                      : const Text('Upload ID document'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
