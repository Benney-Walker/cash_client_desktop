import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'kyc_image_type.dart';

/// A picture of an ID document that passed the backend's rules: a JPEG or
/// PNG of at most 5 MB.
@immutable
class KycImage {
  const KycImage._(this.fileName, this.bytes, this.type);

  /// The backend's limit (`KycUploadRules.MAX_SIZE_BYTES`).
  static const maxBytes = 5 * 1024 * 1024;

  final String fileName;
  final Uint8List bytes;
  final KycImageType type;

  /// Checks a chosen file. Returns the image, or a message saying why it
  /// can't be used.
  static (KycImage?, String?) check(String fileName, Uint8List bytes) {
    if (bytes.isEmpty) return (null, 'That file is empty. Choose another.');
    if (bytes.length > maxBytes) {
      return (null, 'That file is larger than 5 MB. Choose a smaller one.');
    }
    final type = KycImageType.detect(bytes);
    if (type == null) {
      return (null, 'That file isn\'t a JPEG or PNG image. Choose another.');
    }
    return (KycImage._(fileName, bytes, type), null);
  }

  /// The size for display, such as "820 KB" or "1.4 MB".
  String get sizeLabel {
    final kb = bytes.length / 1024;
    if (kb < 1024) return '${kb.ceil()} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }
}
