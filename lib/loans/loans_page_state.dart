import 'package:flutter/material.dart';

import '../approvals/review_queue.dart';
import '../common/gradient_button.dart';
import '../common/page_title.dart';
import 'active_loans_tab.dart';
import 'loan_api.dart';
import 'loan_application_flow.dart';
import 'loan_application_pane.dart';
import 'loan_labels.dart';
import 'loans_page.dart';
import 'products_tab.dart';

/// The state of [LoansPage]: the tab, the products and the application flow.
class LoansPageState extends State<LoansPage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this)
    ..addListener(() {
      if (mounted) setState(() {});
    });
  bool _applying = false;
  int? _waiting;

  /// Products, for working out what each application costs.
  List<LoanProduct> _products = const [];

  /// Bumped to rebuild the Applications list after a new application.
  int _applicationsRun = 0;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await widget.api.products();
      if (mounted) setState(() => _products = products);
    } catch (_) {
      // Without products the panes leave out the repayment figures.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_applying) {
      return LoanApplicationFlow(
        api: widget.api,
        memberApi: widget.memberApi,
        onClose: () => setState(() {
          _applying = false;
          _applicationsRun++;
        }),
      );
    }

    return Padding(
      key: const Key('page.loans'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                // Only Active loans is limited to an Agent's branch.
                child: PageTitle(
                  'Loans',
                  scopeBranch: _tabs.index == 1 ? widget.scopeBranch : null,
                ),
              ),
              GradientButton(
                key: const Key('loans.apply'),
                onPressed: () => setState(() => _applying = true),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add),
                    SizedBox(width: 8),
                    Text('New application'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(
                  key: const Key('loans.tab.applications'),
                  text: _waiting == null || _waiting == 0
                      ? 'Applications'
                      : 'Applications ($_waiting)',
                ),
                const Tab(key: Key('loans.tab.active'), text: 'Active loans'),
                const Tab(key: Key('loans.tab.products'), text: 'Products'),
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
                ReviewQueue<LoanApplicationStatus, LoanApplicationRecord>(
                  key: ValueKey('applications-$_applicationsRun'),
                  keyPrefix: 'loanApp',
                  statuses: LoanApplicationStatus.values,
                  statusLabel: (s) => s.label,
                  statusKey: (s) => s.name,
                  load: (s, page) => widget.api.applications(s, page: page),
                  idOf: (a) => a.id,
                  titleOf: (a) => a.memberName,
                  subtitleOf: (a) => [
                    amountAndTerm(a.requestedAmount, a.termMonths),
                    a.productName,
                    if (a.branchName != null) a.branchName!,
                  ].join(' · '),
                  pane: (a, onReviewed) => LoanApplicationPane(
                    api: widget.api,
                    memberApi: widget.memberApi,
                    application: a,
                    product: _products
                        .where((p) => p.id == a.productId)
                        .firstOrNull,
                    isAdministrator: widget.isAdministrator,
                    onReviewed: onReviewed,
                  ),
                  emptyText: (s) => switch (s) {
                    LoanApplicationStatus.pending =>
                      'No loan applications are waiting.',
                    LoanApplicationStatus.approved =>
                      'No approved applications yet.',
                    LoanApplicationStatus.rejected =>
                      'No rejected applications.',
                  },
                  nothingSelected: 'Choose an application on the left to '
                      'see what the member asked for and what it costs.',
                  nothingSelectedIcon: Icons.request_quote_outlined,
                  onWaitingCount: (n) => setState(() => _waiting = n),
                ),
                ActiveLoansTab(api: widget.api),
                ProductsTab(
                  api: widget.api,
                  isAdministrator: widget.isAdministrator,
                  onChanged: _loadProducts,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
