import 'package:flutter/material.dart';

import '../common/page_title.dart';
import '../loans/products_tab.dart';
import 'fees_and_limits_tab.dart';
import 'financial_settings_page.dart';

/// The state of [FinancialSettingsPage]: which tab is open.
class FinancialSettingsPageState extends State<FinancialSettingsPage>
    with SingleTickerProviderStateMixin {
  static const _k = 'financialSettings';
  static const _tabCount = 2;

  late final _tabs = TabController(length: _tabCount, vsync: this)
    ..addListener(() {
      if (mounted) setState(() {});
    });

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('page.financialSettings'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageTitle('Financial settings'),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(key: Key('$_k.tab.fees'), text: 'Fees and limits'),
                Tab(key: Key('$_k.tab.products'), text: 'Loan products'),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: IndexedStack(
              index: _tabs.index,
              children: [
                FeesAndLimitsTab(api: widget.api, onSaved: widget.onSaved),
                ProductsTab(
                  api: widget.loanApi,
                  isManager: true,
                  onChanged: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
