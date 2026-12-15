import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../common/dates.dart';
import '../common/floating_panel.dart';
import '../common/money.dart';
import '../common/step_flow.dart';
import '../config/app_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../transactions/transaction_models.dart' show maskedAccount;
import 'collector_api.dart';
import 'collector_day_pane.dart';

/// The state of [CollectorDayPane]: loads the day's positions, and keeps
/// the highlighted one and whether every position is listed.
class CollectorDayPaneState extends State<CollectorDayPane> {
  static const _k = 'collectorDay';
  static const double _panelWidth = 300;
  static const double _panelMargin = 16;
  static const double _nameSize = 22;
  static const double _routeWidth = 4;
  static const double _pinSize = 26;
  static const double _selectedPinSize = 34;
  static const double _pinLabelSize = 11;
  static const double _timeWidth = 44;
  static const double _framePadding = 40;
  static const double _initialZoom = 16;
  static const double _maxFitZoom = 17;

  List<LocationPoint>? _points;
  Object? _error;
  bool _showAll = false;

  /// The highlighted point, by its index in [_points].
  int? _selected;
  final _map = MapController();
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final points =
          await widget.api.trail(widget.collector.staffId, widget.date);
      if (mounted) {
        setState(() => _points = points);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = error);
      }
    }
  }

  void _select(int index) {
    setState(() => _selected = index);
    final point = _points![index];
    if (_mapReady) {
      _map.move(LatLng(point.latitude, point.longitude), _map.camera.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = _points;
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        Positioned.fill(
          child: points == null || points.isEmpty
              ? ColoredBox(color: scheme.surfaceContainer)
              : _mapView(points),
        ),
        Positioned(
          top: _panelMargin,
          right: _panelMargin,
          bottom: _panelMargin,
          width: _panelWidth,
          child: FloatingPanel(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            child: _panel(context),
          ),
        ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        widget.collector.fullName,
        key: const Key('$_k.name'),
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: _nameSize,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final points = _points;
    final error = _error;

    if (points == null && error == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context),
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }
    if (points == null) {
      return Column(
        key: const Key('$_k.error'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context),
          const SizedBox(height: 12),
          ErrorBanner(
            message: collectorErrorMessage(error!),
            actionLabel: 'Try again',
            onAction: _load,
          ),
        ],
      );
    }
    if (points.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context),
          const SizedBox(height: 12),
          const InfoNote(
            key: Key('$_k.noPoints'),
            text: 'No locations were recorded on this day. The collector '
                "didn't work, or their phone didn't send its position.",
          ),
        ],
      );
    }

    return ListView(
      key: const Key('$_k.view'),
      shrinkWrap: true,
      children: [
        _header(context),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: _summary(context, points),
        ),
        const SizedBox(height: 6),
        _timeline(context, points),
      ],
    );
  }

  /// One grey line: payments and total, hours, battery. Each part is its
  /// own text so it keeps its key.
  Widget _summary(BuildContext context, List<LocationPoint> points) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final payments = [
      for (final p in points)
        if (p.payment != null && !p.payment!.failed) p.payment!,
    ];
    final total = payments.fold<Money>(Money.zero, (sum, p) => sum + p.amount);
    final battery = points.last.batteryPercent;
    final parts = <Widget>[
      Text(
        payments.length == 1
            ? '1 payment · $total'
            : '${payments.length} payments · $total',
        key: const Key('$_k.summary'),
      ),
      Text(
        '${clockTime(points.first.recordedAt)} to '
        '${clockTime(points.last.recordedAt)}',
        key: const Key('$_k.hours'),
      ),
      if (battery != null)
        Text(
          'Battery $battery% at the last point',
          key: const Key('$_k.battery'),
        ),
    ];

    return DefaultTextStyle.merge(
      style: style,
      child: Wrap(
        children: [
          for (final (index, part) in parts.indexed) ...[
            if (index > 0) const ExcludeSemantics(child: Text(' · ')),
            part,
          ],
        ],
      ),
    );
  }

  Widget _mapView(List<LocationPoint> points) {
    final route = [for (final p in points) LatLng(p.latitude, p.longitude)];
    final single = route.toSet().length == 1;
    final framePadding = EdgeInsets.fromLTRB(
      widget.mapLeftInset + _framePadding,
      _framePadding,
      _panelWidth + _panelMargin + _framePadding,
      _framePadding,
    );

    return FlutterMap(
      key: const Key('$_k.map'),
      mapController: _map,
      options: MapOptions(
        initialCenter: route.first,
        initialZoom: _initialZoom,
        initialCameraFit: single
            ? null
            : CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(route),
                padding: framePadding,
                maxZoom: _maxFitZoom,
              ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onMapReady: () => _mapReady = true,
      ),
      children: [
        if (widget.showTiles)
          TileLayer(
            urlTemplate: AppConfig.mapTileUrl,
            userAgentPackageName: AppConfig.mapUserAgentPackage,
          ),
        PolylineLayer(
          polylines: [
            Polyline(
              points: route,
              strokeWidth: _routeWidth,
              color: AppColors.mapRoute,
            ),
          ],
        ),
        MarkerLayer(markers: _markers(points, route)),
        const SimpleAttributionWidget(source: Text(AppConfig.mapAttribution)),
      ],
    );
  }

  List<Marker> _markers(List<LocationPoint> points, List<LatLng> route) {
    final markers = <Marker>[];
    var number = 0;
    for (final (i, p) in points.indexed) {
      final isPayment = p.atPayment;
      if (isPayment) {
        number++;
      }
      final first = i == 0;
      final last = i == points.length - 1;
      if (!isPayment && !first && !last && i != _selected) {
        continue;
      }
      final selected = i == _selected;
      final size = selected ? _selectedPinSize : _pinSize;
      final failed = p.payment?.failed == true;

      final Color fill;
      final Color textColour;
      final String label;
      var square = false;
      if (isPayment) {
        fill = failed ? AppColors.mapFailedPin : AppColors.mapPin;
        textColour = failed ? AppColors.mapOnFailedPin : AppColors.mapOnPin;
        label = '$number';
      } else if (last && !first) {
        fill = AppColors.mapEnd;
        textColour = AppColors.mapOnEnd;
        label = 'E';
        square = true;
      } else {
        fill = AppColors.mapStart;
        textColour = AppColors.mapOnPin;
        label = first ? 'S' : '•';
      }

      markers.add(Marker(
        point: route[i],
        width: size,
        height: size,
        child: GestureDetector(
          key: Key('$_k.marker.$i'),
          onTap: () => _select(i),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              shape: square ? BoxShape.rectangle : BoxShape.circle,
              border: Border.all(
                color: AppColors.mapPinEdge,
                width: selected ? 3 : 2,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: textColour,
                fontSize: _pinLabelSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ));
    }
    return markers;
  }

  Widget _timeline(BuildContext context, List<LocationPoint> points) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    var number = 0;
    final rows = <Widget>[];
    for (final (i, p) in points.indexed) {
      if (p.atPayment) {
        number++;
      }
      final first = i == 0;
      final last = i == points.length - 1;
      if (!_showAll && !p.atPayment && !first && !last) {
        continue;
      }

      final payment = p.payment;
      final String title;
      final details = <String>[];
      if (p.atPayment && payment != null) {
        title = '$number. ${payment.typeLabel} ${payment.amount}';
        details.addAll([
          if (payment.memberName != null) payment.memberName!,
          if (payment.accountNumber != null)
            maskedAccount(payment.accountNumber!),
          if (payment.failed) 'Failed',
        ]);
      } else if (p.atPayment) {
        title = '$number. Payment';
        details.add("The payment hasn't reached the server yet");
      } else {
        title = first
            ? 'First position'
            : last
                ? 'Last position'
                : 'Position';
      }
      details.addAll([
        if (p.accuracyMeters != null) '±${p.accuracyMeters!.round()} m',
        if (p.batteryPercent != null) 'battery ${p.batteryPercent}%',
        if (p.sentLater) 'sent later (offline)',
      ]);

      rows.add(ListTile(
        key: Key('$_k.row.$i'),
        dense: true,
        selected: i == _selected,
        selectedTileColor: scheme.primaryContainer,
        selectedColor: scheme.onPrimaryContainer,
        textColor: scheme.onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        horizontalTitleGap: 12,
        minLeadingWidth: _timeWidth,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        ),
        leading: SizedBox(
          width: _timeWidth,
          child: Text(
            clockTime(p.recordedAt),
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        title: Text(
          title,
          style: textTheme.bodyMedium?.copyWith(
            decoration: payment?.failed == true
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        subtitle: details.isEmpty
            ? null
            : Text(
                details.join(' · '),
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
        onTap: () => _select(i),
      ));
    }

    return Column(
      key: const Key('$_k.timeline'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('$_k.showAll'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          title: Text(
            'Show every position (every 5 minutes)',
            style: textTheme.bodyMedium,
          ),
          value: _showAll,
          onChanged: (value) => setState(() => _showAll = value),
        ),
        ...rows,
      ],
    );
  }
}
