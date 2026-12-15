import 'package:flutter/material.dart';

import '../members/member_api.dart';
import 'account_finder_state.dart';

/// The left side's search (owner decision 24 November 2026): one box for an
/// account number, a name or a phone number, through the backend's member
/// search, which matches part of a name, part of a phone number or an
/// exact account number. Each result lists the member's accounts to pick.
class AccountFinder extends StatefulWidget {
  const AccountFinder({
    super.key,
    required this.api,
    required this.onPick,
    this.debounce = const Duration(milliseconds: 400),
  });

  final MemberApi api;

  /// Called with the member and the account number chosen.
  final void Function(MemberSummary member, String accountNumber) onPick;
  final Duration debounce;

  @override
  State<AccountFinder> createState() => AccountFinderState();
}
