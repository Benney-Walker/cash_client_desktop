import 'package:flutter/material.dart';

import 'pdf_output.dart';
import 'report_api.dart';
import 'statement_form_state.dart';

/// A statement for an account between two dates, as a PDF to save or
/// print. Also opened from a member's accounts with the number filled in.
class StatementForm extends StatefulWidget {
  const StatementForm({
    super.key,
    required this.api,
    required this.today,
    required this.savePdf,
    required this.printPdf,
    this.accountNumber,
  });

  final ReportApi api;
  final DateTime today;
  final SavePdf savePdf;
  final PrintPdf printPdf;

  /// Filled in (and fixed) when opened from a member's account.
  final String? accountNumber;

  @override
  State<StatementForm> createState() => StatementFormState();
}
