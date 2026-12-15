import 'package:flutter/material.dart';

import '../branches/branch_api.dart';
import 'kyc_image_picker.dart';
import 'member_api.dart';
import 'register_member_flow_state.dart';

/// Register member in five steps (design option M1): Personal, Contact and
/// work, Account, ID document, then Review.
///
/// Registering is two backend calls: add-member, which returns the new
/// member's id, then the ID document upload. The ID step can be skipped
/// (owner decision 16 November 2026). If the upload fails after the member
/// was created, the flow stays on the ID document alone, so the member is
/// never registered twice.
class RegisterMemberFlow extends StatefulWidget {
  const RegisterMemberFlow({
    super.key,
    required this.api,
    required this.branchApi,
    required this.onClose,
    this.onViewMember,
    this.pickImage = pickKycImageFile,
    this.acceptDrops = true,
  });

  final MemberApi api;
  final BranchApi branchApi;

  /// Back to the Members page.
  final VoidCallback onClose;

  /// Opens the member just registered on the Members page, where an ID
  /// document can be uploaded later.
  final ValueChanged<String>? onViewMember;

  /// Replaced in tests; the real one opens the system file dialog.
  final PickKycImage pickImage;

  /// Whether an ID picture can be dragged onto the picture area. Off in
  /// widget tests, where the drag-and-drop plugin isn't available.
  final bool acceptDrops;

  @override
  State<RegisterMemberFlow> createState() => RegisterMemberFlowState();
}
