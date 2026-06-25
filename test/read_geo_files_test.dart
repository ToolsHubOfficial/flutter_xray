import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/src/flutter_xray.dart';
import 'package:flutter_xray/src/flutter_xray_platform_interface.dart';

import 'mock_platform.dart';

void main() {
  test('readGeoFiles returns empty map', () async {
    FlutterXrayPlatform.instance = MockFlutterXrayPlatform();

    final result = await Xray.readGeoFiles(configJSON: '{"routing":{}}');

    expect(result, contains('"success":true'));
    expect(result, contains('{}'));
  });
}
