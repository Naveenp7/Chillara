import 'package:geolocator/geolocator.dart';

/// One fix, only when allowed. Null when it cannot be had quickly.
Future<({double lat, double lng, double accuracy})?> whereNow({bool ask = false}) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied && ask) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever || p == LocationPermission.unableToDetermine) return null;
    final f = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(timeLimit: Duration(seconds: 12)));
    return (lat: f.latitude, lng: f.longitude, accuracy: f.accuracy);
  } catch (_) {
    return null;
  }
}
