import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/src/flutter_xray.dart';
import 'package:flutter_xray/src/flutter_xray_platform_interface.dart';

import 'mock_platform.dart';

void main() {
  test('testXray validates config', () async {
    FlutterXrayPlatform.instance = MockFlutterXrayPlatform();

    final result = await Xray.testXray(
      datDir: 'test',
      configPath: 'test.json',
    );

    expect(result, contains('"success":true'));
  });
}
