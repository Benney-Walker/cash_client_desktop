import 'package:flutter/material.dart';

import '../members/member_api.dart';
import 'loan_api.dart';
import 'loans_page_state.dart';

/// The Loans section (option L1, owner decisions 24 November 2026): three
/// tabs, Applications (Managers approve or reject there), Active
/// loans (from the loan portfolio) and Products (Managers edit), and
/// "New application" for everyone.
class LoansPage extends StatefulWidget {
  const LoansPage({
    super.key,
    required this.api,
    required this.memberApi,
    required this.isManager,
    this.scopeBranch,
  });

  final LoanApi api;
  final MemberApi memberApi;
  final bool isManager;

  /// An Agent's branch: Active loans is limited to it (option B2).
  final String? scopeBranch;

  @override
  State<LoansPage> createState() => LoansPageState();
}
