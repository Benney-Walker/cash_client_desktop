import 'package:flutter/material.dart';

import 'branch_chip.dart';

/// A page title with the branch chip after it when [scopeBranch] is set.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.scopeBranch});

  final String title;
  final String? scopeBranch;

  @override
  Widget build(BuildContext context) {
    final branch = scopeBranch;
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .headlineMedium,
          ),
        ),
        if (branch != null) ...[
          const SizedBox(width: 12),
          BranchScopeChip(branchName: branch),
        ],
      ],
    );
  }
}
