/// Non-web builds never load the Maps JavaScript API.
Future<bool> loadGoogleMaps(
  String key, {
  required void Function() onAuthFailure,
}) async =>
    false;
