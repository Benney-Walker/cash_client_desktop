import 'package:flutter/material.dart';

/// The layout shared by sign-in, setup, the suspended screen and the lock
/// (chosen design 01 B): the brand panel on the left (40% of the window),
/// the content centred on the right, and the version line in the
/// bottom-right corner.
class BrandPanelLayout extends StatelessWidget {
  const BrandPanelLayout({
    super.key,
    required this.panel,
    required this.child,
    required this.footer,
  });

  final Widget panel;
  final Widget child;
  final Widget footer;

  static const double _panelShare = 0.4;
  static const double _panelMinWidth = 400;
  static const double _panelMaxWidth = 560;
  static const double contentMaxWidth = 380;
  static const double _footerRight = 28;
  static const double _footerBottom = 20;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final panelWidth = (constraints.maxWidth * _panelShare)
            .clamp(_panelMinWidth, _panelMaxWidth);
        return Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: panelWidth,
              child: panel,
            ),
            Positioned(
              left: panelWidth,
              right: 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(32, 48, 32, 72),
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: contentMaxWidth),
                    child: child,
                  ),
                ),
              ),
            ),
            Positioned(
              right: _footerRight,
              bottom: _footerBottom,
              child: footer,
            ),
          ],
        );
      },
    );
  }
}
