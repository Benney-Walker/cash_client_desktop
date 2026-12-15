import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/gradient_button.dart';
import '../common/money.dart';
import '../common/outlined_section.dart';
import '../common/step_flow.dart';
import 'loan_api.dart';
import 'product_form.dart';

/// The state of [ProductForm]: the fields and the save.
class ProductFormState extends State<ProductForm> {
  static const _k = 'productForm';

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name ?? '');
  late final _rate = TextEditingController(
    text: widget.product == null ? '' : _hundredthsText(widget.product!.ratePercentHundredths),
  );
  late final _min = TextEditingController(text: _moneyText(widget.product?.minAmount));
  late final _max = TextEditingController(text: _moneyText(widget.product?.maxAmount));
  late final _term =
      TextEditingController(text: widget.product?.maxTermMonths.toString() ?? '');
  late LoanFeeType _feeType = widget.product?.feeType ?? LoanFeeType.flat;
  late final _fee = TextEditingController(
    text: widget.product == null ? '0' : _hundredthsText(widget.product!.feeValue),
  );
  late final _guarantors =
      TextEditingController(text: widget.product?.guarantorsRequired.toString() ?? '0');
  late bool _active = widget.product?.active ?? true;
  bool _saving = false;
  String? _error;

  static String _moneyText(Money? m) => m == null ? '' : m.plain.replaceAll(',', '');
  static String _hundredthsText(int h) =>
      (h % 100 == 0) ? '${h ~/ 100}' : (h / 100).toStringAsFixed(2);

  @override
  void dispose() {
    for (final c in [_name, _rate, _min, _max, _term, _fee, _guarantors]) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _toHundredths(String text) {
    final m = Money.parse(text);
    return m?.pesewas;
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final draft = LoanProductDraft(
      name: _name.text.trim(),
      ratePercentHundredths: _toHundredths(_rate.text)!,
      minAmount: Money.parse(_min.text)!,
      maxAmount: Money.parse(_max.text)!,
      maxTermMonths: int.parse(_term.text),
      feeType: _feeType,
      feeValue: _toHundredths(_fee.text)!,
      guarantorsRequired: int.parse(_guarantors.text),
      active: _active,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final product = widget.product;
      final saved = product == null
          ? await widget.api.createProduct(draft)
          : await widget.api.updateProduct(product.id, draft);
      if (mounted) widget.onSaved(saved, added: product == null);
    } catch (e) {
      if (mounted) setState(() => _error = loanErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _amount(String? v, {bool allowZero = false}) {
    final m = Money.parse(v ?? '');
    if (m == null) return 'Enter an amount, like 500 or 500.50';
    if (!allowZero && !m.isPositive) return 'Must be more than 0';
    return null;
  }

  String? _whole(String? v, int min, int max, String what) {
    final n = int.tryParse(v ?? '');
    if (n == null || n < min || n > max) return '$what: $min to $max';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final decimals = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];
    final digits = [FilteringTextInputFormatter.digitsOnly];

    return Form(
      key: _form,
      child: ListView(
        key: const Key(_k),
        children: [
          OutlinedSection(
            title: widget.product == null ? 'New product' : 'Edit ${widget.product!.name}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('$_k.name'),
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Name'),
                  maxLength: 100,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Enter a name' : null,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('$_k.rate'),
                        controller: _rate,
                        inputFormatters: decimals,
                        decoration: const InputDecoration(
                          labelText: 'Interest, % a year (flat)',
                        ),
                        validator: (v) {
                          final h = _toHundredths(v ?? '');
                          if (h == null) return 'Enter a rate, like 24 or 24.5';
                          if (h >= 100000) return 'Must be below 1000%';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('$_k.term'),
                        controller: _term,
                        inputFormatters: digits,
                        decoration:
                            const InputDecoration(labelText: 'Longest term (months)'),
                        validator: (v) => _whole(v, 1, 360, 'Months'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('$_k.min'),
                        controller: _min,
                        inputFormatters: decimals,
                        decoration: const InputDecoration(labelText: 'Smallest loan (GH₵)'),
                        validator: _amount,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('$_k.max'),
                        controller: _max,
                        inputFormatters: decimals,
                        decoration: const InputDecoration(labelText: 'Largest loan (GH₵)'),
                        validator: (v) {
                          final problem = _amount(v);
                          if (problem != null) return problem;
                          final min = Money.parse(_min.text);
                          if (min != null && Money.parse(v!)! < min) {
                            return "Can't be less than the smallest loan";
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<LoanFeeType>(
                        key: const Key('$_k.feeType'),
                        initialValue: _feeType,
                        decoration: const InputDecoration(labelText: 'Processing fee'),
                        items: [
                          for (final t in LoanFeeType.values)
                            DropdownMenuItem(value: t, child: Text(t.label)),
                        ],
                        onChanged: (t) => setState(() => _feeType = t ?? _feeType),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('$_k.fee'),
                        controller: _fee,
                        inputFormatters: decimals,
                        decoration: InputDecoration(
                          labelText: _feeType == LoanFeeType.flat
                              ? 'Fee (GH₵, 0 for none)'
                              : 'Fee (% of the loan)',
                        ),
                        validator: (v) => _amount(v, allowZero: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('$_k.guarantors'),
                  controller: _guarantors,
                  inputFormatters: digits,
                  decoration: const InputDecoration(
                    labelText: 'Guarantors needed (0 for none)',
                  ),
                  validator: (v) => _whole(v, 0, 10, 'Guarantors'),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  key: const Key('$_k.active'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Offered to members'),
                  subtitle: const Text(
                    "Switched off, it can't be applied for or approved.",
                  ),
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  ErrorBanner(key: const Key('$_k.error'), message: error),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      key: const Key('$_k.cancel'),
                      onPressed: _saving ? null : widget.onCancel,
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    GradientButton(
                      key: const Key('$_k.save'),
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Saving…' : 'Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
