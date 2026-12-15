import 'package:flutter/material.dart';

import '../common/gradient_button.dart';
import '../theme/app_gradients.dart';
import 'approval_api.dart';

/// Approve and Reject, shared by both panes: busy state, the error, and
/// the rejection dialog.
mixin ReviewActions<W extends StatefulWidget> on State<W> {
  bool busy = false;
  String? error;

  Future<void> runReview(Future<void> Function() action) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => error = approvalErrorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget actionRow({
    required String keyPrefix,
    required String approveLabel,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    return Row(
      children: [
        GradientButton(
          key: Key('$keyPrefix.approve'),
          onPressed: busy ? null : onApprove,
          child: busy
              ? SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppGradients.of(context).onButton,
                  ),
                )
              : Text(approveLabel),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          key: Key('$keyPrefix.reject'),
          onPressed: busy ? null : onReject,
          icon: const Icon(Icons.close),
          label: const Text('Reject'),
        ),
      ],
    );
  }
}
