import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:printing/printing.dart';

/// Saves [bytes] as a PDF where the staff member chooses. Returns false
/// when they cancel.
typedef SavePdf = Future<bool> Function(Uint8List bytes, String fileName);

/// Opens the system print dialog for [bytes].
typedef PrintPdf = Future<void> Function(Uint8List bytes, String name);

/// The system "Save" dialog, then writes the file. macOS needs the
/// `files.user-selected.read-write` entitlement for this.
Future<bool> savePdfToFile(Uint8List bytes, String fileName) async {
  final location = await getSaveLocation(
    suggestedName: fileName,
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'PDF',
        extensions: ['pdf'],
        uniformTypeIdentifiers: ['com.adobe.pdf'],
      ),
    ],
  );
  if (location == null) return false;
  var path = location.path;
  if (!path.toLowerCase().endsWith('.pdf')) path = '$path.pdf';
  await File(path).writeAsBytes(bytes, flush: true);
  return true;
}

Future<void> printPdfBytes(Uint8List bytes, String name) =>
    Printing.layoutPdf(name: name, onLayout: (_) async => bytes);
