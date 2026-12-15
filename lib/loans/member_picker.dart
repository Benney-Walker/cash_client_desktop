import 'package:flutter/material.dart';

import '../members/member_api.dart';
import 'member_picker_state.dart';
import 'picked_member.dart';

/// A small member search: a box and up to the first page of results.
/// Searches once typing pauses, from two characters.
class MemberPicker extends StatefulWidget {
  const MemberPicker({
    super.key,
    required this.api,
    required this.keyPrefix,
    required this.onPicked,
    this.label = 'Find the member',
  });

  final MemberApi api;
  final String keyPrefix;
  final ValueChanged<PickedMember> onPicked;
  final String label;

  @override
  State<MemberPicker> createState() => MemberPickerState();
}
