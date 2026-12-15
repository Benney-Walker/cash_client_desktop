import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../branches/branch.dart';
import '../branches/branch_api.dart';
import '../common/branch_chip.dart';
import '../common/money.dart';
import '../common/names.dart';
import '../common/section_block.dart';
import '../common/step_flow.dart';
import '../members/member_api.dart' show commonFailureMessage;
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'dashboard_api.dart';

/// Where a waiting card leads. The shell turns it into a section (and, for
/// Approvals, a tab).
enum DashboardTarget {
  submissions,
  idDocuments,
  memberUpdates,
  loanApplications,
  pendingMembers,
}

/// The dashboard (layout D3, content D-C, owner decisions 24 November 2026):
/// a gradient headline with the period's deposits and withdrawals and how
/// much is waiting; cards with the waiting counts, each opening its page;
/// and two sections, the period's totals by type and the loan portfolio.
///
/// Every figure comes from an existing backend endpoint (there are no
/// dashboard endpoints), already limited to an Agent's branch. Each part
/// loads on its own, so one failure leaves the rest showing.
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.api,
    required this.branchApi,
    required this.staffName,
    required this.isAdministrator,
    required this.onOpen,
    this.scopeBranch,
    this.now = DateTime.now,
  });

  final DashboardApi api;
  final BranchApi branchApi;
  final String staffName;
  final bool isAdministrator;
  final ValueChanged<DashboardTarget> onOpen;

  /// An Agent's branch, for the "… branch only" chip (option B2).
  final String? scopeBranch;
  final DateTime Function() now;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

/// One part of the dashboard as it loads.
class _Slot<T> {
  T? value;
  Object? error;
  bool loading = false;
  int run = 0;
}

class _DashboardPageState extends State<DashboardPage> {
  static const _k = 'dashboard';
  static const double _twoColumnWidth = 900;
  static const double _rightColumnWidth = 360;
  static const double _bigFigureSize = 34;
  static const double _countSquare = 40;

  DashboardPeriod _period = DashboardPeriod.today;

  /// Administrators' branch choice; null is every branch.
  String? _branchId;
  List<Branch> _branches = const [];

  final _transactions = _Slot<TransactionSummary>();
  final _collections = _Slot<CollectionsSummary>();
  final _loans = _Slot<LoanPortfolioSummary>();
  final _counts = {
    for (final t in DashboardTarget.values) t: _Slot<int>(),
  };

  bool get _admin => widget.isAdministrator;

  /// The cards this role sees. Loan applications are Administrators' only:
  /// the backend lists every branch's to everyone, and only Administrators
  /// approve them, so on an Agent's branch dashboard the count would mislead.
  List<DashboardTarget> get _cards => [
        DashboardTarget.submissions,
        if (_admin) DashboardTarget.idDocuments,
        if (_admin) DashboardTarget.memberUpdates,
        if (_admin) DashboardTarget.loanApplications,
        DashboardTarget.pendingMembers,
      ];

  @override
  void initState() {
    super.initState();
    _refresh();
    if (_admin) _loadBranches();
  }

  Future<void> _loadBranches() async {
    try {
      final branches = await widget.branchApi.fetchBranches();
      if (mounted) setState(() => _branches = branches);
    } catch (_) {
      // Without the list the picker stays on every branch.
    }
  }

  Future<void> _fill<T>(_Slot<T> slot, Future<T> Function() load) async {
    final run = ++slot.run;
    setState(() {
      slot.loading = true;
      slot.error = null;
    });
    try {
      final value = await load();
      if (!mounted || run != slot.run) return;
      setState(() => slot.value = value);
    } catch (error) {
      if (!mounted || run != slot.run) return;
      setState(() => slot.error = error);
    } finally {
      if (mounted && run == slot.run) setState(() => slot.loading = false);
    }
  }

  void _refresh() {
    _loadMoney();
    _loadBranchParts();
    final api = widget.api;
    _fill(_counts[DashboardTarget.submissions]!, api.submissionsWaiting);
    if (_admin) {
      _fill(_counts[DashboardTarget.idDocuments]!, api.idDocumentsToReview);
      _fill(_counts[DashboardTarget.memberUpdates]!, api.memberUpdatesWaiting);
      _fill(
        _counts[DashboardTarget.loanApplications]!,
        api.loanApplicationsWaiting,
      );
    }
  }

  void _loadMoney() {
    final (from, to) = _period.range(widget.now());
    final branch = _branchId;
    _fill(
      _transactions,
      () => widget.api.transactions(from, to, branchId: branch),
    );
    _fill(
      _collections,
      () => widget.api.collections(from, to, branchId: branch),
    );
  }

  /// The parts that follow the branch choice but not the period.
  void _loadBranchParts() {
    final branch = _branchId;
    _fill(_loans, () => widget.api.loanPortfolio(branchId: branch));
    _fill(
      _counts[DashboardTarget.pendingMembers]!,
      () => widget.api.pendingMembers(branchId: branch),
    );
  }

  void _setPeriod(DashboardPeriod period) {
    if (period == _period) return;
    setState(() => _period = period);
    _loadMoney();
  }

  void _setBranch(String? branchId) {
    if (branchId == _branchId) return;
    setState(() => _branchId = branchId);
    _loadMoney();
    _loadBranchParts();
  }

  String get _scopeLabel {
    if (!_admin) {
      final branch = widget.scopeBranch;
      return branch == null ? 'Your branch' : '$branch branch';
    }
    final id = _branchId;
    if (id == null) return 'All branches';
    return _branches.where((b) => b.id == id).firstOrNull?.name ?? 'One branch';
  }

  String _greeting() {
    final hour = widget.now().hour;
    final part = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final first = displayName(widget.staffName).split(' ').first;
    return first.isEmpty ? part : '$part, $first';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('page.dashboard'),
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 48),
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PageTitle(_greeting(), scopeBranch: widget.scopeBranch),
            _controls(),
          ],
        ),
        if (_admin && _branchId != null) ...[
          const SizedBox(height: 12),
          const InfoNote(
            key: Key('$_k.branchNote'),
            text: 'The branch choice applies to pending members, money '
                'and loans. The other waiting counts cover every branch: '
                'those lists have no branch filter on the server.',
          ),
        ],
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final left = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _headline(context),
                const SizedBox(height: 24),
                _byTypeSection(context),
              ],
            );
            final right = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _waitingSection(context),
                const SizedBox(height: 24),
                _loansSection(context),
              ],
            );
            if (constraints.maxWidth < _twoColumnWidth) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [left, const SizedBox(height: 24), right],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 32),
                SizedBox(width: _rightColumnWidth, child: right),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _controls() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<DashboardPeriod>(
          key: const Key('$_k.period'),
          segments: [
            for (final p in DashboardPeriod.values)
              ButtonSegment(
                value: p,
                label: Text(p.label, key: Key('$_k.period.${p.name}')),
              ),
          ],
          selected: {_period},
          showSelectedIcon: false,
          onSelectionChanged: (s) => _setPeriod(s.single),
        ),
        if (_admin)
          SizedBox(
            width: 260,
            child: DropdownButtonFormField<String?>(
              key: const Key('$_k.branch'),
              initialValue: _branchId,
              isExpanded: true,
              decoration:
                  const InputDecoration(labelText: 'Branch', isDense: true),
              items: [
                const DropdownMenuItem(value: null, child: Text('All branches')),
                for (final b in _branches)
                  DropdownMenuItem(value: b.id, child: Text(b.name)),
              ],
              onChanged: _setBranch,
            ),
          ),
        IconButton(
          key: const Key('$_k.refresh'),
          tooltip: 'Refresh',
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  int? get _waitingTotal {
    var total = 0;
    for (final t in _cards) {
      if (t == DashboardTarget.pendingMembers) continue;
      final value = _counts[t]!.value;
      if (value == null) return null;
      total += value;
    }
    return total;
  }

  Widget _headline(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final summary = _transactions.value;
    final error = _transactions.error;

    final Widget figures;
    if (summary != null) {
      figures = Wrap(
        spacing: 32,
        runSpacing: 12,
        children: [
          _bigFigure(
            context,
            label: 'Deposits · ${_period.inSentence}',
            value: summary.deposits.toString(),
            valueKey: const Key('$_k.deposits'),
          ),
          _bigFigure(
            context,
            label: 'Withdrawals · ${_period.inSentence}',
            value: summary.withdrawals.toString(),
            valueKey: const Key('$_k.withdrawals'),
          ),
        ],
      );
    } else {
      figures = Text(
        error != null
            ? "${_period.label}'s totals couldn't be loaded"
            : 'Loading ${_period.inSentence}…',
        key: const Key('$_k.money'),
        style: textTheme.titleMedium,
      );
    }

    return Container(
      key: const Key('$_k.headline'),
      padding: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_period.label} · $_scopeLabel',
            key: const Key('$_k.scope'),
            style: textTheme.labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          figures,
        ],
      ),
    );
  }

  Widget _bigFigure(
    BuildContext context, {
    required String label,
    required String value,
    required Key valueKey,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          key: valueKey,
          style: textTheme.headlineMedium?.copyWith(
            fontSize: _bigFigureSize,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  String get _waitingLine {
    final waiting = _waitingTotal;
    if (waiting == null) {
      return ' ';
    }
    if (waiting == 0) {
      return 'Nothing waiting for you';
    }
    return waiting == 1
        ? '1 thing waiting for you'
        : '$waiting things waiting for you';
  }

  Widget _waitingSection(BuildContext context) {
    final cards = _cards;
    return SectionBlock(
      key: const Key('$_k.waitingList'),
      title: 'Waiting for you',
      note: Text(_waitingLine, key: const Key('$_k.waiting')),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < cards.length; i++)
            _card(context, cards[i], first: i == 0),
        ],
      ),
    );
  }

  static (String, IconData) _cardInfo(DashboardTarget t) => switch (t) {
        DashboardTarget.submissions =>
          ('Collector days waiting', Icons.fact_check_outlined),
        DashboardTarget.idDocuments =>
          ('ID documents to review', Icons.badge_outlined),
        DashboardTarget.memberUpdates =>
          ('Member updates waiting', Icons.edit_note_outlined),
        DashboardTarget.loanApplications =>
          ('Loan applications waiting', Icons.request_quote_outlined),
        DashboardTarget.pendingMembers =>
          ('Members not yet active', Icons.person_add_alt_outlined),
      };

  Widget _card(
    BuildContext context,
    DashboardTarget target, {
    required bool first,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final slot = _counts[target]!;
    final (label, _) = _cardInfo(target);
    final value = slot.value;
    // Members not yet active aren't counted as waiting, so their square is
    // grey rather than yellow.
    final counted = target != DashboardTarget.pendingMembers;

    final Widget figure;
    if (value != null) {
      figure = Text(
        '$value',
        key: Key('$_k.count.${target.name}'),
        style: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: counted ? AppColors.onAccent : scheme.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    } else if (slot.error != null) {
      figure = Tooltip(
        message: "Couldn't load",
        child: Icon(
          Icons.error_outline,
          key: Key('$_k.countError.${target.name}'),
          size: 18,
          color: scheme.error,
        ),
      );
    } else {
      figure = Text('—', style: textTheme.titleMedium);
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: Key('$_k.card.${target.name}'),
        onTap: () => widget.onOpen(target),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            border: first
                ? null
                : Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Container(
                constraints: const BoxConstraints(
                  minWidth: _countSquare,
                  minHeight: _countSquare,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: counted ? AppColors.accent : scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                ),
                child: figure,
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: textTheme.bodyMedium)),
              Icon(Icons.arrow_forward, size: 18, color: scheme.onSurface),
            ],
          ),
        ),
      ),
    );
  }

  Widget _failed(String what, Object error, VoidCallback retry) {
    final scheme = Theme.of(context).colorScheme;
    final message = error is ApiException
        ? commonFailureMessage(error, action: 'see $what')
        : 'Something went wrong.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: TextStyle(color: scheme.error)),
        TextButton.icon(
          onPressed: retry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    );
  }

  Widget _byTypeSection(BuildContext context) {
    final summary = _transactions.value;
    final collections = _collections.value;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final Widget body;
    if (summary == null && _transactions.error != null) {
      body = _failed('reports', _transactions.error!, _loadMoney);
    } else if (summary == null) {
      body = const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary.byType.isEmpty)
            Text(
              'No transactions ${_period.inSentence}.',
              key: const Key('$_k.noTransactions'),
              style: textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          for (final t in summary.byType)
            _FigureRow(
              key: Key('$_k.type.${t.type}'),
              label: t.label,
              note: t.count == 1 ? '1 transaction' : '${t.count} transactions',
              value: t.amount,
            ),
          if (summary.byType.isNotEmpty) ...[
            const Divider(height: 20, thickness: 1),
            _FigureRow(
              key: const Key('$_k.fees'),
              label: 'Fees charged',
              value: summary.fees,
            ),
          ],
          if (collections != null) ...[
            _FigureRow(
              key: const Key('$_k.collected'),
              label: 'Collected in the field',
              value: collections.collected,
            ),
            if (collections.counted.isPositive)
              _FigureRow(
                key: const Key('$_k.counted'),
                label: 'Counted at the office',
                value: collections.counted,
              ),
          ],
        ],
      );
    }

    return SectionBlock(
      key: const Key('$_k.byType'),
      title: 'Money ${_period.inSentence}',
      child: body,
    );
  }

  Widget _loansSection(BuildContext context) {
    final loans = _loans.value;

    final Widget body;
    if (loans == null && _loans.error != null) {
      body = _failed('loans', _loans.error!, _loadBranchParts);
    } else if (loans == null) {
      body = const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FigureRow(
            key: const Key('$_k.loans.active'),
            label: 'Active loans',
            count: loans.activeLoans,
          ),
          _FigureRow(
            key: const Key('$_k.loans.overdueCount'),
            label: 'Overdue loans',
            count: loans.overdueLoans,
          ),
          const Divider(height: 20),
          _FigureRow(label: 'Amount lent', value: loans.amountLent),
          _FigureRow(
            key: const Key('$_k.loans.outstanding'),
            label: 'Still owed',
            value: loans.outstanding,
          ),
          _FigureRow(
            key: const Key('$_k.loans.overdue'),
            label: 'Overdue',
            value: loans.overdue,
          ),
        ],
      );
    }

    return SectionBlock(
      key: const Key('$_k.loans'),
      title: 'Loans now',
      child: body,
    );
  }
}

/// A label with an amount or a count on the right.
class _FigureRow extends StatelessWidget {
  const _FigureRow({
    super.key,
    required this.label,
    this.note,
    this.value,
    this.count,
  });

  final String label;
  final String? note;
  final Money? value;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final figure = value?.toString() ?? '${count ?? ''}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.bodyMedium),
                if (note != null)
                  Text(
                    note!,
                    style: textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          Text(
            figure,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
