import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../branches/branch.dart';
import 'pdf_output.dart';
import 'report_tab_state.dart';

/// One report: its filters (dates when [dated], a branch for
/// Administrators), the figures, and Save PDF / Print with the same
/// filters. Opens on this month so far.
class ReportTab<T> extends StatefulWidget {
  const ReportTab({
    super.key,
    required this.keyPrefix,
    required this.today,
    required this.load,
    required this.pdf,
    required this.fileName,
    required this.savePdf,
    required this.printPdf,
    required this.body,
    this.branches,
    this.dated = true,
  });

  final String keyPrefix;
  final DateTime today;

  /// Administrators' branch choice; null for Agents (their branch only).
  final List<Branch>? branches;
  final bool dated;
  final Future<T> Function(DateTime? from, DateTime? to, String? branchId) load;
  final Future<Uint8List> Function(DateTime? from, DateTime? to, String? branchId) pdf;
  final String Function(DateTime? from, DateTime? to) fileName;
  final SavePdf savePdf;
  final PrintPdf printPdf;
  final Widget Function(BuildContext context, T report) body;

  @override
  State<ReportTab<T>> createState() => ReportTabState<T>();
}
