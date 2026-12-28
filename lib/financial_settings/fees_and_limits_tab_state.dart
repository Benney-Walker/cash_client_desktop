import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_exception.dart';
import '../api/error_codes.dart';
import '../common/brand_switch.dart';
import '../common/dates.dart';
import '../common/error_banner.dart';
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
  bool _feeEnabled = false;
  bool _feePercentage = false;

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
    _feeEnabled = settings.withdrawalFeeEnabled;
    _feePercentage = settings.withdrawalFeePercentage;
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
    if (current == null || _saving || !_form.currentState!.validate()) {
      return;
    }
    final changed = FinancialSettings(
      initialShareAmount: Money.parse(_share.text)!,
      minFirstDeposit: Money.parse(_firstDeposit.text)!,
      withdrawalMinBalance: Money.parse(_minBalance.text)!,
      withdrawalDailyLimit: Money.parse(_dailyLimit.text)!,
      withdrawalFeeEnabled: _feeEnabled,
      withdrawalFeePercentage: _feePercentage,
      withdrawalFeeHundredths: Money.parse(_fee.text)!.pesewas,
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

  String? _feeProblem(String? text) {
    final value = Money.parse(text ?? '');
    if (value == null) {
      return _feePercentage
          ? 'Enter a percentage, like 1.5'
          : 'Enter an amount, like 2 or 2.50';
    }
    if (_feePercentage && value.pesewas > _maxPercentHundredths) {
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

  Widget _withdrawalsCard() => OutlinedSection(
        title: 'Withdrawals',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: Text('Withdrawal fee')),
                BrandSwitch(
                  key: const Key('$_k.feeEnabled'),
                  value: _feeEnabled,
                  onChanged: (on) => setState(() => _feeEnabled = on),
                ),
              ],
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
              selected: {_feePercentage},
              showSelectedIcon: false,
              onSelectionChanged: _feeEnabled
                  ? (selected) =>
                      setState(() => _feePercentage = selected.single)
                  : null,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _field(
                  key: 'fee',
                  label: _feePercentage
                      ? 'Fee (% of the amount)'
                      : 'Fee per withdrawal',
                  controller: _fee,
                  prefix: _feePercentage ? null : 'GH₵ ',
                  suffix: _feePercentage ? '%' : null,
                  enabled: _feeEnabled,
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
