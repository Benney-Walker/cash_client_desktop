import 'package:flutter/material.dart';

import 'approval_api.dart';
import 'reject_dialog.dart';

/// The state of [RejectDialog]: the reason being written.
class RejectDialogState extends State<RejectDialog> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _pick(String preset) => setState(() {
        _reason.text = preset;
        _error = null;
      });

  void _confirm() {
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = 'Choose a reason or type one');
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      key: const Key('reject.dialog'),
      title: Text(widget.title),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.explanation, style: textTheme.bodyMedium),
            const SizedBox(height: 16),
            Text('Common reasons', style: textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, preset) in widget.presets.indexed)
                  ChoiceChip(
                    key: Key('reject.preset.$i'),
                    label: Text(preset),
                    selected: _reason.text == preset,
                    onSelected: (_) => _pick(preset),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('reject.reason'),
              controller: _reason,
              maxLines: 3,
              maxLength: RejectionReasons.maxLength,
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: 'Reason',
                hintText: 'Or type your own',
                errorText: _error,
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('reject.cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('reject.confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: _confirm,
          child: const Text('Reject'),
        ),
      ],
    );
  }
}
