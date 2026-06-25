import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/src/flutter_xray.dart';
import 'package:flutter_xray/src/flutter_xray_platform_interface.dart';

import 'mock_platform.dart';

void main() {
  test('countGeoData returns success', () async {
    FlutterXrayPlatform.instance = MockFlutterXrayPlatform();

    final result = await Xray.countGeoData(
      datDir: 'test',
      name: 'geosite',
      geoType: 'domain',
    );

    expect(result, contains('"success":true'));
  });
}
