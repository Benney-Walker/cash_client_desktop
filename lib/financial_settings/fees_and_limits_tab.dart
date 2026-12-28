import 'package:flutter/material.dart';

import 'fees_and_limits_tab_state.dart';
import 'financial_settings_api.dart';

/// The "Fees and limits" tab of Financial settings (owner decision
/// 28 December 2026): the withdrawal fee (on or off, a fixed amount or a
/// percentage), minimum balance and daily limit; the new members' share
/// amount and minimum first deposit; and the months before a member can
/// borrow. One Save sends them all with the version last read.
class FeesAndLimitsTab extends StatefulWidget {
  const FeesAndLimitsTab({super.key, required this.api});

  final FinancialSettingsApi api;

  @override
  State<FeesAndLimitsTab> createState() => FeesAndLimitsTabState();
}
