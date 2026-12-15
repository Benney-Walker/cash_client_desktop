import 'dart:io';

import 'package:flutter/material.dart';

import 'pdf_actions.dart';
import 'report_api.dart';

/// The state of [PdfActions]: the save or print in progress and its outcome.
class PdfActionsState extends State<PdfActions> {
  bool _busy = false;
  String? _message;
  bool _failed = false;

  Future<void> _run(bool save) async {
    setState(() {
      _busy = true;
      _message = null;
      _failed = false;
    });
    try {
      final bytes = await widget.load();
      if (save) {
        final saved = await widget.savePdf(bytes, '${widget.fileName}.pdf');
        if (mounted && saved) setState(() => _message = 'PDF saved.');
      } else {
        await widget.printPdf(bytes, widget.fileName);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _failed = true;
          _message = e is FileSystemException
              ? "The PDF couldn't be saved there. Choose another place."
              : reportErrorMessage(e);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final k = widget.keyPrefix;
    final message = _message;
    final on = widget.enabled && !_busy;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          key: Key('$k.savePdf'),
          onPressed: on ? () => _run(true) : null,
          icon: const Icon(Icons.download_outlined),
          label: const Text('Save PDF'),
        ),
        OutlinedButton.icon(
          key: Key('$k.printPdf'),
          onPressed: on ? () => _run(false) : null,
          icon: const Icon(Icons.print_outlined),
          label: const Text('Print'),
        ),
        if (_busy)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        if (message != null)
          Text(
            message,
            key: Key('$k.pdfMessage'),
            style: TextStyle(color: _failed ? scheme.error : scheme.primary),
          ),
      ],
    );
  }
}
