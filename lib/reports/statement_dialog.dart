import 'package:flutter/material.dart';

import 'pdf_output.dart';
import 'report_api.dart';
import 'statement_form.dart';

/// Opens a statement for [accountNumber] from a member's details.
Future<void> showStatementDialog(
  BuildContext context, {
  required ReportApi api,
  required String accountNumber,
  required DateTime today,
  SavePdf savePdf = savePdfToFile,
  PrintPdf printPdf = printPdfBytes,
}) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('statement.dialog'),
        title: Text('Statement for $accountNumber'),
        content: SizedBox(
          width: 520,
          child: StatementForm(
            api: api,
            today: today,
            accountNumber: accountNumber,
            savePdf: savePdf,
            printPdf: printPdf,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('statement.close'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
