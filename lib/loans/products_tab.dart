import 'package:flutter/material.dart';

import 'loan_api.dart';
import 'products_tab_state.dart';

/// Loan products: the list on the left, the chosen product on the right.
/// Managers add and edit products (including switching one off). Shown on
/// Financial settings' "Loan products" tab (Managers only) since
/// 28 December 2026; [isManager] false gives the read-only view.
class ProductsTab extends StatefulWidget {
  const ProductsTab({
    super.key,
    required this.api,
    required this.isManager,
    required this.onChanged,
  });

  final LoanApi api;
  final bool isManager;

  /// After a save, so the page's product terms follow.
  final VoidCallback onChanged;

  @override
  State<ProductsTab> createState() => ProductsTabState();
}
