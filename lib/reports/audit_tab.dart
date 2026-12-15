import 'package:flutter/material.dart';

import 'audit_tab_state.dart';
import 'report_api.dart';

/// The audit log: filters, then entries newest first, 50 at a time.
class AuditTab extends StatefulWidget {
  const AuditTab({super.key, required this.api, required this.today});

  final ReportApi api;
  final DateTime today;

  @override
  State<AuditTab> createState() => AuditTabState();
}
