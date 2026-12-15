import 'package:flutter/material.dart';

import '../staff/staff_models.dart';
import 'collector_api.dart';
import 'collector_day_pane_state.dart';

/// One collector's day (chosen design 11 B): the route on a map that fills
/// the area, with a panel on the right for the summary and the timeline.
/// Give it a key per collector and date so it starts fresh.
class CollectorDayPane extends StatefulWidget {
  const CollectorDayPane({
    super.key,
    required this.api,
    required this.collector,
    required this.date,
    this.showTiles = true,
    this.mapLeftInset = 0,
  });

  final CollectorApi api;
  final StaffMember collector;
  final DateTime date;
  final bool showTiles;

  /// How much of the map's left side the page covers with its own panel,
  /// so the route is framed in the part that can be seen.
  final double mapLeftInset;

  @override
  State<CollectorDayPane> createState() => CollectorDayPaneState();
}
