import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_exception.dart';
import '../common/breadcrumb.dart';
import '../common/labelled_field.dart';
import '../common/main_button.dart';
import '../common/money.dart';
import '../common/outlined_section.dart';
import '../common/page_title.dart';
import '../common/question_step.dart';
import '../common/step_flow.dart';
import '../common/uuid.dart';
import 'loan_api.dart';
import 'loan_application_flow.dart';
import 'loan_labels.dart';
import 'loan_quote_rows.dart';
import 'member_picker.dart';

/// The state of [LoanApplicationFlow]: the step, what has been entered
/// and the sending.
class LoanApplicationFlowState extends State<LoanApplicationFlow> {
  static const _k = 'applyLoan';
  static const _titles = ['Member', 'Product and amount', 'Guarantors and purpose', 'Review'];
  static const double _progressMaxWidth = 640;
  static const double _formMaxWidth = 560;
  static const double _costWidth = 320;
  static const double _columnGap = 32;
  static const _productQuestion = 'Which loan, and how much?';

  int _step = 0;
  late PickedMember? _member = widget.member;
  String? _memberError;

  List<LoanProduct>? _products;
  Object? _productsError;
  LoanProduct? _product;
  final _amountForm = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _term = TextEditingController();

  final List<PickedMember> _guarantors = [];
  String? _guarantorError;
  final _purpose = TextEditingController();

  bool _submitting = false;
  bool _outcomeUnknown = false;

  /// The key sent with the application, and the details it was made for.
  String? _idempotencyKey;
  String? _keyedDetails;
  String? _submitError;
  LoanApplicationRecord? _sent;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _amount.dispose();
    _term.dispose();
    _purpose.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _productsError = null);
    try {
      final products = await widget.api.products();
      if (mounted) {
        setState(() => _products = products.where((p) => p.active).toList());
      }
    } catch (e) {
      if (mounted) setState(() => _productsError = e);
    }
  }

  Money? get _parsedAmount => Money.parse(_amount.text);
  int? get _parsedTerm => int.tryParse(_term.text);

  LoanQuote? get _quote {
    final product = _product, amount = _parsedAmount, term = _parsedTerm;
    if (product == null || amount == null || term == null || term < 1) return null;
    if (!amount.isPositive) return null;
    return LoanQuote.of(product, amount, term);
  }

  bool get _dirty => _member != widget.member || _product != null;

  void _next() {
    switch (_step) {
      case 0:
        final member = _member;
        if (member == null) {
          setState(() => _memberError = 'Choose the member the loan is for');
          return;
        }
        if (!member.active) {
          setState(() => _memberError = 'Only active members (ID verified) can '
              'get a loan; ${member.name} is ${member.status?.label.toLowerCase() ?? 'not active'}');
          return;
        }
      case 1:
        if (_product == null || !_amountForm.currentState!.validate()) {
          setState(() {});
          return;
        }
      case 2:
        final needed = _product!.guarantorsRequired;
        if (_guarantors.length != needed) {
          setState(() => _guarantorError = needed == 1
              ? '${_product!.name} needs 1 guarantor'
              : '${_product!.name} needs $needed guarantors');
          return;
        }
    }
    setState(() => _step++);
  }

  void _back() {
    if (_step == 0) {
      _leave();
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _leave() async {
    if (_dirty && _sent == null) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard this application?'),
          content: const Text("What you've entered so far won't be saved."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep editing'),
            ),
            TextButton(
              key: const Key('$_k.discard'),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard != true) return;
    }
    widget.onClose();
  }

  /// One key per application: kept while the details stay the same, so a
  /// retry resends it; new details get a new key.
  String _keyFor(NewLoanApplication application) {
    final details = jsonEncode(application.toJson());
    if (details != _keyedDetails) {
      _keyedDetails = details;
      _idempotencyKey = newUuid();
    }
    return _idempotencyKey!;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final purpose = _purpose.text.trim();
    final application = NewLoanApplication(
      memberId: _member!.id,
      productId: _product!.id,
      amount: _parsedAmount!,
      termMonths: _parsedTerm!,
      guarantorMemberIds: [for (final g in _guarantors) g.id],
      purpose: purpose.isEmpty ? null : purpose,
    );
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      final sent = await widget.api.apply(
        application,
        idempotencyKey: _keyFor(application),
      );
      if (mounted) setState(() => _sent = sent);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = loanErrorMessage(e, afterUnknownOutcome: _outcomeUnknown);
        if (e is ApiException && e.failure == ApiFailure.network) {
          _outcomeUnknown = true;
        }
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sent = _sent;
    final cost = sent == null && _step > 0 ? _quote : null;

    return ListView(
      key: const Key('$_k.page'),
      padding: const EdgeInsets.fromLTRB(32, 20, 32, 32),
      children: [
        Breadcrumb(
          parentKey: const Key('$_k.breadcrumb'),
          parentLabel: widget.closeLabel,
          currentLabel: 'Apply for a loan',
          onParent: sent == null ? _leave : widget.onClose,
        ),
        const SizedBox(height: 4),
        const PageTitle('Apply for a loan'),
        const SizedBox(height: 24),
        if (sent != null)
          Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _formMaxWidth),
              child: _sentView(sent),
            ),
          )
        else ...[
          Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _progressMaxWidth),
              child: StepIndicator(
                titles: _titles,
                current: _step,
                keyPrefix: _k,
              ),
            ),
          ),
          const SizedBox(height: 28),
          // Chosen design 13 B: the step on the left, what it would cost
          // beside it once there's an amount and a term.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _formMaxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      switch (_step) {
                        0 => _memberStep(),
                        1 => _productStep(),
                        2 => _guarantorStep(),
                        _ => _reviewStep(),
                      },
                      const SizedBox(height: 24),
                      _buttons(),
                    ],
                  ),
                ),
              ),
              if (cost != null) ...[
                const SizedBox(width: _columnGap),
                SizedBox(
                  width: _costWidth,
                  child: OutlinedSection(
                    key: const Key('$_k.cost'),
                    title: 'What it would cost',
                    child: LoanQuoteRows(
                      quote: cost,
                      keyPrefix: _step == _titles.length - 1
                          ? '$_k.reviewQuote'
                          : '$_k.quote',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buttons() {
    final last = _step == _titles.length - 1;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          key: const Key('$_k.back'),
          onPressed: _submitting ? null : _back,
          child: Text(_step == 0 ? 'Cancel' : 'Back'),
        ),
        const SizedBox(width: 12),
        MainButton(
          key: const Key('$_k.next'),
          onPressed: _submitting ? null : (last ? _submit : _next),
          child: !last
              ? const Text('Next')
              : _submitting
                  ? SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    )
                  : const Text('Send application'),
        ),
      ],
    );
  }

  Widget _memberStep() {
    final member = _member;
    return QuestionStep(
      key: const Key('$_k.member'),
      question: 'Who is the loan for?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (member != null)
            ListTile(
              key: const Key('$_k.chosenMember'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline),
              title: Text(member.name),
              subtitle: Text([
                if (member.status != null) member.status!.label,
                if (member.detail != null && member.detail!.isNotEmpty) member.detail!,
              ].join(' · ')),
              trailing: TextButton(
                key: const Key('$_k.changeMember'),
                onPressed: () => setState(() {
                  _member = null;
                  _memberError = null;
                }),
                child: const Text('Change'),
              ),
            )
          else
            MemberPicker(
              api: widget.memberApi,
              keyPrefix: '$_k.memberSearch',
              onPicked: (m) => setState(() {
                _member = m;
                _memberError = null;
              }),
            ),
          if (_memberError != null) ...[
            const SizedBox(height: 8),
            ErrorBanner(key: const Key('$_k.memberError'), message: _memberError!),
          ],
        ],
      ),
    );
  }

  Widget _productStep() {
    final products = _products;
    final product = _product;

    if (products == null) {
      return QuestionStep(
        question: _productQuestion,
        child: _productsError == null
            ? const Center(child: CircularProgressIndicator())
            : ErrorBanner(
                message: loanErrorMessage(_productsError!),
                actionLabel: 'Try again',
                onAction: _loadProducts,
              ),
      );
    }

    return Form(
      key: _amountForm,
      child: QuestionStep(
        key: const Key('$_k.product'),
        question: _productQuestion,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (products.isEmpty)
              const InfoNote(text: 'No loan products are offered at the moment.')
            else
              LabelledField(
                label: 'Loan product',
                child: DropdownButtonFormField<int>(
                  key: const Key('$_k.productChoice'),
                  initialValue: product?.id,
                  items: [
                    for (final p in products)
                      DropdownMenuItem(value: p.id, child: Text(p.name)),
                  ],
                  validator: (_) => _product == null ? 'Choose a product' : null,
                  onChanged: (id) => setState(() {
                    _product = products.where((p) => p.id == id).firstOrNull;
                    _guarantors.clear();
                    _guarantorError = null;
                  }),
                ),
              ),
            if (product != null) ...[
              const SizedBox(height: 8),
              Text(
                '${product.rateLabel}, flat · ${product.minAmount} to '
                '${product.maxAmount} · up to ${product.maxTermMonths} months · '
                '${product.feeLabel} · '
                '${product.guarantorsRequired == 0 ? 'no guarantors' : '${product.guarantorsRequired} guarantor(s)'}',
                key: const Key('$_k.productTerms'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LabelledField(
                      label: 'Amount (GH₵)',
                      child: TextFormField(
                        key: const Key('$_k.amount'),
                        controller: _amount,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final m = Money.parse(v ?? '');
                          if (m == null || !m.isPositive) return 'Enter an amount';
                          if (m < product.minAmount || m > product.maxAmount) {
                            return 'Between ${product.minAmount} and ${product.maxAmount}';
                          }
                          if (product.feeFor(m) >= m) {
                            return 'The processing fee would take the whole loan';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabelledField(
                      label: 'Term (months)',
                      child: TextFormField(
                        key: const Key('$_k.term'),
                        controller: _term,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 1 || n > product.maxTermMonths) {
                            return '1 to ${product.maxTermMonths} months';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _guarantorStep() {
    final product = _product!;
    final needed = product.guarantorsRequired;
    return QuestionStep(
      key: const Key('$_k.guarantors'),
      question: needed == 0 ? 'What is the loan for?' : 'Who will guarantee it?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            needed == 0
                ? '${product.name} needs no guarantors.'
                : '${product.name} needs $needed guarantor${needed == 1 ? '' : 's'}: '
                    'other active members. They are recorded with the loan.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          for (final g in _guarantors)
            ListTile(
              key: Key('$_k.guarantor.${g.id}'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline),
              title: Text(g.name),
              subtitle: g.detail == null || g.detail!.isEmpty ? null : Text(g.detail!),
              trailing: IconButton(
                tooltip: 'Remove',
                onPressed: () => setState(() => _guarantors.remove(g)),
                icon: const Icon(Icons.close),
              ),
            ),
          if (_guarantors.length < needed) ...[
            const SizedBox(height: 8),
            MemberPicker(
              api: widget.memberApi,
              keyPrefix: '$_k.guarantorSearch',
              label: 'Find a guarantor',
              onPicked: (m) {
                String? problem;
                if (m.id == _member!.id) {
                  problem = "A member can't guarantee their own loan";
                } else if (_guarantors.any((g) => g.id == m.id)) {
                  problem = '${m.name} is already a guarantor';
                } else if (!m.active) {
                  problem = '${m.name} is not an active member';
                }
                setState(() {
                  _guarantorError = problem;
                  if (problem == null) _guarantors.add(m);
                });
              },
            ),
          ],
          if (_guarantorError != null) ...[
            const SizedBox(height: 8),
            ErrorBanner(key: const Key('$_k.guarantorError'), message: _guarantorError!),
          ],
          const SizedBox(height: 16),
          LabelledField(
            label: 'Purpose (optional)',
            child: TextField(
              key: const Key('$_k.purpose'),
              controller: _purpose,
              maxLength: 500,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewStep() {
    final quote = _quote!;
    final error = _submitError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionStep(
          key: const Key('$_k.review'),
          question: 'Is everything right?',
          hint: 'Check the application before you send it.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReviewSection(
                title: 'Member',
                keyPrefix: '$_k.review.member',
                onEdit: () => setState(() => _step = 0),
                rows: [('Member', _member!.name)],
              ),
              ReviewSection(
                title: 'Loan',
                keyPrefix: '$_k.review.loan',
                onEdit: () => setState(() => _step = 1),
                rows: [
                  ('Product', _product!.name),
                  ('Amount', quote.amount.toString()),
                  ('Term', quote.months == 1 ? '1 month' : '${quote.months} months'),
                ],
              ),
              ReviewSection(
                title: 'Guarantors and purpose',
                keyPrefix: '$_k.review.guarantors',
                onEdit: () => setState(() => _step = 2),
                rows: [
                  (
                    'Guarantors',
                    _guarantors.isEmpty ? 'None' : _guarantors.map((g) => g.name).join(', '),
                  ),
                  ('Purpose', _purpose.text.trim().isEmpty ? '—' : _purpose.text.trim()),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const InfoNote(
          text: 'A manager approves or rejects the application. '
              'Approval pays the loan into the member\'s savings or current '
              'account, less the processing fee, and repayments are taken '
              'from it each month.',
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          ErrorBanner(key: const Key('$_k.error'), message: error),
        ],
      ],
    );
  }

  Widget _sentView(LoanApplicationRecord sent) {
    return QuestionStep(
      key: const Key('$_k.sent'),
      question: 'Application sent',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${sent.memberName}'s application for "
            '${amountAndTerm(sent.requestedAmount, sent.termMonths)} '
            '(${sent.productName}) is waiting for a manager.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          MainButton(
            key: const Key('$_k.done'),
            onPressed: widget.onClose,
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
