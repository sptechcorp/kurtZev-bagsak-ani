import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:latlong2/latlong.dart' hide Path;

import '../../models/geo_point.dart';
import '../../services/location_service.dart';
import '../../services/map_service.dart';
import '../app_avatar.dart';
import '../../theme/app_colors.dart';
import '../motion.dart';
import 'maps_config.dart';

import 'package:bagsak_ani/theme/app_tokens.dart';
import 'package:bagsak_ani/localization/l10n.dart';
/// How a [MapMarkerData] is drawn.
enum MapMarkerStyle {
  /// A coloured icon pin with a label underneath (farm / order viewers).
  pin,

  /// A round store photo on a pointer, with a name pill above it (the buyers'
  /// Nearby Stores map).
  avatar,
}

/// One pin the map should draw, described without any map-package types so
/// screens never import `flutter_map` directly.
class MapMarkerData {
  /// Caller-owned identity (a shop id, for example), returned on tap.
  final String id;

  final GeoPoint point;
  final String label;

  /// Drawn in the marker's colour; defaults to the store icon.
  final IconData icon;
  final Color? color;

  /// Highlights the marker, e.g. the store whose preview card is open.
  final bool isSelected;

  /// Anything the host screen wants back when this marker is tapped.
  final Object? payload;

  final MapMarkerStyle style;

  /// Store / profile photo for [MapMarkerStyle.avatar]. When empty or broken
  /// the app's standard blank avatar is drawn — never a stand-in photo.
  final String? imageUrl;

  /// Short tag shown beside the label, e.g. "Nearby".
  final String badge;

  const MapMarkerData({
    required this.id,
    required this.point,
    this.label = '',
    this.icon = Icons.storefront,
    this.color,
    this.isSelected = false,
    this.payload,
    this.style = MapMarkerStyle.pin,
    this.imageUrl,
    this.badge = '',
  });
}

/// A GPS accuracy radius drawn as a soft circle around a point.
class MapAccuracyCircle {
  final GeoPoint center;

  /// Radius in metres, as reported by the phone's GPS.
  final double radiusMeters;
  final Color? color;

  const MapAccuracyCircle({
    required this.center,
    required this.radiusMeters,
    this.color,
  });
}

/// The one place in BagsakAni that talks to a map package.
///
/// Every location screen — the seller's farm pin, the buyer's drop-off picker,
/// and the read-only order/farm viewers — is built from this widget, so the map
/// provider is configured once and can be swapped without touching any screen.
///
/// Google Maps is drawn when the build has a key (`GOOGLE_MAPS_KEY`, see
/// `maps_config.dart`) and the Maps script loads. Otherwise — no key, offline,
/// script blocked, or Google rejecting the key (`gm_authFailure`) — the map is
/// OpenStreetMap tiles via `flutter_map`, configured in [MapProviderConfig].
/// Widget tests always use OpenStreetMap.
///
/// Selection uses a fixed centre pin: whatever sits under the crosshair is the
/// chosen point. Tapping the map moves the pin there too.
class LocationPickerMap extends StatefulWidget {
  /// Where the map opens. Falls back to the seller/marker location, then to
  /// the marketplace's home municipality — never to a hardcoded UI constant.
  final GeoPoint? initialLocation;

  /// The buyer's currently selected drop-off point.
  final GeoPoint? markerLocation;

  /// The seller's farm, shown with its own distinct marker.
  final GeoPoint? sellerLocation;

  /// Fires whenever the selected point changes (pan, tap, or GPS).
  final ValueChanged<GeoPoint>? onLocationSelected;

  /// Arbitrary pins to draw — the shops on the Nearby Stores map.
  final List<MapMarkerData> markers;

  /// Fires when the map itself is tapped, with the tapped coordinates. Used
  /// by the seller's "tap the map to place your store" flow.
  final ValueChanged<GeoPoint>? onMapTap;

  /// Fires when one of [markers] is tapped.
  final ValueChanged<MapMarkerData>? onMarkerTap;

  /// The viewer's own position, drawn as the standard blue "you are here"
  /// dot. Supplied by the host screen — this widget never polls for it.
  final GeoPoint? currentLocation;

  /// Draws the blue dot for [currentLocation].
  final bool showCurrentLocation;

  /// Shows the "Use My Location" button.
  final bool allowCurrentLocation;

  /// Whether the user may place or move the pin at all. False makes the map
  /// read-only (still pannable and zoomable) — used by the store/order/farm
  /// viewers.
  final bool allowLocationSelection;

  final bool showSellerMarker;
  final bool showDeliveryMarker;

  /// Shows the +/- zoom buttons.
  final bool showZoomControls;

  final String? sellerLabel;
  final String? deliveryLabel;

  final double initialZoom;

  /// Reported when a GPS fix cannot be obtained, so the host screen can show
  /// the message in its own style (snack bar, dialog, inline banner).
  final ValueChanged<String>? onLocationError;

  const LocationPickerMap({
    super.key,
    this.initialLocation,
    this.markerLocation,
    this.sellerLocation,
    this.onLocationSelected,
    this.markers = const [],
    this.onMapTap,
    this.onMarkerTap,
    this.currentLocation,
    this.showCurrentLocation = false,
    this.allowCurrentLocation = true,
    this.allowLocationSelection = true,
    this.showSellerMarker = false,
    this.showDeliveryMarker = true,
    this.showZoomControls = true,
    this.showCentrePin = true,
    this.sellerLabel,
    this.deliveryLabel,
    this.initialZoom = MapProviderConfig.defaultZoom,
    this.onLocationError,
    this.routePoints = const [],
    this.routeIsApproximate = false,
    this.bottomInset = 0,
    this.accuracyCircles = const [],
  });

  /// GPS accuracy radii to shade under the pins. Empty draws nothing.
  final List<MapAccuracyCircle> accuracyCircles;

  /// A route to draw, e.g. from the buyer to a store. Empty draws nothing.
  final List<GeoPoint> routePoints;

  /// Draws [routePoints] dashed, for a straight line used when no road route
  /// could be fetched — so it is never mistaken for a real road.
  final bool routeIsApproximate;

  /// Space at the bottom of the map covered by the host's own overlays (a
  /// preview card, for instance). The attribution and built-in controls are
  /// lifted above it so they stay visible.
  final double bottomInset;

  /// Whether selection uses the fixed centre crosshair. The store picker turns
  /// it off so the pin only appears where the seller actually taps.
  final bool showCentrePin;

  @override
  State<LocationPickerMap> createState() => LocationPickerMapState();
}

class LocationPickerMapState extends State<LocationPickerMap> {

  /// Last-resort centre when nothing else is known: the marketplace's home
  /// municipality, taken from the existing LocationService constants rather
  /// than hardcoded in the UI.
  static final GeoPoint _fallbackCentre = const GeoPoint(
    LocationService.defaultLatitude,
    LocationService.defaultLongitude,
  );

  MapController _mapController = MapController();

  GeoPoint? _selected;
  bool _isLocating = false;

  /// Bumped to force a fresh tile layer when the buyer taps Retry.
  int _tileEpoch = 0;
  bool _tilesFailed = false;
  bool _mapReady = false;

  /// True once the Google Maps script has loaded and the key was accepted.
  bool _useGoogle = false;
  gm.GoogleMapController? _gmap;

  /// The Google camera as last reported, for zoom and centre-pin selection.
  gm.CameraPosition? _gCamera;

  /// Where the map reopens after switching provider (OpenStreetMap -> Google
  /// once the script loads, Google -> OpenStreetMap if the key is rejected),
  /// so the view the buyer was looking at is kept.
  GeoPoint? _openAt;
  double? _openZoom;

  /// Google reports camera moves without saying whether a finger caused them,
  /// so moves made by this widget are marked and ignored for selection.
  DateTime _programmaticUntil = DateTime.fromMillisecondsSinceEpoch(0);
  bool _gSettled = false;
  bool _gUserMoving = false;

  /// Google markers are bitmaps: each pin is drawn once and cached.
  final Map<String, _GooglePin> _pinCache = {};
  final Set<String> _pinPending = {};

  /// A move or fit asked for while the Google map was still being created
  /// (just after the swap from OpenStreetMap); run once it is ready.
  VoidCallback? _pendingCamera;

  @override
  void initState() {
    super.initState();
    _selected = widget.markerLocation;
    if (googleMapsAvailable) {
      googleMapsFailed.addListener(_onGoogleFailed);
      // Script already loaded by an earlier map: open on Google straight away.
      _useGoogle = googleMapsReady;
      if (!_useGoogle) _waitForGoogle();
    }
  }

  /// Shows OpenStreetMap until the Maps script has loaded, then swaps to
  /// Google at the same view. Stays on OpenStreetMap if it never loads.
  void _waitForGoogle() {
    ensureGoogleMapsLoaded().then((ok) {
      if (!mounted || !ok || googleMapsFailed.value) return;
      setState(() {
        if (_mapReady) {
          final camera = _mapController.camera;
          _openAt = GeoPoint.tryCreate(
            camera.center.latitude,
            camera.center.longitude,
          );
          _openZoom = camera.zoom;
        }
        _useGoogle = true;
        _mapReady = false;
        _tilesFailed = false;
      });
    });
  }

  @override
  void dispose() {
    googleMapsFailed.removeListener(_onGoogleFailed);
    super.dispose();
  }

  /// Google rejected the key after the map was drawn: fall back to
  /// OpenStreetMap at the same place.
  void _onGoogleFailed() {
    if (!googleMapsFailed.value || !_useGoogle || !mounted) return;
    setState(() {
      final camera = _gCamera;
      if (camera != null) {
        _openAt = GeoPoint.tryCreate(
          camera.target.latitude,
          camera.target.longitude,
        );
        _openZoom = camera.zoom;
      }
      _useGoogle = false;
      _gmap = null;
      _mapReady = false;
      _pendingCamera = null;
      // A fresh controller for the new FlutterMap.
      _mapController = MapController();
    });
  }

  @override
  void didUpdateWidget(covariant LocationPickerMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    // A parent that swaps in a different marker (e.g. after reverse geocoding
    // resolved a searched address) re-centres the map.
    final incoming = widget.markerLocation;
    if (incoming != null && incoming != oldWidget.markerLocation) {
      _selected = incoming;
      if (_mapReady) _moveCamera(incoming, _currentZoom);
      return;
    }

    // Nearby Stores re-centres on the buyer once their GPS fix arrives.
    final focus = widget.initialLocation;
    if (focus != null && focus != oldWidget.initialLocation && _mapReady) {
      _moveCamera(focus, _currentZoom);
    }
  }

  /// Moves the camera, e.g. when a store is chosen from the list.
  void moveTo(GeoPoint point, {double? zoom}) {
    if (!_mapReady) {
      if (_useGoogle) _pendingCamera = () => moveTo(point, zoom: zoom);
      return;
    }
    _moveCamera(point, zoom ?? _currentZoom);
  }

  /// Zoom controls for hosts that draw their own floating buttons.
  void zoomIn() => _zoomBy(1);
  void zoomOut() => _zoomBy(-1);

  /// Frames every point, e.g. all stores when the buyer's location is unknown.
  void fitPoints(
    List<GeoPoint> points, {
    EdgeInsets padding = const EdgeInsets.all(48),
    double maxZoom = MapProviderConfig.defaultZoom,
  }) {
    if (points.isEmpty) return;
    if (!_mapReady) {
      if (_useGoogle) {
        _pendingCamera =
            () => fitPoints(points, padding: padding, maxZoom: maxZoom);
      }
      return;
    }
    if (points.length == 1) {
      moveTo(points.first, zoom: maxZoom);
      return;
    }
    if (_useGoogle) {
      _fitGoogle(points, padding, maxZoom);
      return;
    }
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: points.map(_toLatLng).toList(),
        padding: padding,
        maxZoom: maxZoom,
      ),
    );
  }

  GeoPoint get _centre =>
      widget.initialLocation ??
      widget.markerLocation ??
      widget.sellerLocation ??
      _fallbackCentre;

  static LatLng _toLatLng(GeoPoint point) =>
      LatLng(point.latitude, point.longitude);

  static gm.LatLng _toGoogle(GeoPoint point) =>
      gm.LatLng(point.latitude, point.longitude);

  /// The currently selected point, for hosts that read it on Confirm.
  GeoPoint? get selectedLocation => _selected;

  /// The zoom the map is showing now. Only meaningful once [_mapReady].
  double get _currentZoom => _useGoogle
      ? (_gCamera?.zoom ?? _openZoom ?? widget.initialZoom)
      : _mapController.camera.zoom;

  /// Moves whichever map is showing. Callers check [_mapReady] first.
  void _moveCamera(GeoPoint point, double zoom) {
    if (_useGoogle) {
      final map = _gmap;
      if (map == null) return;
      _markProgrammaticMove();
      map.moveCamera(gm.CameraUpdate.newLatLngZoom(_toGoogle(point), zoom));
      return;
    }
    _mapController.move(_toLatLng(point), zoom);
  }

  void _markProgrammaticMove() {
    _programmaticUntil = DateTime.now().add(const Duration(milliseconds: 1200));
  }

  /// Google's bounds fit takes a single padding and no zoom cap, so the
  /// camera is worked out here (Web Mercator, 256 px tiles) to honour the
  /// host's uneven padding and [maxZoom], as the OpenStreetMap fit does.
  void _fitGoogle(List<GeoPoint> points, EdgeInsets padding, double maxZoom) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final size = box.size;

    double toX(double lng) => (lng + 180) / 360;
    double toY(double lat) {
      final s = math.sin(lat * math.pi / 180).clamp(-0.9999, 0.9999);
      return 0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi);
    }

    var minX = double.infinity, maxX = -double.infinity;
    var minY = double.infinity, maxY = -double.infinity;
    for (final p in points) {
      final x = toX(p.longitude), y = toY(p.latitude);
      minX = math.min(minX, x);
      maxX = math.max(maxX, x);
      minY = math.min(minY, y);
      maxY = math.max(maxY, y);
    }

    final width = math.max(1.0, size.width - padding.horizontal);
    final height = math.max(1.0, size.height - padding.vertical);
    final spanX = maxX - minX, spanY = maxY - minY;
    final cap = math.max(maxZoom, MapProviderConfig.minZoom);
    var zoom = cap;
    if (spanX > 0 || spanY > 0) {
      final fitX = spanX > 0 ? width / (spanX * 256) : double.infinity;
      final fitY = spanY > 0 ? height / (spanY * 256) : double.infinity;
      zoom = math.log(math.min(fitX, fitY)) / math.ln2;
    }
    zoom = zoom.clamp(MapProviderConfig.minZoom, cap).toDouble();

    // Centre the points in the padded area, not in the whole map.
    final scale = 256 * math.pow(2, zoom);
    final cx = (minX + maxX) / 2 + (padding.right - padding.left) / 2 / scale;
    final cy = (minY + maxY) / 2 + (padding.bottom - padding.top) / 2 / scale;
    final centre = GeoPoint.tryCreate(
      (2 * math.atan(math.exp(math.pi * (1 - 2 * cy))) - math.pi / 2) *
          180 /
          math.pi,
      cx * 360 - 180,
    );
    if (centre != null) _moveCamera(centre, zoom);
  }

  void _select(GeoPoint point, {bool notify = true}) {
    if (!widget.allowLocationSelection) return;
    setState(() => _selected = point);
    if (notify) widget.onLocationSelected?.call(point);
  }

  void _onMapMoved(MapCamera camera, bool hasGesture) {
    if (!widget.allowLocationSelection || !widget.showCentrePin || !hasGesture) {
      return;
    }

    // Centre-pin selection: whatever is under the crosshair is the choice.
    final centre = GeoPoint.tryCreate(
      camera.center.latitude,
      camera.center.longitude,
    );
    if (centre != null) _select(centre);
  }

  void _onGoogleMoveStarted() {
    // The first moves come from the map opening; after that, a move this
    // widget did not start is the buyer panning or zooming.
    _gUserMoving =
        _gSettled && DateTime.now().isAfter(_programmaticUntil);
  }

  void _onGoogleIdle() {
    _gSettled = true;
    final byUser = _gUserMoving;
    _gUserMoving = false;
    if (!byUser || !widget.allowLocationSelection || !widget.showCentrePin) {
      return;
    }
    final camera = _gCamera;
    if (camera == null) return;
    final centre = GeoPoint.tryCreate(
      camera.target.latitude,
      camera.target.longitude,
    );
    if (centre != null) _select(centre);
  }

  /// A tap on either map: a tap outside the valid coordinate range is ignored
  /// rather than propagated as a bad location.
  void _onTapAt(double latitude, double longitude) {
    final point = GeoPoint.tryCreate(latitude, longitude);
    if (point == null) return;
    _select(point);
    widget.onMapTap?.call(point);
    if (widget.allowLocationSelection && widget.showCentrePin && _mapReady) {
      _moveCamera(point, _currentZoom);
    }
  }

  bool get _tapEnabled =>
      widget.allowLocationSelection || widget.onMapTap != null;

  void _zoomBy(double delta) {
    if (!_mapReady) return;
    if (_useGoogle) {
      final map = _gmap;
      if (map == null) return;
      _markProgrammaticMove();
      map.animateCamera(gm.CameraUpdate.zoomBy(delta));
      return;
    }
    final camera = _mapController.camera;
    final zoom = (camera.zoom + delta).clamp(
      MapProviderConfig.minZoom,
      MapProviderConfig.maxZoom,
    );
    _mapController.move(camera.center, zoom);
  }

  /// Moves the map to the device's location. Permission is requested here and
  /// only here — BagsakAni never asks for it in the background, and a refusal
  /// leaves manual selection fully usable.
  Future<void> useCurrentLocation() async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    try {
      final point = await locationService.getCurrentPoint();
      if (!mounted) return;

      _select(point);
      if (_mapReady) _moveCamera(point, MapProviderConfig.defaultZoom);
    } on LocationUnavailableException catch (e) {
      if (mounted) widget.onLocationError?.call(e.message);
    } catch (_) {
      if (mounted) {
        widget.onLocationError?.call(
          l10n.couldNotGetYourCurrentLocation,
        );
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _retryTiles() {
    setState(() {
      _tilesFailed = false;
      _tileEpoch++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (_useGoogle) _buildGoogleMap(context) else _buildOsmMap(),

        // Centre crosshair pin — the drop-off follows it while panning.
        if (widget.allowLocationSelection &&
            widget.showCentrePin &&
            widget.showDeliveryMarker)
          IgnorePointer(
            child: Center(
              child: Padding(
                // Lift the pin so its tip sits on the map centre.
                padding: const EdgeInsets.only(bottom: AppSpace.xxl),
                child: _pinIcon(
                  color: AppColors.error,
                  icon: Icons.location_on,
                  size: 42,
                ),
              ),
            ),
          ),

        if (_tilesFailed && !_useGoogle) _buildTileErrorBanner(),

        // Google draws its own attribution and logo.
        if (!_useGoogle) _buildAttribution(),

        if (widget.showZoomControls || widget.allowCurrentLocation)
          _buildControls(),
      ],
    );
  }

  Widget _buildOsmMap() {
    return FlutterMap(
      // A new FlutterMap (with a new controller) after a fallback from Google.
      key: ObjectKey(_mapController),
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _toLatLng(_openAt ?? _centre),
        initialZoom: _openZoom ?? widget.initialZoom,
        minZoom: MapProviderConfig.minZoom,
        maxZoom: MapProviderConfig.maxZoom,
        onMapReady: () {
          if (mounted) setState(() => _mapReady = true);
        },
        onPositionChanged: _onMapMoved,
        onTap: _tapEnabled
            ? (_, latLng) => _onTapAt(latLng.latitude, latLng.longitude)
            : null,
      ),
      children: [
        TileLayer(
          key: ValueKey('bagsakani-tiles-$_tileEpoch'),
          urlTemplate: MapProviderConfig.tileUrlTemplate,
          userAgentPackageName: MapProviderConfig.userAgentPackageName,
          maxNativeZoom: MapProviderConfig.maxZoom.toInt(),
          // A dropped tile must never take the screen down with it.
          errorTileCallback: (tile, error, stackTrace) {
            if (!_tilesFailed && mounted) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _tilesFailed = true);
              });
            }
          },
        ),
        if (widget.routePoints.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: widget.routePoints.map(_toLatLng).toList(),
                strokeWidth: 5,
                color: AppColors.primaryGreen.withValues(alpha: 0.85),
                borderStrokeWidth: 2,
                borderColor: AppColors.surface,
                pattern: widget.routeIsApproximate
                    ? const StrokePattern.dotted(spacingFactor: 2)
                    : const StrokePattern.solid(),
              ),
            ],
          ),
        if (widget.accuracyCircles.isNotEmpty)
          CircleLayer(
            circles: [
              for (final c in widget.accuracyCircles)
                if (c.radiusMeters > 0)
                  CircleMarker(
                    point: _toLatLng(c.center),
                    radius: c.radiusMeters,
                    useRadiusInMeter: true,
                    color: (c.color ?? AppColors.primaryGreen).withValues(alpha: 0.14),
                    borderColor: (c.color ?? AppColors.primaryGreen).withValues(alpha: 0.5),
                    borderStrokeWidth: 1.5,
                  ),
            ],
          ),
        MarkerLayer(markers: _buildMarkers()),
      ],
    );
  }

  Widget _buildGoogleMap(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return gm.GoogleMap(
      initialCameraPosition: gm.CameraPosition(
        target: _toGoogle(_openAt ?? _centre),
        zoom: _openZoom ?? widget.initialZoom,
      ),
      minMaxZoomPreference: const gm.MinMaxZoomPreference(
        MapProviderConfig.minZoom,
        MapProviderConfig.maxZoom,
      ),
      // BagsakAni draws its own zoom / location buttons.
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      compassEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      onMapCreated: (controller) {
        _gmap = controller;
        if (!mounted) return;
        setState(() => _mapReady = true);
        final pending = _pendingCamera;
        _pendingCamera = null;
        if (pending != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) pending();
          });
        }
      },
      onCameraMove: (position) => _gCamera = position,
      onCameraMoveStarted: _onGoogleMoveStarted,
      onCameraIdle: _onGoogleIdle,
      onTap: _tapEnabled
          ? (latLng) => _onTapAt(latLng.latitude, latLng.longitude)
          : null,
      markers: _buildGoogleMarkers(ratio),
      polylines: {
        if (widget.routePoints.length >= 2)
          gm.Polyline(
            polylineId: const gm.PolylineId('route'),
            points: widget.routePoints.map(_toGoogle).toList(),
            color: AppColors.primaryGreen.withValues(alpha: 0.85),
            width: 5,
            patterns: widget.routeIsApproximate
                ? [gm.PatternItem.dot, gm.PatternItem.gap(10)]
                : const <gm.PatternItem>[],
          ),
      },
      circles: {
        for (var i = 0; i < widget.accuracyCircles.length; i++)
          if (widget.accuracyCircles[i].radiusMeters > 0)
            gm.Circle(
              circleId: gm.CircleId('accuracy-$i'),
              center: _toGoogle(widget.accuracyCircles[i].center),
              radius: widget.accuracyCircles[i].radiusMeters,
              fillColor: (widget.accuracyCircles[i].color ??
                      AppColors.primaryGreen)
                  .withValues(alpha: 0.14),
              strokeColor: (widget.accuracyCircles[i].color ??
                      AppColors.primaryGreen)
                  .withValues(alpha: 0.5),
              strokeWidth: 2,
            ),
      },
    );
  }

  /// The same pins as [_buildMarkers], as Google bitmap markers.
  Set<gm.Marker> _buildGoogleMarkers(double ratio) {
    final markers = <gm.Marker>{};
    var z = 1;

    final ordered = [
      ...widget.markers.where((m) => !m.isSelected),
      ...widget.markers.where((m) => m.isSelected),
    ];
    for (final data in ordered) {
      final avatar = data.style == MapMarkerStyle.avatar;
      final pin = _googlePin(
        _PinSpec(
          label: data.label,
          badge: avatar ? data.badge : '',
          color: data.color ?? AppColors.primaryGreen,
          icon: avatar ? Icons.storefront : data.icon,
          selected: data.isSelected,
          avatar: avatar,
        ),
        ratio,
      );
      final onTap = widget.onMarkerTap;
      markers.add(
        gm.Marker(
          markerId: gm.MarkerId('store-marker-${data.id}'),
          position: _toGoogle(data.point),
          icon: pin.icon,
          anchor: pin.anchor,
          zIndexInt: z++,
          consumeTapEvents: onTap != null,
          onTap: onTap == null ? null : () => onTap(data),
        ),
      );
    }

    if (widget.showCurrentLocation && widget.currentLocation != null) {
      final pin = _googlePin(_PinSpec.dot(), ratio);
      markers.add(
        gm.Marker(
          markerId: const gm.MarkerId('current-location'),
          position: _toGoogle(widget.currentLocation!),
          icon: pin.icon,
          anchor: const Offset(0.5, 0.5),
          zIndexInt: z++,
          consumeTapEvents: true,
        ),
      );
    }

    if (widget.showSellerMarker && widget.sellerLocation != null) {
      final pin = _googlePin(
        _PinSpec(
          label: widget.sellerLabel ?? l10n.farmSeller,
          color: AppColors.primaryGreen,
          icon: Icons.storefront,
        ),
        ratio,
      );
      markers.add(
        gm.Marker(
          markerId: const gm.MarkerId('seller'),
          position: _toGoogle(widget.sellerLocation!),
          icon: pin.icon,
          anchor: pin.anchor,
          zIndexInt: z++,
          consumeTapEvents: true,
        ),
      );
    }

    // Same rule as the OpenStreetMap map: the fixed delivery pin only on
    // read-only maps, the crosshair otherwise.
    if (widget.showDeliveryMarker &&
        _selected != null &&
        !widget.allowLocationSelection) {
      final pin = _googlePin(
        _PinSpec(
          label: widget.deliveryLabel ?? l10n.deliveryLocation,
          color: AppColors.error,
          icon: Icons.location_on,
        ),
        ratio,
      );
      markers.add(
        gm.Marker(
          markerId: const gm.MarkerId('delivery'),
          position: _toGoogle(_selected!),
          icon: pin.icon,
          anchor: pin.anchor,
          zIndexInt: z++,
          consumeTapEvents: true,
        ),
      );
    }

    return markers;
  }

  /// The drawn bitmap for [spec], or Google's default pin in the right hue
  /// while it is being drawn (a frame or two).
  _GooglePin _googlePin(_PinSpec spec, double ratio) {
    final key = '${spec.cacheKey}@$ratio';
    final cached = _pinCache[key];
    if (cached != null) return cached;
    if (_pinPending.add(key)) {
      _drawGooglePin(spec, ratio).then((pin) {
        if (mounted) setState(() => _pinCache[key] = pin);
      }, onError: (Object _) {
        // Keep the default pin; never let a drawing error break the map.
      });
    }
    return _GooglePin(
      gm.BitmapDescriptor.defaultMarkerWithHue(
        HSVColor.fromColor(spec.color).hue,
      ),
      const Offset(0.5, 1),
    );
  }

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];

    // Host-supplied pins (the shops on the Nearby Stores map). The selected
    // one is drawn last so it is never hidden behind a neighbour.
    final ordered = [
      ...widget.markers.where((m) => !m.isSelected),
      ...widget.markers.where((m) => m.isSelected),
    ];
    for (final data in ordered) {
      if (data.style == MapMarkerStyle.avatar) {
        markers.add(
          Marker(
            // Keyed by store so a pin keeps its state (and doesn't replay its
            // entrance) when the selected one is moved to the top.
            key: ValueKey('store-marker-${data.id}'),
            point: _toLatLng(data.point),
            width: 180,
            height: data.isSelected ? 104 : 94,
            alignment: Alignment.topCenter,
            child: GestureDetector(
              onTap: widget.onMarkerTap == null
                  ? null
                  : () => widget.onMarkerTap!.call(data),
              behavior: HitTestBehavior.deferToChild,
              child: _StoreAvatarMarker(data: data),
            ),
          ),
        );
        continue;
      }

      markers.add(
        Marker(
          point: _toLatLng(data.point),
          width: 150,
          height: 74,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: widget.onMarkerTap == null
                ? null
                : () => widget.onMarkerTap!.call(data),
            behavior: HitTestBehavior.opaque,
            child: _labelledMarker(
              label: data.label,
              color: data.color ?? AppColors.primaryGreen,
              icon: data.icon,
              emphasised: data.isSelected,
            ),
          ),
        ),
      );
    }

    if (widget.showCurrentLocation && widget.currentLocation != null) {
      markers.add(
        Marker(
          point: _toLatLng(widget.currentLocation!),
          width: 26,
          height: 26,
          child: const IgnorePointer(child: _CurrentLocationDot()),
        ),
      );
    }

    if (widget.showSellerMarker && widget.sellerLocation != null) {
      markers.add(
        Marker(
          point: _toLatLng(widget.sellerLocation!),
          width: 150,
          height: 74,
          alignment: Alignment.topCenter,
          child: _labelledMarker(
            label: widget.sellerLabel ?? l10n.farmSeller,
            color: AppColors.primaryGreen,
            icon: Icons.storefront,
          ),
        ),
      );
    }

    // While panning, the live pin is the centre crosshair; the fixed marker is
    // only drawn for read-only maps so the two never appear twice.
    final showFixedDeliveryMarker = widget.showDeliveryMarker &&
        _selected != null &&
        !widget.allowLocationSelection;

    if (showFixedDeliveryMarker) {
      markers.add(
        Marker(
          point: _toLatLng(_selected!),
          width: 170,
          height: 74,
          alignment: Alignment.topCenter,
          child: _labelledMarker(
            label: widget.deliveryLabel ?? l10n.deliveryLocation,
            color: AppColors.error,
            icon: Icons.location_on,
          ),
        ),
      );
    }

    return markers;
  }

  Widget _labelledMarker({
    required String label,
    required Color color,
    required IconData icon,
    bool emphasised = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _pinIcon(color: color, icon: icon, size: emphasised ? 44 : 38),
        if (label.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xxs),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xs),
            decoration: BoxDecoration(
              color: emphasised ? color : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: emphasised ? color : AppColors.border),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppTextSize.caption,
                fontWeight: FontWeight.w700,
                color: emphasised ? AppColors.onPrimary : AppColors.primaryText,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _pinIcon({
    required Color color,
    required IconData icon,
    required double size,
  }) {
    return Icon(
      icon,
      size: size,
      color: color,
      shadows: [
        Shadow(color: AppColors.shadow.withValues(alpha: 0.33), blurRadius: 4, offset: Offset(0, 2)),
      ],
    );
  }

  Widget _buildControls() {
    return Positioned(
      right: 12,
      bottom: 26 + widget.bottomInset,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showZoomControls) ...[
            _mapButton(
              icon: Icons.add,
              tooltip: l10n.zoomIn,
              onPressed: () => _zoomBy(1),
            ),
            const SizedBox(height: AppSpace.sm),
            _mapButton(
              icon: Icons.remove,
              tooltip: l10n.zoomOut,
              onPressed: () => _zoomBy(-1),
            ),
          ],
          if (widget.allowCurrentLocation) ...[
            const SizedBox(height: AppSpace.sm),
            _mapButton(
              icon: Icons.my_location,
              tooltip: l10n.useMyCurrentLocation,
              onPressed: _isLocating ? null : useCurrentLocation,
              busy: _isLocating,
            ),
          ],
        ],
      ),
    );
  }

  Widget _mapButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    bool busy = false,
  }) {
    return Material(
      color: AppColors.surface,
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onPressed,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 48,
            height: 48,
            child: busy
                ? Padding(
                    padding: EdgeInsets.all(AppSpace.md),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.primaryGreen,
                    ),
                  )
                : Icon(icon, size: 21, color: AppColors.primaryGreen),
          ),
        ),
      ),
    );
  }

  Widget _buildTileErrorBanner() {
    return Positioned(
      left: 12,
      right: 12,
      top: 12,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.sm, AppSpace.sm, AppSpace.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.wifi_off_rounded, size: 18, color: AppColors.secondaryText),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Text(
                l10n.theMapCouldNotLoadCompletely,
                style: TextStyle(fontSize: AppTextSize.caption, color: AppColors.secondaryText),
              ),
            ),
            TextButton(
              onPressed: _retryTiles,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                minimumSize: const Size(48, 48),
              ),
              child: Text(
                l10n.retry,
                style: TextStyle(fontSize: AppTextSize.caption, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// OpenStreetMap's tile usage policy requires visible attribution.
  Widget _buildAttribution() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: widget.bottomInset,
      child: Container(
        color: AppColors.onPrimary.withValues(alpha: 0.78),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xxs),
        child: Text(
          MapProviderConfig.attribution,
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: AppTextSize.caption, color: AppColors.secondaryText),
        ),
      ),
    );
  }
}

/// What one Google marker bitmap shows. Colours are read from the theme when
/// the spec is made, so light and dark mode get their own cached bitmaps.
class _PinSpec {
  final String label;
  final String badge;
  final Color color;
  final IconData icon;
  final bool selected;

  /// A round store badge on a pointer (the Nearby Stores map) instead of a
  /// pin glyph.
  final bool avatar;

  /// The blue "you are here" dot.
  final bool dot;

  final Color surface;
  final Color border;
  final Color text;
  final Color onAccent;
  final Color shadow;

  _PinSpec({
    required this.label,
    this.badge = '',
    required this.color,
    required this.icon,
    this.selected = false,
    this.avatar = false,
  })  : dot = false,
        surface = AppColors.surface,
        border = AppColors.border,
        text = AppColors.primaryText,
        onAccent = AppColors.onPrimary,
        shadow = AppColors.shadow;

  _PinSpec.dot()
      : label = '',
        badge = '',
        color = AppColors.brightAccent,
        icon = Icons.circle,
        selected = false,
        avatar = false,
        dot = true,
        surface = AppColors.surface,
        border = AppColors.border,
        text = AppColors.primaryText,
        onAccent = AppColors.onPrimary,
        shadow = AppColors.shadow;

  String get cacheKey => [
        label,
        badge,
        icon.codePoint,
        selected,
        avatar,
        dot,
        for (final c in [color, surface, border, text, onAccent, shadow])
          c.toARGB32(),
      ].join('|');
}

class _GooglePin {
  final gm.BitmapDescriptor icon;

  /// Where the bitmap touches the map point (0..1 of its width and height).
  final Offset anchor;

  const _GooglePin(this.icon, this.anchor);
}

/// Draws a marker like the OpenStreetMap ones — a name pill over a pin or a
/// round store badge — into a PNG for Google Maps. Store photos are not drawn
/// (they would need cross-origin image access); the badge shows the store
/// icon instead.
Future<_GooglePin> _drawGooglePin(_PinSpec s, double ratio) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(ratio);
  double width;
  double height;
  var anchor = const Offset(0.5, 1);

  if (s.dot) {
    width = 26;
    height = 26;
    const c = Offset(13, 13);
    canvas.drawCircle(c, 12, Paint()..color = s.color.withValues(alpha: 0.33));
    canvas.drawCircle(c, 9, Paint()..color = s.surface);
    canvas.drawCircle(c, 6, Paint()..color = s.color);
    anchor = const Offset(0.5, 0.5);
  } else {
    final hasLabel = s.label.isNotEmpty;
    final textColor = s.selected ? s.onAccent : s.text;
    final label = TextPainter(
      text: TextSpan(
        text: s.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
        children: [
          if (s.badge.isNotEmpty)
            TextSpan(
              text: '  ${s.badge}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: s.selected
                    ? s.onAccent.withValues(alpha: 0.85)
                    : s.color,
              ),
            ),
        ],
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 160);

    final pillWidth = hasLabel ? label.width + 16 : 0.0;
    final pillHeight = hasLabel ? label.height + 8 : 0.0;
    final gap = hasLabel ? 4.0 : 0.0;
    final head = s.avatar ? (s.selected ? 44.0 : 36.0) : (s.selected ? 44.0 : 38.0);
    const pointer = 7.0;
    width = math.max(pillWidth, head) + 4;
    final top = 1 + pillHeight + gap;
    height = top + head + (s.avatar ? pointer : 0) + 2;

    if (hasLabel) {
      final pill = RRect.fromRectAndRadius(
        Rect.fromLTWH((width - pillWidth) / 2, 1, pillWidth, pillHeight),
        Radius.circular(pillHeight / 2),
      );
      canvas.drawRRect(pill, Paint()..color = s.selected ? s.color : s.surface);
      canvas.drawRRect(
        pill,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = s.selected ? s.color : s.border,
      );
      label.paint(canvas, Offset((width - label.width) / 2, 5));
    }
    label.dispose();

    if (s.avatar) {
      final r = head / 2;
      final c = Offset(width / 2, top + r);
      final ring = s.selected ? s.color : s.surface;
      canvas.drawCircle(
        c.translate(0, 1),
        r,
        Paint()
          ..color = s.shadow.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
      canvas.drawCircle(c, r, Paint()..color = ring);
      canvas.drawCircle(c, r - 3, Paint()..color = s.color);
      _paintGlyph(canvas, Icons.storefront, r, s.onAccent, c);
      final tip = top + head + pointer;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 6, top + head - 1)
          ..lineTo(c.dx + 6, top + head - 1)
          ..lineTo(c.dx, tip)
          ..close(),
        Paint()..color = ring,
      );
      anchor = Offset(0.5, tip / height);
    } else {
      _paintGlyph(canvas, s.icon, head, s.color, Offset(width / 2, top + head / 2),
          shadow: s.shadow.withValues(alpha: 0.33));
      // Material's pin glyph ends at 22/24 of its box.
      anchor = Offset(0.5, (top + head * 22 / 24) / height);
    }
  }

  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (width * ratio).ceil(),
    (height * ratio).ceil(),
  );
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (bytes == null) throw StateError('marker image not encoded');
  return _GooglePin(
    gm.BitmapDescriptor.bytes(
      bytes.buffer.asUint8List(),
      imagePixelRatio: ratio,
    ),
    anchor,
  );
}

void _paintGlyph(
  Canvas canvas,
  IconData icon,
  double size,
  Color color,
  Offset centre, {
  Color? shadow,
}) {
  final glyph = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        inherit: false,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: size,
        height: 1,
        color: color,
        shadows: shadow == null
            ? null
            : [Shadow(color: shadow, blurRadius: 4, offset: const Offset(0, 2))],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  glyph.paint(canvas, centre - Offset(glyph.width / 2, glyph.height / 2));
  glyph.dispose();
}

/// A store on the buyers' map: a name pill above a round store photo that
/// points at the exact pinned coordinate.
class _StoreAvatarMarker extends StatelessWidget {
  final MapMarkerData data;

  const _StoreAvatarMarker({required this.data});


  @override
  Widget build(BuildContext context) {
    final selected = data.isSelected;
    // Selected store: green pill and glow. Others: white pill, white ring.
    final accent = data.color ?? AppColors.primaryGreen;
    final ring = selected ? accent : AppColors.surface;
    final avatarRadius = selected ? 22.0 : 18.0;

    // Markers are drawn in map space, so they keep a fixed size rather than
    // growing with the device font scale and colliding with each other.
    // Pins pop in when they first appear and pulse once when selected; the
    // pin's tip stays anchored on the store's location.
    return MediaQuery.withNoTextScaling(
      child: PopOnChange(
        value: selected,
        peak: 1.08,
        popIn: true,
        alignment: Alignment.bottomCenter,
        child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (data.label.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxWidth: 176),
              padding: const EdgeInsets.fromLTRB(AppSpace.sm, AppSpace.xs, AppSpace.sm, AppSpace.xs),
              decoration: BoxDecoration(
                color: selected ? accent : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: selected ? accent : AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      data.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppTextSize.caption,
                        fontWeight: FontWeight.w700,
                        color: selected ? AppColors.onPrimary : AppColors.primaryText,
                      ),
                    ),
                  ),
                  if (data.badge.isNotEmpty) ...[
                    const SizedBox(width: AppSpace.xs),
                    Text(
                      data.badge,
                      style: TextStyle(
                        fontSize: AppTextSize.caption,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.onPrimary.withValues(alpha: 0.85)
                            : accent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: AppSpace.xs),
          Container(
            padding: const EdgeInsets.all(AppSpace.xxs),
            decoration: BoxDecoration(
              color: ring,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: selected ? 0.45 : 0.25),
                  blurRadius: selected ? 12 : 6,
                  spreadRadius: selected ? 2 : 0,
                ),
              ],
            ),
            child: UserAvatar(imageUrl: data.imageUrl, radius: avatarRadius),
          ),
          CustomPaint(
            size: const Size(12, 7),
            painter: _PointerPainter(color: ring),
          ),
        ],
      ),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  final Color color;

  const _PointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PointerPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// The standard blue "you are here" dot.
class _CurrentLocationDot extends StatelessWidget {
  const _CurrentLocationDot();

  @override
  Widget build(BuildContext context) {

    return Center(
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: AppColors.brightAccent,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.surface, width: 3),
          boxShadow: [
            BoxShadow(color: AppColors.brightAccent.withValues(alpha: 0.33), blurRadius: 6, spreadRadius: 2),
          ],
        ),
      ),
    );
  }
}
