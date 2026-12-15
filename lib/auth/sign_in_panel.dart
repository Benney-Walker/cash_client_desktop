import 'package:flutter/material.dart';

import '../common/brand_mark.dart';
import '../common/gradient_backdrop.dart';
import '../theme/app_gradients.dart';
import 'panel_rule.dart';

/// The brand panel on the left of sign-in, setup, the suspended screen and
/// the lock (chosen design 01 B): yellow in light mode, black in dark mode.
/// The "CC" mark and "Cash Client" at the top; a short rule, a large
/// headline and a line under it in the middle; a small line at the bottom.
class SignInPanel extends StatelessWidget {
  const SignInPanel({
    super.key,
    this.subtitle = SignInPanel.defaultSubtitle,
    this.message = SignInPanel.defaultMessage,
    this.footer = SignInPanel.defaultFooter,
  });

  static const String defaultSubtitle = 'For administrators and agents';
  static const String defaultMessage =
      'For administrators and agents. Staff only.';
  static const String defaultFooter =
      'Protected sign-in · Locks after 20 minutes idle';

  /// The large headline: the credit union's name once this computer is set
  /// up.
  final String subtitle;

  /// The line under the headline.
  final String message;

  /// The small line at the bottom of the panel.
  final String footer;

  static const double _padding = 56;
  static const double _markSize = 44;
  static const double _headlineSize = 40;
  static const double _messageSize = 17;
  static const double _footerSize = 13;
  static const double _darkEdgeWidth = 1;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: isDark
            ? Border(
                right: BorderSide(
                  color: scheme.outlineVariant,
                  width: _darkEdgeWidth,
                ),
              )
            : null,
      ),
      child: GradientBackdrop(
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const BrandMark(size: _markSize),
                  const SizedBox(width: 12),
                  Text(
                    'Cash Client',
                    style: textTheme.titleLarge
                        ?.copyWith(color: gradients.panelText),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PanelRule(),
                  const SizedBox(height: 16),
                  Text(
                    subtitle,
                    key: const Key('panel.subtitle'),
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: _headlineSize,
                      height: 1.15,
                      color: gradients.panelText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    key: const Key('panel.message'),
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: _messageSize,
                      color: gradients.panelTextSecondary,
                    ),
                  ),
                ],
              ),
              Text(
                footer,
                key: const Key('panel.footer'),
                style: textTheme.labelMedium?.copyWith(
                  fontSize: _footerSize,
                  color: gradients.panelTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
