import 'package:flutter/material.dart';

import 'approval_api.dart';
import 'kyc_picture_viewer_state.dart';

/// The member's ID picture, large enough to read the card, with zoom
/// (buttons, scroll or pinch) and rotation.
///
/// It's fetched once when shown: the backend records each view in the
/// audit log, and the bytes stay in memory only.
class KycPictureViewer extends StatefulWidget {
  const KycPictureViewer({
    super.key,
    required this.api,
    required this.memberId,
    this.height = 440,
  });

  final ApprovalApi api;
  final String memberId;
  final double height;

  @override
  State<KycPictureViewer> createState() => KycPictureViewerState();
}
