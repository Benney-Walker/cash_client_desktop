import 'package:flutter/material.dart';

import '../branches/branch_api.dart';
import 'pdf_output.dart';
import 'report_api.dart';
import 'reports_page_state.dart';

/// The Reports section (option R1, owner decisions 24 November 2026): a tab
/// per report, each with its filters, the figures on screen, and the
/// backend's PDF to save or print. Administrators also get the audit log
/// and the trial balance as two more tabs.
class ReportsPage extends StatefulWidget {
  const ReportsPage({
    super.key,
    required this.api,
    required this.branchApi,
    required this.isAdministrator,
    this.scopeBranch,
    this.savePdf = savePdfToFile,
    this.printPdf = printPdfBytes,
    this.now = DateTime.now,
  });

  final ReportApi api;
  final BranchApi branchApi;
  final bool isAdministrator;

  /// An Agent's branch: every report is limited to it (option B2).
  final String? scopeBranch;
  final SavePdf savePdf;
  final PrintPdf printPdf;
  final DateTime Function() now;

  @override
  State<ReportsPage> createState() => ReportsPageState();
}
