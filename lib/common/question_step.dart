import 'package:flutter/material.dart';

/// One step of a guided flow in the redesign: the step asked as a
/// question in a 24 px bold heading, with its fields below and no card.
class QuestionStep extends StatelessWidget {
  const QuestionStep({
    super.key,
    required this.question,
    required this.child,
    this.hint,
  });

  final String question;
  final Widget child;

  /// A short grey line under the question.
  final String? hint;

  static const double _questionSize = 24;
  static const double _gapAfterQuestion = 20;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hint = this.hint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            question,
            style: textTheme.headlineSmall?.copyWith(
              fontSize: _questionSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: 6),
          Text(
            hint,
            style: textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: _gapAfterQuestion),
        child,
      ],
    );
  }
}
