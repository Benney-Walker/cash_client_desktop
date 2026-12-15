/// The three staff roles, with the backend's names (`Roles` enum).
enum StaffRoleOption {
  administrator('ADMINISTRATOR', 'Administrator', 'All branches'),
  agent('AGENT', 'Agent', 'One active agent per branch'),
  collector('COLLECTOR', 'Collector', 'Uses the mobile app only');

  const StaffRoleOption(this.backendName, this.label, this.hint);

  final String backendName;
  final String label;
  final String hint;

  /// Applies a tap on [tapped] to [current], following the backend's rule
  /// that a collector can't have any other role
  /// (`StaffService.requireValidRoleCombination`). Choosing Collector clears
  /// the others; choosing Administrator or Agent clears Collector.
  static Set<StaffRoleOption> toggle(
    Set<StaffRoleOption> current,
    StaffRoleOption tapped,
  ) {
    final next = {...current};
    if (next.contains(tapped)) {
      next.remove(tapped);
      return next;
    }
    if (tapped == collector) return {collector};
    next
      ..remove(collector)
      ..add(tapped);
    return next;
  }
}
