import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Adds the Maps JavaScript API to the page and waits until `google.maps` is
/// ready (or 15 s pass). [onAuthFailure] runs when Google later reports the
/// key as rejected through `window.gm_authFailure`.
Future<bool> loadGoogleMaps(
  String key, {
  required void Function() onAuthFailure,
}) async {
  // Google calls this global when the key is invalid, not allowed for this
  // site, or the project has no billing. Set before the script is added.
  globalContext.setProperty('gm_authFailure'.toJS, onAuthFailure.toJS);
  if (_ready()) return true;

  final done = Completer<bool>();
  globalContext.setProperty(
    '__bagsakaniMapsReady'.toJS,
    (() {
      if (!done.isCompleted) done.complete(true);
    }).toJS,
  );
  final script = web.document.createElement('script') as web.HTMLScriptElement
    ..src = 'https://maps.googleapis.com/maps/api/js'
        '?key=${Uri.encodeQueryComponent(key)}'
        '&loading=async&callback=__bagsakaniMapsReady'
    ..async = true;
  script.onerror = ((web.Event _) {
    if (!done.isCompleted) done.complete(false);
  }).toJS;
  web.document.head!.append(script);
  return done.future
      .timeout(const Duration(seconds: 15), onTimeout: () => false);
}

bool _ready() {
  final google = globalContext.getProperty<JSObject?>('google'.toJS);
  return google != null && google.has('maps');
}
