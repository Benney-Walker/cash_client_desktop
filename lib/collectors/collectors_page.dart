import 'package:flutter/material.dart';

import '../staff/staff_api.dart';
import 'collector_api.dart';
import 'collectors_page_state.dart';

/// The Collectors section (chosen design 11 B): one big map, with the
/// collectors and their payments for the chosen day in a panel on its
/// left, and the chosen collector's day (summary and timeline) in a panel
/// on its right. The route is drawn with the payments pinned on it.
///
/// Any day in the last 90 days, the backend's retention. Release phone
/// stays on the Staff page (owner decision). Agents see their own branch's
/// collectors, Administrators every branch's (the backend decides).
class CollectorsPage extends StatefulWidget {
  const CollectorsPage({
    super.key,
    required this.api,
    required this.staffApi,
    this.scopeBranch,
    this.showTiles = true,
    this.now = DateTime.now,
  });

  final CollectorApi api;
  final StaffApi staffApi;

  /// An Agent's branch, for the "… branch only" chip (option B2).
  final String? scopeBranch;

  /// Off in tests, so no map tiles are downloaded.
  final bool showTiles;
  final DateTime Function() now;

  @override
  State<CollectorsPage> createState() => CollectorsPageState();
}
