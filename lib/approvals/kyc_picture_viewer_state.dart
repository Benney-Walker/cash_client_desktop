import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'approval_api.dart';
import 'kyc_picture_viewer.dart';

/// The state of [KycPictureViewer]: the picture, its zoom and rotation.
class KycPictureViewerState extends State<KycPictureViewer> {
  static const _k = 'kycPicture';
  static const _maxScale = 5.0;
  static const _zoomStep = 1.5;

  Uint8List? _bytes;
  Object? _error;
  bool _loading = true;
  int _quarterTurns = 0;
  final _transform = TransformationController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bytes = await widget.api.fetchKycPicture(widget.memberId);
      if (mounted) setState(() => _bytes = bytes);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double get _scale => _transform.value.getMaxScaleOnAxis();

  void _zoom(double factor) {
    final next = (_scale * factor).clamp(1.0, _maxScale);
    setState(() => _transform.value = Matrix4.diagonal3Values(next, next, 1));
  }

  void _reset() => setState(() {
        _transform.value = Matrix4.identity();
        _quarterTurns = 0;
      });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = _bytes;

    Widget body;
    if (bytes == null && _loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (bytes == null) {
      body = Center(
        child: Column(
          key: const Key('$_k.error'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              approvalErrorMessage(_error ?? 'unknown'),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error),
            ),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      );
    } else {
      body = ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: InteractiveViewer(
          transformationController: _transform,
          minScale: 1,
          maxScale: _maxScale,
          child: Center(
            child: RotatedBox(
              quarterTurns: _quarterTurns,
              child: Image.memory(
                bytes,
                key: const Key('$_k.image'),
                fit: BoxFit.contain,
                gaplessPlayback: true,
                semanticLabel: 'ID document picture',
                errorBuilder: (context, _, __) => Text(
                  "The picture couldn't be shown.",
                  key: const Key('$_k.bad'),
                  style: TextStyle(color: scheme.error),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Chosen design 15 C: the picture on a grey area, its controls as
    // small outlined buttons under it.
    return Semantics(
      label: 'ID picture',
      container: true,
      child: Column(
        key: const Key(_k),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            ),
            child: body,
          ),
          if (bytes != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                IconButton.outlined(
                  key: const Key('$_k.zoomIn'),
                  tooltip: 'Zoom in',
                  onPressed: () => _zoom(_zoomStep),
                  icon: const Icon(Icons.zoom_in),
                ),
                IconButton.outlined(
                  key: const Key('$_k.zoomOut'),
                  tooltip: 'Zoom out',
                  onPressed: () => _zoom(1 / _zoomStep),
                  icon: const Icon(Icons.zoom_out),
                ),
                IconButton.outlined(
                  key: const Key('$_k.rotate'),
                  tooltip: 'Rotate',
                  onPressed: () =>
                      setState(() => _quarterTurns = (_quarterTurns + 1) % 4),
                  icon: const Icon(Icons.rotate_right),
                ),
                IconButton.outlined(
                  key: const Key('$_k.reset'),
                  tooltip: 'Reset',
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
