import 'package:flutter/material.dart';

import 'branch_api.dart';
import 'branches_page_state.dart';

/// The Branches section (option B1, Administrators only): every branch, and
/// Add branch. The backend has no editing or removing yet, and its list
/// sends each branch's name only.
class BranchesPage extends StatefulWidget {
  const BranchesPage({super.key, required this.api});

  final BranchApi api;

  @override
  State<BranchesPage> createState() => BranchesPageState();
}
