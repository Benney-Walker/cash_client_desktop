import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import 'point_payment.dart';

/// One point on a collector's day (`LocationPointResponse`). Times are the
/// backend's local times (Africa/Accra), shown as they are.
@immutable
class LocationPoint {
  const LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.accuracyMeters,
    this.batteryPercent,
    this.atPayment = false,
    this.receivedAt,
    this.payment,
  });

  final double latitude;
  final double longitude;
  final DateTime recordedAt;
  final double? accuracyMeters;
  final int? batteryPercent;

  /// Taken when a payment was recorded (`trigger` PAYMENT) rather than the
  /// regular 5-minute point.
  final bool atPayment;
  final DateTime? receivedAt;

  /// The payment, once it has reached the backend. A payment recorded
  /// offline can arrive after its point, so a payment point may have none.
  final PointPayment? payment;

  /// Sent well after it was taken: the phone was offline.
  bool get sentLater {
    final received = receivedAt;
    return received != null &&
        received.difference(recordedAt) > const Duration(minutes: 10);
  }

  static LocationPoint? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final lat = jsonDouble(json['latitude']);
    final lng = jsonDouble(json['longitude']);
    final recorded = DateTime.tryParse(jsonText(json['recordedAt']) ?? '');
    if (lat == null || lng == null || recorded == null) return null;
    return LocationPoint(
      latitude: lat,
      longitude: lng,
      recordedAt: recorded,
      accuracyMeters: jsonDouble(json['accuracyMeters']),
      batteryPercent: jsonDouble(json['batteryPercent'])?.round(),
      atPayment: json['trigger'] == 'PAYMENT',
      receivedAt: DateTime.tryParse(jsonText(json['receivedAt']) ?? ''),
      payment: PointPayment.fromJson(json['payment']),
    );
  }
}
