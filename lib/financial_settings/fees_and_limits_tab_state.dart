import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_exception.dart';
import '../api/error_codes.dart';
import '../common/dates.dart';
import '../common/error_banner.dart';
import '../common/info_note.dart';
import '../common/labelled_field.dart';
import '../common/main_button.dart';
import '../common/money.dart';
import '../common/outlined_section.dart';
import '../common/status_pill.dart';
import '../common/status_tone.dart';
import 'fees_and_limits_tab.dart';
import 'financial_settings.dart';
import 'financial_settings_error_message.dart';

/// The state of [FeesAndLimitsTab]: the settings read, the fields and the
/// save.
class FeesAndLimitsTabState extends State<FeesAndLimitsTab> {
  static const _k = 'feesAndLimits';
  static const double _fieldWidth = 260;
  static const _maxPercentHundredths = 10000;
  static const _maxMembershipMonths = 600;

  FinancialSettings? _settings;
  Object? _loadError;
  bool _loading = true;

  final _form = GlobalKey<FormState>();
  final _fee = TextEditingController();
  final _minBalance = TextEditingController();
  final _dailyLimit = TextEditingController();
  final _share = TextEditingController();
  final _firstDeposit = TextEditingController();
  final _months = TextEditingController();
  bool? _feeEnabled;
  bool? _feePercentage;

  /// Set by a Save, so an unmade fee choice shows its message.
  bool _triedSave = false;

  bool _saving = false;
  Object? _saveError;
  bool _justSaved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in [
      _fee,
      _minBalance,
      _dailyLimit,
      _share,
      _firstDeposit,
      _months,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
      _saveError = null;
      _justSaved = false;
    });
    try {
      final settings = await widget.api.fetch();
      if (!mounted) return;
      setState(() => _show(settings));
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Puts [settings] in the fields; call inside setState.
  void _show(FinancialSettings settings) {
    _settings = settings;
    _triedSave = false;
    _feeEnabled = settings.withdrawalFeeEnabled;
    _feePercentage = settings.withdrawalFeePercentage;
    if (!settings.configured) {
      // Never saved: the backend's zeros are placeholders, not choices.
      for (final controller in [
        _fee,
        _minBalance,
        _dailyLimit,
        _share,
        _firstDeposit,
        _months,
      ]) {
        controller.clear();
      }
      return;
    }
    _fee.text = _hundredthsText(settings.withdrawalFeeHundredths);
    _minBalance.text = _moneyText(settings.withdrawalMinBalance);
    _dailyLimit.text = _moneyText(settings.withdrawalDailyLimit);
    _share.text = _moneyText(settings.initialShareAmount);
    _firstDeposit.text = _moneyText(settings.minFirstDeposit);
    _months.text = '${settings.loanMinMembershipMonths}';
  }

  static String _moneyText(Money amount) => amount.plain.replaceAll(',', '');

  static String _hundredthsText(int hundredths) =>
      _moneyText(Money.pesewas(hundredths));

  Future<void> _save() async {
    final current = _settings;
    if (current == null || _saving) return;
    setState(() => _triedSave = true);
    final fieldsValid = _form.currentState!.validate();
    if (!fieldsValid || _feeChoiceMissing || _feeTypeMissing) return;
    final feeOn = _feeEnabled == true;
    final changed = FinancialSettings(
      initialShareAmount: Money.parse(_share.text)!,
      minFirstDeposit: Money.parse(_firstDeposit.text)!,
      withdrawalMinBalance: Money.parse(_minBalance.text)!,
      withdrawalDailyLimit: Money.parse(_dailyLimit.text)!,
      withdrawalFeeEnabled: feeOn,
      // With the fee off its type and value are kept but not charged; a
      // never-chosen type is sent as a fixed amount of 0.
      withdrawalFeePercentage: _feePercentage ?? false,
      withdrawalFeeHundredths: Money.parse(_fee.text)?.pesewas ?? 0,
      loanMinMembershipMonths: int.parse(_months.text),
      version: current.version,
    );
    setState(() {
      _saving = true;
      _saveError = null;
      _justSaved = false;
    });
    try {
      final saved = await widget.api.save(changed);
      if (!mounted) return;
      setState(() {
        _show(saved);
        _justSaved = true;
      });
      widget.onSaved?.call(saved);
    } catch (error) {
      if (mounted) setState(() => _saveError = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _amount(String? text, {bool mustBePositive = false}) {
    final amount = Money.parse(text ?? '');
    if (amount == null) return 'Enter an amount, like 20 or 20.50';
    if (mustBePositive && !amount.isPositive) return 'Must be more than 0';
    return null;
  }

  bool get _feeChoiceMissing => _feeEnabled == null;

  bool get _feeTypeMissing => _feeEnabled == true && _feePercentage == null;

  String? _feeProblem(String? text) {
    if (_feeEnabled != true) return null;
    final value = Money.parse(text ?? '');
    if (value == null) {
      return _feePercentage == true
          ? 'Enter a percentage, like 1.5'
          : 'Enter an amount, like 2 or 2.50';
    }
    if (_feePercentage == true && value.pesewas > _maxPercentHundredths) {
      return "Can't be more than 100%";
    }
    return null;
  }

  String? _firstDepositProblem(String? text) {
    final problem = _amount(text);
    if (problem != null) return problem;
    final share = Money.parse(_share.text);
    if (share != null && Money.parse(text!)! < share) {
      return "Can't be less than the share amount";
    }
    return null;
  }

  String? _monthsProblem(String? text) {
    final months = int.tryParse(text ?? '');
    if (months == null || months < 0 || months > _maxMembershipMonths) {
      return 'Months: 0 to $_maxMembershipMonths';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    final loadError = _loadError;
    if (settings == null && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (settings == null) {
      return _loadFailed(context, loadError);
    }
    return Form(
      key: _form,
      child: ListView(
        key: const Key(_k),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (!settings.configured) ...[
            const InfoNote(
              key: Key('$_k.notSet'),
              text: "These settings haven't been set yet. Nothing can be "
                  'recorded until a manager saves them: choose every value, '
                  'then save.',
            ),
            const SizedBox(height: 16),
          ],
          _withdrawalsCard(),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(width: _fieldWidth * 2 + 64, child: _newMembersCard()),
              SizedBox(width: _fieldWidth + 48, child: _loansCard()),
            ],
          ),
          const SizedBox(height: 16),
          ..._saveRow(context, settings),
        ],
      ),
    );
  }

  Widget _loadFailed(BuildContext context, Object? error) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      key: const Key('$_k.loadError'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          error == null ? '' : financialSettingsErrorMessage(error),
          style: TextStyle(color: scheme.error),
        ),
        TextButton.icon(
          key: const Key('$_k.retry'),
          onPressed: _load,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    );
  }

  Widget _field({
    required String key,
    required String label,
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
    String? prefix,
    String? suffix,
    bool enabled = true,
    bool wholeNumber = false,
  }) =>
      SizedBox(
        width: _fieldWidth,
        child: LabelledField(
          label: label,
          child: TextFormField(
            key: Key('$_k.$key'),
            controller: controller,
            enabled: enabled,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(wholeNumber ? r'[0-9]' : r'[0-9.,]'),
              ),
            ],
            decoration: InputDecoration(
              prefixText: prefix,
              suffixText: suffix,
            ),
            validator: validator,
          ),
        ),
      );

  Widget _choiceMissing(String key, String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          text,
          key: Key('$_k.$key'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontSize: 12,
          ),
        ),
      );

  Widget _withdrawalsCard() => OutlinedSection(
        title: 'Withdrawals',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Withdrawal fee'),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              key: const Key('$_k.feeEnabled'),
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Charge a fee', key: Key('$_k.feeEnabled.on')),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('No fee', key: Key('$_k.feeEnabled.off')),
                ),
              ],
              selected: {?_feeEnabled},
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              onSelectionChanged: (selected) => setState(
                () => _feeEnabled = selected.isEmpty ? null : selected.single,
              ),
            ),
            if (_triedSave && _feeChoiceMissing)
              _choiceMissing(
                'feeEnabledMissing',
                'Choose whether withdrawals carry a fee',
              ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              key: const Key('$_k.feeType'),
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Fixed amount', key: Key('$_k.feeType.flat')),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(
                    'Percentage',
                    key: Key('$_k.feeType.percentage'),
                  ),
                ),
              ],
              selected: {?_feePercentage},
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              onSelectionChanged: _feeEnabled == true
                  ? (selected) => setState(
                        () => _feePercentage =
                            selected.isEmpty ? null : selected.single,
                      )
                  : null,
            ),
            if (_triedSave && _feeTypeMissing)
              _choiceMissing(
                'feeTypeMissing',
                'Choose a fixed amount or a percentage',
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _field(
                  key: 'fee',
                  label: _feePercentage == true
                      ? 'Fee (% of the amount)'
                      : 'Fee per withdrawal',
                  controller: _fee,
                  prefix: _feePercentage == true ? null : 'GH₵ ',
                  suffix: _feePercentage == true ? '%' : null,
                  enabled: _feeEnabled == true,
                  validator: _feeProblem,
                ),
                _field(
                  key: 'minBalance',
                  label: 'Minimum balance after a withdrawal',
                  controller: _minBalance,
                  prefix: 'GH₵ ',
                  validator: _amount,
                ),
                _field(
                  key: 'dailyLimit',
                  label: 'Daily limit per account',
                  controller: _dailyLimit,
                  prefix: 'GH₵ ',
                  validator: (text) => _amount(text, mustBePositive: true),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _newMembersCard() => OutlinedSection(
        title: 'New members',
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            _field(
              key: 'share',
              label: 'Share amount from the first deposit',
              controller: _share,
              prefix: 'GH₵ ',
              validator: _amount,
            ),
            _field(
              key: 'firstDeposit',
              label: 'Minimum first deposit',
              controller: _firstDeposit,
              prefix: 'GH₵ ',
              validator: _firstDepositProblem,
            ),
          ],
        ),
      );

  Widget _loansCard() => OutlinedSection(
        title: 'Loans',
        child: _field(
          key: 'months',
          label: 'Months a member waits before a loan',
          controller: _months,
          wholeNumber: true,
          validator: _monthsProblem,
        ),
      );

  List<Widget> _saveRow(BuildContext context, FinancialSettings settings) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _saveError;
    final updatedAt = settings.updatedAt;
    final updatedBy = settings.updatedBy;
    final changedLine = [
      if (updatedAt != null) 'Last changed ${dateAndTime(updatedAt)}',
      if (updatedBy != null) 'by $updatedBy',
    ].join(' ');
    final conflict =
        error is ApiException && error.hasCode(ErrorCodes.settingsChanged);

    return [
      if (error != null) ...[
        ErrorBanner(
          key: const Key('$_k.saveError'),
          message: financialSettingsErrorMessage(error, saving: true),
          actionLabel: conflict ? 'Reload' : null,
          actionKey: const Key('$_k.reload'),
          onAction: conflict ? _load : null,
        ),
        const SizedBox(height: 12),
      ],
      Row(
        children: [
          if (_justSaved)
            const StatusPill(
              key: Key('$_k.saved'),
              label: 'Settings saved',
              tone: StatusTone.success,
            ),
          if (_justSaved && changedLine.isNotEmpty) const SizedBox(width: 12),
          Expanded(
            child: Text(
              changedLine,
              key: const Key('$_k.changed'),
              style: textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          MainButton(
            key: const Key('$_k.save'),
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save changes'),
          ),
        ],
      ),
    ];
  }
}
