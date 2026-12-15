/// The two roles the desktop app is for. Values match the backend's `Roles`
/// enum (`ADMINISTRATOR`, `AGENT`).
enum StaffRole {
  administrator('ADMINISTRATOR', 'Administrator'),
  agent('AGENT', 'Agent');

  const StaffRole(this.backendName, this.label);

  final String backendName;
  final String label;
}
