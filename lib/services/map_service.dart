import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/geo_point.dart';
import 'package:bagsak_ani/localization/l10n.dart';

/// Raised when a map/geocoding lookup cannot be completed. Always carries a
/// message that is safe to show a buyer — raw exceptions never reach the UI.
class MapServiceException implements Exception {
  final String message;

  const MapServiceException(this.message);

  @override
  String toString() => message;
}

/// One search result from the geocoding provider.
class GeocodeResult {
  final GeoPoint point;
  final String address;

  const GeocodeResult({required this.point, required this.address});
}

/// Everything about *which* map provider is in use lives here.
///
/// BagsakAni draws Google Maps when the build has a `GOOGLE_MAPS_KEY` (see
/// `lib/widgets/map/maps_config.dart`) and OpenStreetMap tiles through
/// `flutter_map` otherwise — no key, offline, or the key rejected. This class
/// holds the OpenStreetMap settings and the zoom limits both maps share. Only
/// `LocationPickerMap` touches map provider details; no screen does.
class MapProviderConfig {
  const MapProviderConfig._();

  /// OpenStreetMap standard tiles. No API key and no billing account needed.
  static const String tileUrlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Attribution is required by the OpenStreetMap tile usage policy.
  static const String attribution = '© OpenStreetMap contributors';

  /// Sent as the tile `User-Agent`; OSM blocks unidentified bulk clients.
  static const String userAgentPackageName = 'com.example.bagsak_ani';

  static const double minZoom = 5;
  static const double maxZoom = 18;

  /// Zoom used when dropping the very first pin — close enough to pick out a
  /// street, wide enough to recognise the neighbourhood.
  static const double defaultZoom = 16;

  /// Zoom used when only a municipality is known.
  static const double areaZoom = 13;

  /// Turn-by-turn handoff. OpenStreetMap has no navigation app of its own, so
  /// directions open through the cross-platform Google Maps URL scheme, which
  /// launches the installed navigation app (or the browser) and needs no key.
  static const String externalDirectionsHost = 'www.google.com';
  static const String externalDirectionsPath = '/maps/dir/';

  /// Road routing for the in-app fallback route, from the public OSRM server
  /// (OpenStreetMap data, no key). Only called when the buyer explicitly asks
  /// for directions and the external app could not be opened.
  static const String routingHost = 'router.project-osrm.org';
}

/// Address to coordinate lookups (and back), plus the map provider config.
///
/// Geocoding runs against OpenStreetMap Nominatim over plain `http`, so no
/// extra plugin or API key is required. Every call fails soft: callers get a
/// [MapServiceException] with a readable message, never a raw error.
class MapService {
  static final MapService _instance = MapService._internal();
  factory MapService() => _instance;
  MapService._internal();

  static const String _nominatimHost = 'nominatim.openstreetmap.org';

  /// Nominatim's usage policy requires a real identifying User-Agent.
  static const Map<String, String> _headers = {
    'User-Agent': 'BagsakAni/1.0 (Iloilo agricultural marketplace)',
    'Accept': 'application/json',
  };

  static const Duration _timeout = Duration(seconds: 12);

  /// Reverse-geocode results keyed to ~11 m, so dragging a pin a few metres
  /// does not fire a fresh request.
  final Map<String, String> _reverseCache = {};

  /// Converts coordinates into a readable address such as
  /// "Barotac Nuevo, Iloilo, Philippines".
  ///
  /// Throws [MapServiceException] when the lookup fails; the caller decides
  /// whether to fall back to showing the raw coordinates.
  Future<String> reverseGeocode(GeoPoint point) async {
    final cacheKey =
        '${point.latitude.toStringAsFixed(4)},${point.longitude.toStringAsFixed(4)}';
    final cached = _reverseCache[cacheKey];
    if (cached != null) return cached;

    final uri = Uri.https(_nominatimHost, '/reverse', {
      'format': 'jsonv2',
      'lat': point.latitude.toStringAsFixed(6),
      'lon': point.longitude.toStringAsFixed(6),
      'zoom': '18',
      'addressdetails': '1',
    });

    final data = await _getJson(
      uri,
      failureMessage: l10n.couldNotLookUpTheAddress,
    );

    if (data is! Map<String, dynamic>) {
      throw MapServiceException(
        l10n.couldNotLookUpTheAddress,
      );
    }

    final address = _formatAddress(data);
    if (address.isEmpty) {
      throw MapServiceException(
        l10n.noAddressWasFoundForThis,
      );
    }

    _reverseCache[cacheKey] = address;
    return address;
  }

  /// Reverse geocoding that never throws — returns the readable address when
  /// one is available and the plain coordinates otherwise. Used where a
  /// missing address should not interrupt the buyer.
  Future<String> reverseGeocodeOrCoordinates(GeoPoint point) async {
    try {
      return await reverseGeocode(point);
    } on MapServiceException {
      return point.formattedCoordinates;
    } catch (e) {
      debugPrint('[MapService] Reverse geocoding failed: $e');
      return point.formattedCoordinates;
    }
  }

  /// Finds coordinates for a typed address. Results are biased towards the
  /// Philippines so a barangay name resolves locally rather than worldwide.
  Future<List<GeocodeResult>> searchAddress(String query, {int limit = 5}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final uri = Uri.https(_nominatimHost, '/search', {
      'format': 'jsonv2',
      'q': trimmed,
      'countrycodes': 'ph',
      'addressdetails': '1',
      'limit': '$limit',
    });

    final data = await _getJson(
      uri,
      failureMessage: l10n.couldNotSearchForThatAddress,
    );

    if (data is! List) return const [];

    final results = <GeocodeResult>[];
    for (final raw in data) {
      if (raw is! Map<String, dynamic>) continue;
      final point = GeoPoint.tryParse(raw['lat'], raw['lon']);
      if (point == null) continue;
      final address = _formatAddress(raw);
      results.add(
        GeocodeResult(
          point: point,
          address: address.isNotEmpty ? address : point.formattedCoordinates,
        ),
      );
    }
    return results;
  }

  Future<dynamic> _getJson(Uri uri, {required String failureMessage}) async {
    try {
      final response = await http.get(uri, headers: _headers).timeout(_timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw MapServiceException(failureMessage);
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on MapServiceException {
      rethrow;
    } on http.ClientException {
      // Covers a dropped connection on mobile and a failed fetch on web.
      throw MapServiceException(
        l10n.noInternetConnectionPleaseCheckYour,
      );
    } on FormatException {
      throw MapServiceException(failureMessage);
    } catch (e) {
      // `dart:io` is deliberately not imported here so this file also compiles
      // for Flutter Web; socket/timeout failures are matched by name instead.
      debugPrint('[MapService] Request failed for $uri: $e');
      final message = e.toString();
      if (message.contains('TimeoutException')) {
        throw MapServiceException(
          l10n.theAddressLookupTookTooLong,
        );
      }
      if (message.contains('SocketException') ||
          message.contains('Failed host lookup') ||
          message.contains('Failed to fetch') ||
          message.contains('XMLHttpRequest')) {
        throw MapServiceException(
          l10n.noInternetConnectionPleaseCheckYour,
        );
      }
      throw MapServiceException(failureMessage);
    }
  }

  /// Builds a short, human-readable address from a Nominatim payload,
  /// preferring the locality parts a buyer recognises over the full postal
  /// string ("Barotac Nuevo, Iloilo, Philippines").
  String _formatAddress(Map<String, dynamic> data) {
    final address = data['address'];
    if (address is Map) {
      final parts = <String>[];

      void add(dynamic value) {
        final text = value?.toString().trim() ?? '';
        if (text.isNotEmpty && !parts.contains(text)) parts.add(text);
      }

      add(address['village'] ??
          address['suburb'] ??
          address['neighbourhood'] ??
          address['hamlet'] ??
          address['road']);
      add(address['town'] ??
          address['city'] ??
          address['municipality'] ??
          address['county']);
      add(address['state'] ?? address['province'] ?? address['region']);
      add(address['country']);

      if (parts.isNotEmpty) {
        return parts.take(4).join(', ');
      }
    }

    return data['display_name']?.toString().trim() ?? '';
  }
}

/// Shared map service used throughout the app.
final MapService mapService = MapService();
