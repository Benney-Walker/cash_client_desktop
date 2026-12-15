import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'pdf_actions_state.dart';
import 'pdf_output.dart';

/// "Save PDF" and "Print" for a PDF the backend makes, with the outcome
/// beside them (owner decision 24 November 2026: save and print).
class PdfActions extends StatefulWidget {
  const PdfActions({
    super.key,
    required this.keyPrefix,
    required this.load,
    required this.fileName,
    required this.savePdf,
    required this.printPdf,
    this.enabled = true,
  });

  final String keyPrefix;
  final Future<Uint8List> Function() load;

  /// Without ".pdf".
  final String fileName;
  final SavePdf savePdf;
  final PrintPdf printPdf;
  final bool enabled;

  @override
  State<PdfActions> createState() => PdfActionsState();
}
