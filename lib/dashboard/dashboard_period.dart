/// Which days the dashboard's money figures add up (owner decision 24
/// November 2026: today, with a switch to this week or this month).
enum DashboardPeriod {
  today('Today', 'today'),
  week('This week', 'this week'),
  month('This month', 'this month');

  const DashboardPeriod(this.label, this.inSentence);

  final String label;

  /// For sentences: "GH₵ 100.00 deposited today".
  final String inSentence;

  /// The first and last day counted, both included. A week starts on
  /// Monday; a month on its first day. Both end today.
  (DateTime, DateTime) range(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      DashboardPeriod.today => (today, today),
      DashboardPeriod.week => (
          today.subtract(Duration(days: today.weekday - DateTime.monday)),
          today,
        ),
      DashboardPeriod.month => (DateTime(today.year, today.month), today),
    };
  }
}
