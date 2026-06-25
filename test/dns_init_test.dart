import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/src/flutter_xray.dart';
import 'package:flutter_xray/src/flutter_xray_platform_interface.dart';

import 'mock_platform.dart';

void main() {
  test('initDns works correctly', () async {
    FlutterXrayPlatform.instance = MockFlutterXrayPlatform();

    final result = await Xray.initDns(
      dns: '8.8.8.8:53',
      deviceName: 'test-device',
    );

    expect(result, contains('"success":true'));
  });
}
