import 'package:flutter/material.dart';

import 'member_models.dart';

/// What has been entered for an ID document: the document type, the ID
/// number and the picture. Kept outside [KycDocumentFields] so the screen
/// that owns it can read it, keep it across steps and clear it.
class KycDocumentDraft extends ChangeNotifier {
  KycDocumentType? _type;
  KycImage? _image;
  String? _imageProblem;

  /// Typed in capitals; read through [build].
  final idNumber = TextEditingController();

  KycDocumentType? get type => _type;
  set type(KycDocumentType? value) {
    _type = value;
    notifyListeners();
  }

  KycImage? get image => _image;
  set image(KycImage? value) {
    _image = value;
    notifyListeners();
  }

  /// Why the last chosen or dropped file couldn't be used, if it couldn't.
  String? get imageProblem => _imageProblem;

  /// Nothing has been entered.
  bool get isEmpty =>
      _type == null && _image == null && idNumber.text.trim().isEmpty;

  /// Takes the result of choosing or dropping a file: keeps a usable image,
  /// and shows the problem when there is one.
  void takePicked((KycImage?, String?) result) {
    final (image, problem) = result;
    if (image != null) _image = image;
    _imageProblem = problem;
    notifyListeners();
  }

  /// The document to send. Only call after the fields' form validated.
  KycDocument build() => KycDocument(
        type: _type!,
        idNumber: KycDocumentType.normalize(idNumber.text),
        image: _image!,
      );

  void clear() {
    _type = null;
    _image = null;
    _imageProblem = null;
    idNumber.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    idNumber.dispose();
    super.dispose();
  }
}
