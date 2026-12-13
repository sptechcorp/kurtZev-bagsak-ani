import 'package:flutter/foundation.dart';

import 'maps_loader_stub.dart'
    if (dart.library.js_interop) 'maps_loader_web.dart' as loader;

/// Google Maps JavaScript API key for the web app, passed at build time with
/// `--dart-define=GOOGLE_MAPS_KEY=...`. A browser key is public by design (it
/// ends up in the page), so it must be restricted by HTTP referrer to the
/// BagsakAni sites in Google Cloud. Empty = the OpenStreetMap map is used.
const String googleMapsKey = String.fromEnvironment('GOOGLE_MAPS_KEY');

/// Opt-in for Google Maps on Android / iOS, once a native key has been added
/// to the Android manifest and the iOS AppDelegate. Without it phones keep
/// the OpenStreetMap view (a Google map with no native key would not draw).
const bool googleMapsNative = bool.fromEnvironment('GOOGLE_MAPS_NATIVE');

/// Whether this build should try Google Maps at all. Widget tests always use
/// the OpenStreetMap fallback so they never touch the network.
bool get googleMapsAvailable {
  if (const bool.fromEnvironment('FLUTTER_TEST')) return false;
  if (kIsWeb) return googleMapsKey.isNotEmpty;
  return googleMapsNative &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
}

/// Flips to true when Google rejects the key after the script loaded
/// (`window.gm_authFailure`: invalid key, referrer not allowed, billing off).
/// Maps listen to it and switch to OpenStreetMap.
final ValueNotifier<bool> googleMapsFailed = ValueNotifier<bool>(false);

Future<bool>? _loading;
bool _loaded = false;

/// True once the script has loaded and Google has not rejected the key, so a
/// map opened later can start on Google Maps without a first OpenStreetMap
/// frame.
bool get googleMapsReady => _loaded && !googleMapsFailed.value;

/// Loads the Maps JavaScript API once (web) and answers whether the Google
/// map can be shown. False when it could not load (offline, blocked key, no
/// key): the caller keeps the OpenStreetMap fallback.
Future<bool> ensureGoogleMapsLoaded() => _loading ??= _load();

Future<bool> _load() async {
  if (!googleMapsAvailable) return false;
  if (!kIsWeb) return _loaded = true;
  final ok = await loader.loadGoogleMaps(
    googleMapsKey,
    onAuthFailure: () => googleMapsFailed.value = true,
  );
  _loaded = ok;
  return ok && !googleMapsFailed.value;
}
