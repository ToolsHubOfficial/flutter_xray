import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/src/flutter_xray.dart';
import 'package:flutter_xray/src/flutter_xray_platform_interface.dart';

import 'mock_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ping returns latency', () async {
    FlutterXrayPlatform.instance = MockFlutterXrayPlatform();

    final result = await Xray.ping(
      datDir: 'test',
      configPath: 'test.json',
    );

    expect(result, contains('"success":true'));
    expect(result, contains('626'));
  });
}
