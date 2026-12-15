import 'package:flutter/material.dart';

import '../common/page_title.dart';
import 'add_branch_card.dart';
import 'add_branch_dialog.dart';
import 'branch.dart';
import 'branch_card.dart';
import 'branch_error_message.dart';
import 'branches_page.dart';

/// Loads the list, opens Add branch, and marks the branch just added.
class BranchesPageState extends State<BranchesPage> {
  static const int _columns = 4;
  static const double _gap = 14;

  List<Branch> _branches = const [];
  bool _loading = true;
  String? _error;
  String? _justAddedId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    List<Branch> branches = const [];
    String? error;
    try {
      branches = await widget.api.fetchBranches();
    } on Exception catch (failure) {
      error = branchErrorMessage(failure);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      _branches = branches;
      _error = error;
    });
  }

  Future<void> _add() async {
    final added = await showAddBranchDialog(
      context,
      api: widget.api,
      existing: _branches,
    );
    if (added == null || !mounted) {
      return;
    }
    _justAddedId = added.id;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${added.name} branch added.')),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final count = _branches.length;
    return Padding(
      key: const Key('page.branches'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: PageTitle('Branches')),
              IconButton.outlined(
                key: const Key('branches.refresh'),
                tooltip: 'Refresh',
                onPressed: _loading ? null : _load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (!_loading && _error == null) ...[
            const SizedBox(height: 4),
            Text(
              count == 1 ? '1 branch' : '$count branches',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
          const SizedBox(height: 24),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _branches.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error, key: const Key('branches.error')),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      );
    }
    // Chosen design 18 C: four cards a row, the dashed Add card last.
    return SingleChildScrollView(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width =
              (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
          return Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final branch in _branches)
                SizedBox(
                  key: Key('branches.row.${branch.id}'),
                  width: width,
                  child: BranchCard(
                    branch: branch,
                    justAdded: branch.id == _justAddedId,
                  ),
                ),
              SizedBox(
                width: width,
                child: AddBranchCard(onPressed: _loading ? null : _add),
              ),
            ],
          );
        },
      ),
    );
  }
}
