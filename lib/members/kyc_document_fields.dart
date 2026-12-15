import 'package:flutter/material.dart';

import 'kyc_document_draft.dart';
import 'kyc_document_fields_state.dart';
import 'kyc_image_picker.dart';

export 'kyc_document_draft.dart';

/// The ID document fields: document type, ID number and a picture that can
/// be chosen with the file dialog or dragged in. Put it inside a [Form];
/// its checks mirror the backend's (`IdNumberRules`, `KycUploadRules`).
///
/// Keys, for tests: `<keyPrefix>.documentType`, `.idNumber`,
/// `.chooseImage`, `.chosenImage`, `.replaceImage`, `.removeImage` and
/// `.imageProblem`.
class KycDocumentFields extends StatefulWidget {
  const KycDocumentFields({
    super.key,
    required this.draft,
    required this.keyPrefix,
    this.pickImage = pickKycImageFile,
    this.acceptDrops = true,
  });

  final KycDocumentDraft draft;
  final String keyPrefix;

  /// Replaced in tests; the real one opens the system file dialog.
  final PickKycImage pickImage;

  /// Off in widget tests, where the drag-and-drop plugin isn't available.
  final bool acceptDrops;

  @override
  State<KycDocumentFields> createState() => KycDocumentFieldsState();
}
