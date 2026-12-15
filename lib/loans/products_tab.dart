import 'package:flutter/material.dart';

import 'loan_api.dart';
import 'products_tab_state.dart';

/// Loan products: the list on the left, the chosen product on the right.
/// Administrators add and edit products (including switching one off);
/// Agents see the active ones, read only.
class ProductsTab extends StatefulWidget {
  const ProductsTab({
    super.key,
    required this.api,
    required this.isAdministrator,
    required this.onChanged,
  });

  final LoanApi api;
  final bool isAdministrator;

  /// After a save, so the page's product terms follow.
  final VoidCallback onChanged;

  @override
  State<ProductsTab> createState() => ProductsTabState();
}
