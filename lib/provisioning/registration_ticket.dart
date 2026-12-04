/// The short-lived token from registering this computer, kept in memory
/// only and used to send the setup code.
class RegistrationTicket {
  const RegistrationTicket({required this.token, required this.expiresAt});

  /// Ask for a new token this long before the old one runs out, so it
  /// doesn't expire on the way to the server.
  static const Duration safetyMargin = Duration(seconds: 30);

  final String token;
  final DateTime expiresAt;

  bool isUsableAt(DateTime now) => now.add(safetyMargin).isBefore(expiresAt);
}
