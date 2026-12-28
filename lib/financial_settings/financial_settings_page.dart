import 'package:flutter/material.dart';

import '../loans/loan_api.dart';
import 'financial_settings_api.dart';
import 'financial_settings_page_state.dart';

/// The Financial settings section, Managers only (owner decisions
/// 28 December 2026): two tabs, "Fees and limits" and "Loan products"
/// (moved here from Loans).
class FinancialSettingsPage extends StatefulWidget {
  const FinancialSettingsPage({
    super.key,
    required this.api,
    required this.loanApi,
  });

  final FinancialSettingsApi api;
  final LoanApi loanApi;

  @override
  State<FinancialSettingsPage> createState() => FinancialSettingsPageState();
}
