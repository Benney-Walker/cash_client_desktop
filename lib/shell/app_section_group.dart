/// The groups in the sidebar (chosen design 05 C), top to bottom. Settings
/// sits in [bottom], which has no heading.
enum AppSectionGroup {
  dailyWork('Daily work'),
  lending('Lending'),
  office('Office'),
  bottom('');

  const AppSectionGroup(this.label);

  /// The small heading above the group's items; empty for [bottom].
  final String label;
}
