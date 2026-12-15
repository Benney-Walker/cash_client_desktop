import 'package:flutter/material.dart';

import 'loan_api.dart';
import 'product_form_state.dart';

/// Adds or edits a product (Administrators). The checks match the
/// backend's `LoanProductRequest`.
class ProductForm extends StatefulWidget {
  const ProductForm({
    super.key,
    required this.api,
    required this.product,
    required this.onSaved,
    required this.onCancel,
  });

  final LoanApi api;

  /// Null to add one.
  final LoanProduct? product;
  final void Function(LoanProduct product, {required bool added}) onSaved;
  final VoidCallback onCancel;

  @override
  State<ProductForm> createState() => ProductFormState();
}
