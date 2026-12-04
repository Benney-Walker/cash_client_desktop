import 'provisioning_failure.dart';

/// A failed setup step or status check.
class ProvisioningException implements Exception {
  const ProvisioningException(this.failure, {this.detail});

  final ProvisioningFailure failure;

  /// The backend's message or the local cause, for logs. Never shown as is.
  final String? detail;

  @override
  String toString() => detail == null
      ? 'ProvisioningException(${failure.name})'
      : 'ProvisioningException(${failure.name}: $detail)';
}
