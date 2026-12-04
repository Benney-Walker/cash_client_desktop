import 'package:flutter/material.dart';

import '../common/gradient_button.dart';
import 'add_branch_dialog.dart';
import 'branch.dart';
import 'branch_error_message.dart';
import 'branch_field_limits.dart';

/// Checks the two fields, sends them once per press, and closes with the
/// new branch.
class AddBranchDialogState extends State<AddBranchDialog> {
  static const double dialogWidth = 420;

  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _location = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  String? _checkName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) {
      return 'Enter the branch name.';
    }
    if (name.length > branchFieldMaxLength) {
      return 'At most $branchFieldMaxLength characters.';
    }
    final taken = widget.existing.any(
      (branch) => branch.name.toLowerCase() == name.toLowerCase(),
    );
    if (taken) {
      return 'A branch with this name already exists.';
    }
    return null;
  }

  String? _checkLocation(String? value) {
    final location = (value ?? '').trim();
    if (location.isEmpty) {
      return 'Enter where the branch is.';
    }
    if (location.length > branchFieldMaxLength) {
      return 'At most $branchFieldMaxLength characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    Branch? added;
    String? error;
    try {
      added = await widget.api.addBranch(
        name: _name.text.trim(),
        location: _location.text.trim(),
      );
    } on Exception catch (failure) {
      error = branchErrorMessage(failure);
    }
    if (!mounted) {
      return;
    }
    if (added != null) {
      Navigator.of(context).pop(added);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final error = _error;
    return AlertDialog(
      key: const Key('addBranch.dialog'),
      title: const Text('Add branch'),
      content: SizedBox(
        width: dialogWidth,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error != null) ...[
                Container(
                  key: const Key('addBranch.error'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 20,
                        color: scheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          error,
                          style: TextStyle(color: scheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                key: const Key('addBranch.name'),
                controller: _name,
                autofocus: true,
                enabled: !_busy,
                maxLength: branchFieldMaxLength,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Branch name',
                  hintText: 'Bogoso',
                  counterText: '',
                ),
                validator: _checkName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('addBranch.location'),
                controller: _location,
                enabled: !_busy,
                maxLength: branchFieldMaxLength,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'Bogoso, Western Region',
                  counterText: '',
                ),
                validator: _checkLocation,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('addBranch.cancel'),
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        GradientButton(
          key: const Key('addBranch.submit'),
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Adding…' : 'Add branch'),
        ),
      ],
    );
  }
}
