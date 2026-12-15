import 'package:flutter/material.dart';

import 'active_loans_tab_state.dart';
import 'loan_api.dart';

/// Active loans: the portfolio on the left, the chosen loan with its
/// installments on the right.
class ActiveLoansTab extends StatefulWidget {
  const ActiveLoansTab({super.key, required this.api});

  final LoanApi api;

  @override
  State<ActiveLoansTab> createState() => ActiveLoansTabState();
}
