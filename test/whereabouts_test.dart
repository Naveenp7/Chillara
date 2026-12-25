import 'package:chillara/core/whereabouts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('asking for a place never brings up the Google dialog', () => expect(locationSettings.forceLocationManager, isTrue));
}
