import 'package:flutter/material.dart';

import '../branches/branch.dart';
import '../common/dates.dart';
import '../common/figure_strip.dart';
import '../common/page_title.dart';
import 'audit_tab.dart';
import 'report_api.dart';
import 'report_choice.dart';
import 'report_picker.dart';
import 'report_section.dart';
import 'report_tab.dart';
import 'report_table.dart';
import 'reports_page.dart';
import 'statement_tab.dart';
import 'trial_balance_tab.dart';

/// The state of [ReportsPage]: the chosen report and the branches.
class ReportsPageState extends State<ReportsPage> {
  static const _everyone = [
    ReportChoice(
      keyName: 'transactions',
      title: 'Transactions',
      description: 'Money in and out, by type and by day',
    ),
    ReportChoice(
      keyName: 'collections',
      title: 'Collector collections',
      description: 'What each collector took in and handed in',
    ),
    ReportChoice(
      keyName: 'portfolio',
      title: 'Loan portfolio',
      description: 'Active and overdue loans',
    ),
    ReportChoice(
      keyName: 'statement',
      title: 'Statement',
      description: "One account's transactions",
    ),
  ];
  static const _administratorsOnly = [
    ReportChoice(
      keyName: 'audit',
      title: 'Audit log',
      description: 'Who did what, and when',
    ),
    ReportChoice(
      keyName: 'trialBalance',
      title: 'Trial balance',
      description: 'Debits and credits by ledger account',
    ),
  ];

  int _selected = 0;
  List<Branch> _branches = const [];

  @override
  void initState() {
    super.initState();
    if (widget.isAdministrator) _loadBranches();
  }

  Future<void> _loadBranches() async {
    try {
      final branches = await widget.branchApi.fetchBranches();
      if (mounted) setState(() => _branches = branches);
    } catch (_) {
      // The reports still work for every branch.
    }
  }

  DateTime get _today {
    final n = widget.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  Widget build(BuildContext context) {
    final admin = widget.isAdministrator;
    final api = widget.api;
    final branches = admin ? _branches : null;

    return Padding(
      key: const Key('page.reports'),
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageTitle('Reports', scopeBranch: widget.scopeBranch),
          const SizedBox(height: 20),
          ReportPicker(
            choices: [..._everyone, if (admin) ..._administratorsOnly],
            selected: _selected,
            onSelect: (index) => setState(() => _selected = index),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: IndexedStack(
              index: _selected,
              children: [
                ReportTab<TransactionReportData>(
                  keyPrefix: 'txReport',
                  today: _today,
                  branches: branches,
                  load: (f, t, b) => api.transactions(f!, t!, branchId: b),
                  pdf: (f, t, b) => api.transactionsPdf(f!, t!, branchId: b),
                  fileName: (f, t) => 'transactions-${isoDate(f!)}-${isoDate(t!)}',
                  savePdf: widget.savePdf,
                  printPdf: widget.printPdf,
                  body: _transactions,
                ),
                ReportTab<CollectionsReportData>(
                  keyPrefix: 'colReport',
                  today: _today,
                  branches: branches,
                  load: (f, t, b) => api.collections(f!, t!, branchId: b),
                  pdf: (f, t, b) => api.collectionsPdf(f!, t!, branchId: b),
                  fileName: (f, t) =>
                      'collector-collections-${isoDate(f!)}-${isoDate(t!)}',
                  savePdf: widget.savePdf,
                  printPdf: widget.printPdf,
                  body: _collections,
                ),
                ReportTab<PortfolioReportData>(
                  keyPrefix: 'loanReport',
                  today: _today,
                  dated: false,
                  branches: branches,
                  load: (_, __, b) => api.portfolio(branchId: b),
                  pdf: (_, __, b) => api.portfolioPdf(branchId: b),
                  fileName: (_, __) => 'loan-portfolio-${isoDate(_today)}',
                  savePdf: widget.savePdf,
                  printPdf: widget.printPdf,
                  body: _portfolio,
                ),
                StatementTab(
                  api: api,
                  today: _today,
                  savePdf: widget.savePdf,
                  printPdf: widget.printPdf,
                ),
                if (admin) AuditTab(api: api, today: _today),
                if (admin) TrialBalanceTab(api: api),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _transactions(BuildContext context, TransactionReportData r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FigureStrip(keyPrefix: 'txReport', figures: [
          ('Transactions', '${r.count}'),
          ('Amount', r.amount.toString()),
          ('Fees', r.fees.toString()),
        ]),
        const SizedBox(height: 16),
        if (r.totals.isNotEmpty)
          ReportSection(
            title: 'By type',
            child: ReportTable(
              keyPrefix: 'txReport.totals',
              columns: const ['Type', 'Count', 'Amount', 'Fees'],
              numeric: const {1, 2, 3},
              rows: [
                for (final t in r.totals)
                  [t.label, '${t.count}', t.amount.plain, t.fees.plain],
              ],
            ),
          ),
        const SizedBox(height: 24),
        ReportSection(
          title: 'By day',
          child: r.rows.isEmpty
              ? const Text('No transactions in these dates.', key: Key('txReport.none'))
              : ReportTable(
                  keyPrefix: 'txReport.rows',
                  columns: const ['Date', 'Branch', 'Type', 'Count', 'Amount', 'Fees'],
                  numeric: const {3, 4, 5},
                  rows: [
                    for (final row in r.rows)
                      [
                        isoDate(row.date),
                        row.branchName ?? '—',
                        row.typeLabel,
                        '${row.count}',
                        row.amount.plain,
                        row.fees.plain,
                      ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _collections(BuildContext context, CollectionsReportData r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FigureStrip(keyPrefix: 'colReport', figures: [
          ('Collected', r.collected.toString()),
          ('Expected', r.expected.toString()),
          ('Counted', r.counted.toString()),
          ('Surplus', r.surplus.toString()),
        ]),
        const SizedBox(height: 16),
        ReportSection(
          title: "Collectors' days",
          child: r.days.isEmpty
              ? const Text('No collections in these dates.', key: Key('colReport.none'))
              : ReportTable(
                  keyPrefix: 'colReport.days',
                  columns: const ['Date', 'Collector', 'Branch', 'Payments', 'Amount', 'Failed'],
                  numeric: const {3, 4, 5},
                  rows: [
                    for (final d in r.days)
                      [
                        isoDate(d.date),
                        d.collectorName,
                        d.branchName ?? '—',
                        '${d.payments}',
                        d.amount.plain,
                        '${d.failedPayments}',
                      ],
                  ],
                ),
        ),
        const SizedBox(height: 24),
        ReportSection(
          title: 'Handed in',
          child: r.handovers.isEmpty
              ? const Text('No days handed in.')
              : ReportTable(
                  keyPrefix: 'colReport.handovers',
                  columns: const ['Handed in', 'Collector', 'Expected', 'Counted', 'Surplus', 'Status'],
                  numeric: const {2, 3, 4},
                  rows: [
                    for (final h in r.handovers)
                      [
                        h.submittedAt == null ? '—' : dateAndTime(h.submittedAt!),
                        h.collectorName,
                        h.expected.plain,
                        h.counted?.plain ?? '—',
                        h.surplus?.plain ?? '—',
                        h.approved
                            ? 'Approved${h.approvedBy == null ? '' : ' by ${h.approvedBy}'}'
                            : 'Waiting',
                      ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _portfolio(BuildContext context, PortfolioReportData r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FigureStrip(keyPrefix: 'loanReport', figures: [
          ('Active loans', '${r.activeLoans}'),
          ('Overdue loans', '${r.overdueLoans}'),
          ('Lent', r.amountLent.toString()),
          ('Still owed', r.outstanding.toString()),
          ('Overdue', r.overdue.toString()),
        ]),
        const SizedBox(height: 16),
        ReportSection(
          title: r.asOf == null ? 'Loans' : 'Loans as of ${dateAndTime(r.asOf!)}',
          child: r.loans.isEmpty
              ? const Text('No active loans.', key: Key('loanReport.none'))
              : ReportTable(
                  keyPrefix: 'loanReport.loans',
                  columns: const [
                    'Member', 'Branch', 'Product', 'Paid out', 'Lent', 'To repay',
                    'Paid', 'Still owed', 'Overdue', 'Next due',
                  ],
                  numeric: const {4, 5, 6, 7, 8},
                  rows: [
                    for (final l in r.loans)
                      [
                        l.memberName,
                        l.branchName ?? '—',
                        l.productName,
                        l.disbursementDate == null ? '—' : isoDate(l.disbursementDate!),
                        l.amount.plain,
                        l.totalToRepay.plain,
                        l.paid.plain,
                        l.outstanding.plain,
                        l.overdue.plain,
                        l.nextDueDate == null ? '—' : isoDate(l.nextDueDate!),
                      ],
                  ],
                ),
        ),
      ],
    );
  }
}
