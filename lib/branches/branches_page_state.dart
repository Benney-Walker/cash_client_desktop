import 'package:flutter/material.dart';

import '../common/branch_chip.dart';
import '../common/gradient_button.dart';
import 'add_branch_dialog.dart';
import 'branch.dart';
import 'branch_error_message.dart';
import 'branches_page.dart';

/// Loads the list, opens Add branch, and marks the branch just added.
class BranchesPageState extends State<BranchesPage> {
  static const double listMaxWidth = 720;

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
    return Padding(
      key: const Key('page.branches'),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: PageTitle('Branches')),
              IconButton(
                key: const Key('branches.refresh'),
                tooltip: 'Refresh',
                onPressed: _loading ? null : _load,
                icon: const Icon(Icons.refresh),
              ),
              const SizedBox(width: 8),
              GradientButton(
                key: const Key('branches.add'),
                onPressed: _loading ? null : _add,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18),
                    SizedBox(width: 6),
                    Text('Add branch'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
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
    if (_branches.isEmpty) {
      return const Center(
        child: Text(
          'No branches yet. Add the first one.',
          key: Key('branches.empty'),
        ),
      );
    }
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: listMaxWidth),
        child: Card(
          margin: EdgeInsets.zero,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: _branches.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => _buildRow(_branches[index]),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(Branch branch) {
    final justAdded = branch.id == _justAddedId;
    final location = branch.location;
    return ListTile(
      key: Key('branches.row.${branch.id}'),
      leading: const Icon(Icons.store_outlined),
      title: Text(branch.name),
      subtitle: location == null ? null : Text(location),
      trailing: justAdded
          ? const Chip(
              key: Key('branches.justAdded'),
              avatar: Icon(Icons.check, size: 16),
              label: Text('Just added'),
            )
          : null,
    );
  }
}
