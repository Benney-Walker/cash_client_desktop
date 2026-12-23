/// The two roles the desktop app is for. Values match the backend's `Roles`
/// enum (`MANAGER`, `AGENT`).
enum StaffRole {
  manager('MANAGER', 'Manager'),
  agent('AGENT', 'Agent');

  const StaffRole(this.backendName, this.label);

  final String backendName;
  final String label;
}
