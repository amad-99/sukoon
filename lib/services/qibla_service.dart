import 'dart:math' as math;

import '../utils/constants.dart';

/// Offline Qibla bearing via great-circle formula to the Kaaba.
class QiblaService {
  /// Returns initial bearing in degrees [0, 360) from [lat]/[lng] to Mecca.
  double bearingToKaaba({required double latitude, required double longitude}) {
    return _greatCircleBearing(
      fromLat: latitude,
      fromLng: longitude,
      toLat: AppConstants.kaabaLatitude,
      toLng: AppConstants.kaabaLongitude,
    );
  }

  /// Shortest signed angle difference (degrees) from device heading to Qibla.
  /// Positive = turn clockwise.
  double qiblaOffset({
    required double deviceHeading,
    required double qiblaBearing,
  }) {
    // Dart's `%` keeps the dividend's sign; normalize into [0, 360).
    var diff = (qiblaBearing - deviceHeading) % 360;
    if (diff < 0) diff += 360;
    if (diff > 180) diff -= 360;
    return diff;
  }

  double _greatCircleBearing({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    final lat1 = _toRadians(fromLat);
    final lat2 = _toRadians(toLat);
    final dLng = _toRadians(toLng - fromLng);

    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    final bearing = _toDegrees(math.atan2(y, x));
    return (bearing + 360) % 360;
  }

  double _toRadians(double degrees) => degrees * math.pi / 180;
  double _toDegrees(double radians) => radians * 180 / math.pi;
}
