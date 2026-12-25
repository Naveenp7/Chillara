import 'package:geolocator/geolocator.dart';

/// Android's own service. Google's would put a dialog over the app whenever
/// its "Location Accuracy" is off, in the middle of logging an expense.
final locationSettings = AndroidSettings(forceLocationManager: true, timeLimit: const Duration(seconds: 12));

/// One fix, only when allowed. Null when it cannot be had quickly.
Future<({double lat, double lng, double accuracy})?> whereNow({bool ask = false}) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied && ask) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever || p == LocationPermission.unableToDetermine) return null;
    final f = await Geolocator.getCurrentPosition(locationSettings: locationSettings);
    return (lat: f.latitude, lng: f.longitude, accuracy: f.accuracy);
  } catch (_) {
    return null;
  }
}
