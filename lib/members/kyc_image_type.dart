import 'dart:typed_data';

/// The image types the backend accepts for an ID document, told apart by
/// their first bytes as the backend does (`KycUploadRules`).
enum KycImageType {
  jpeg('image/jpeg', 'JPEG'),
  png('image/png', 'PNG');

  const KycImageType(this.mimeType, this.label);

  final String mimeType;
  final String label;

  static const _pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  static const _jpegSignature = [0xFF, 0xD8, 0xFF];

  /// The type of [bytes], or null when they're neither JPEG nor PNG.
  static KycImageType? detect(Uint8List bytes) {
    bool startsWith(List<int> signature) {
      if (bytes.length < signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (bytes[i] != signature[i]) return false;
      }
      return true;
    }

    if (startsWith(_pngSignature)) return png;
    if (startsWith(_jpegSignature)) return jpeg;
    return null;
  }
}
