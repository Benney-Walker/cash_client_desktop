import 'device_status.dart';

/// The answer to the start-up status check.
class StatusCheck {
  const StatusCheck({required this.status, this.updatedConfig});

  final DeviceStatus status;

  /// A newer signed config, sent only when the credit union's name or
  /// backend changed. It still has to be verified before it's used.
  final String? updatedConfig;
}
