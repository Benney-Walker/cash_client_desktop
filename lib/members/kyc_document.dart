import 'package:flutter/foundation.dart';

import 'kyc_document_type.dart';
import 'kyc_image.dart';

/// The ID document to send for KYC review.
@immutable
class KycDocument {
  const KycDocument({
    required this.type,
    required this.idNumber,
    required this.image,
  });

  final KycDocumentType type;

  /// Already normalised (see [KycDocumentType.normalize]).
  final String idNumber;
  final KycImage image;
}
