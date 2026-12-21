import '../api/enum_by_backend_name.dart';

/// An account's status (`AccountStatus`).
enum AccountState {
  active('ACTIVE', 'Active'),
  inactive('INACTIVE', 'Inactive'),
  frozen('FROZEN', 'Frozen'),
  closed('CLOSED', 'Closed');

  const AccountState(this.backendName, this.label);

  final String backendName;
  final String label;

  static AccountState? parse(Object? value) =>
      enumByBackendName(AccountState.values, value, (s) => s.backendName);
}
