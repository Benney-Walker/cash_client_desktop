import 'package:flutter/material.dart';

import 'loan_api.dart';
import 'loan_pane_state.dart';

/// Loads one loan and shows it.
class LoanPane extends StatefulWidget {
  const LoanPane({super.key, required this.api, required this.loanId});

  final LoanApi api;
  final String loanId;

  @override
  State<LoanPane> createState() => LoanPaneState();
}
