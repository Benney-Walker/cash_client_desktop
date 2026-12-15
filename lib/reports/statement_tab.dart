import 'package:flutter/material.dart';

import '../common/outlined_section.dart';
import 'pdf_output.dart';
import 'report_api.dart';
import 'statement_form.dart';

/// The Statement report: the statement form in a bordered card.
class StatementTab extends StatelessWidget {
  const StatementTab({
    super.key,
    required this.api,
    required this.today,
    required this.savePdf,
    required this.printPdf,
  });

  final ReportApi api;
  final DateTime today;
  final SavePdf savePdf;
  final PrintPdf printPdf;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: OutlinedSection(
          key: const Key('statement.card'),
          title: 'Account statement',
          child: StatementForm(
            api: api,
            today: today,
            savePdf: savePdf,
            printPdf: printPdf,
          ),
        ),
      ),
    );
  }
}
