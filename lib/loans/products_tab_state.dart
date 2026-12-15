import 'package:flutter/material.dart';

import '../common/detail_header.dart';
import '../common/list_detail_layout.dart';
import '../common/outlined_section.dart';
import '../common/ruled_rows.dart';
import '../common/selectable_list_tile.dart';
import '../common/step_flow.dart';
import 'loan_api.dart';
import 'loan_row.dart';
import 'product_form.dart';
import 'products_tab.dart';

/// The state of [ProductsTab]: the products, the chosen one and the form.
class ProductsTabState extends State<ProductsTab> {
  static const _k = 'products';

  List<LoanProduct>? _products;
  Object? _error;
  int? _selected;

  /// null: viewing; 0: adding; a product id: editing that one.
  int? _editing;
  String? _done;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final products = await widget.api.products();
      if (mounted) setState(() => _products = products);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _saved(LoanProduct product, {required bool added}) {
    setState(() {
      final list = [...?_products]..removeWhere((p) => p.id == product.id);
      _products = [...list, product]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _selected = product.id;
      _editing = null;
      _done = added ? '${product.name} added.' : '${product.name} saved.';
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final products = _products;
    final error = _error;

    LoanProduct? selected;
    for (final p in products ?? const <LoanProduct>[]) {
      if (p.id == _selected) selected = p;
    }

    Widget list;
    if (products == null && error == null) {
      list = const Center(child: CircularProgressIndicator());
    } else if (products == null) {
      list = Column(
        key: const Key('$_k.error'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loanErrorMessage(error!),
              style: textTheme.bodyMedium?.copyWith(color: scheme.error)),
          TextButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    } else {
      list = ListView(
        children: [
          if (widget.isAdministrator)
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const Key('$_k.add'),
                onPressed: () => setState(() {
                  _editing = 0;
                  _done = null;
                }),
                icon: const Icon(Icons.add),
                label: const Text('New product'),
              ),
            ),
          const SizedBox(height: 8),
          if (products.isEmpty)
            Text(
              'No loan products yet.',
              key: const Key('$_k.empty'),
              style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          for (final p in products)
            SelectableListTile(
              key: Key('$_k.item.${p.id}'),
              title: p.name,
              subtitle: Text('${p.rateLabel} · up to ${p.maxAmount}'),
              selected: p.id == _selected,
              trailing: p.active
                  ? null
                  : const StatusPill(label: 'Off', tone: StatusTone.neutral),
              onTap: () => setState(() {
                _selected = p.id;
                _editing = null;
                _done = null;
              }),
            ),
        ],
      );
    }

    final Widget right;
    final editing = _editing;
    if (editing != null) {
      right = ProductForm(
        key: ValueKey('form-$editing'),
        api: widget.api,
        product: editing == 0 ? null : selected,
        onSaved: _saved,
        onCancel: () => setState(() => _editing = null),
      );
    } else if (selected == null) {
      right = Align(
        key: const Key('$_k.nothingSelected'),
        alignment: Alignment.topLeft,
        child: Text(
          'Choose a product on the left to see its terms.',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    } else {
      final p = selected;
      right = ListView(
        key: const Key('$_k.view'),
        children: [
          if (_done != null) ...[
            Row(
              key: const Key('$_k.done'),
              children: [
                Icon(Icons.check_circle_outline, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(_done!)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          DetailHeader(
            title: p.name,
            trailing: p.active
                ? const StatusPill(label: 'Offered', tone: StatusTone.success)
                : const StatusPill(label: 'Off', tone: StatusTone.neutral),
          ),
          const SizedBox(height: 16),
          OutlinedSection(
            title: 'Terms',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RuledRows(
                  children: [
                    LoanRow(label: 'Interest', value: '${p.rateLabel} (flat)'),
                    LoanRow(label: 'Amount', value: '${p.minAmount} to ${p.maxAmount}'),
                    LoanRow(
                      label: 'Longest term',
                      value: p.maxTermMonths == 1 ? '1 month' : '${p.maxTermMonths} months',
                    ),
                    LoanRow(label: 'Processing fee', value: p.feeLabel),
                    LoanRow(
                      label: 'Guarantors',
                      value: p.guarantorsRequired == 0
                          ? 'None needed'
                          : '${p.guarantorsRequired} needed',
                    ),
                    LoanRow(label: 'Offered', value: p.active ? 'Yes' : 'No, switched off'),
                  ],
                ),
                if (widget.isAdministrator) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('$_k.edit'),
                    onPressed: () => setState(() {
                      _editing = p.id;
                      _done = null;
                    }),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit product'),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return ListDetailLayout(list: list, detail: right);
  }
}
