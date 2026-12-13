import 'dart:math' as math;

/// A single validated geographic coordinate pair.
///
/// Deliberately free of any map-package types so the map provider (Google
/// Maps with an OpenStreetMap / flutter_map fallback) can be swapped without
/// touching the models, services or screens that pass locations around.
class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);

  static const double minLatitude = -90.0;
  static const double maxLatitude = 90.0;
  static const double minLongitude = -180.0;
  static const double maxLongitude = 180.0;

  /// Mean Earth radius used for great-circle distance.
  static const double earthRadiusKm = 6371.0088;

  static bool isValidLatitude(double? value) =>
      value != null &&
      !value.isNaN &&
      value >= minLatitude &&
      value <= maxLatitude;

  static bool isValidLongitude(double? value) =>
      value != null &&
      !value.isNaN &&
      value >= minLongitude &&
      value <= maxLongitude;

  /// Builds a point only when both halves are present and in range; returns
  /// null otherwise. Sellers and orders created before this feature have no
  /// coordinates at all, so callers must handle null everywhere.
  static GeoPoint? tryCreate(double? latitude, double? longitude) {
    if (!isValidLatitude(latitude) || !isValidLongitude(longitude)) {
      return null;
    }
    return GeoPoint(latitude!, longitude!);
  }

  /// Parses coordinates out of a JSON payload. Django serialises
  /// `DecimalField` as a string, so numbers and strings are both accepted.
  static GeoPoint? tryParse(dynamic latitude, dynamic longitude) {
    return tryCreate(parseCoordinate(latitude), parseCoordinate(longitude));
  }

  /// Single coordinate out of dynamic JSON, or null when absent/unparseable.
  static double? parseCoordinate(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  /// Straight-line (great-circle) distance in kilometres.
  ///
  /// This is not a road or driving distance — never label it as one.
  double distanceKmTo(GeoPoint other) {
    final dLat = _radians(other.latitude - latitude);
    final dLon = _radians(other.longitude - longitude);
    final lat1 = _radians(latitude);
    final lat2 = _radians(other.latitude);

    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.asin(math.sqrt(a.clamp(0.0, 1.0)));

    return earthRadiusKm * c;
  }

  static double _radians(double degrees) => degrees * math.pi / 180.0;

  /// "10.89400, 122.70340" — the form shown under a selected pin.
  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  /// Six decimal places, matching the backend DecimalField precision.
  Map<String, dynamic> toJson() => {
        'latitude': latitude.toStringAsFixed(6),
        'longitude': longitude.toStringAsFixed(6),
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoPoint &&
          other.latitude == latitude &&
          other.longitude == longitude);

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($formattedCoordinates)';
}

/// A coordinate pair together with the human-readable address it resolves to.
///
/// This is what the location picker hands back, and what checkout stores on the
/// order (`delivery_latitude`, `delivery_longitude`, `delivery_address`).
class ResolvedLocation {
  final GeoPoint point;
  final String address;

  const ResolvedLocation({required this.point, this.address = ''});

  double get latitude => point.latitude;
  double get longitude => point.longitude;

  bool get hasAddress => address.trim().isNotEmpty;

  /// The address when we have one, otherwise the raw coordinates — so the UI
  /// always has something to show even when reverse geocoding fails.
  String get displayLabel => hasAddress ? address : point.formattedCoordinates;

  ResolvedLocation copyWith({GeoPoint? point, String? address}) =>
      ResolvedLocation(
        point: point ?? this.point,
        address: address ?? this.address,
      );

  static ResolvedLocation? tryParse(
    dynamic latitude,
    dynamic longitude, {
    String address = '',
  }) {
    final point = GeoPoint.tryParse(latitude, longitude);
    if (point == null) return null;
    return ResolvedLocation(point: point, address: address);
  }
}

/// Formats a straight-line distance for display, e.g. "5.8 km" or "850 m".
String formatDistanceKm(double? distanceKm) {
  if (distanceKm == null || distanceKm.isNaN || distanceKm.isInfinite) {
    return '';
  }
  if (distanceKm < 1) {
    return '${(distanceKm * 1000).round()} m';
  }
  return '${distanceKm.toStringAsFixed(1)} km';
}
