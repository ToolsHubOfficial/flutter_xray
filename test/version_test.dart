import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/src/flutter_xray.dart';
import 'package:flutter_xray/src/flutter_xray_platform_interface.dart';

import 'mock_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('xrayVersion returns version string', () async {
    FlutterXrayPlatform.instance = MockFlutterXrayPlatform();

    final result = await Xray.xrayVersion();

    expect(result, isNotNull);
    expect(result, contains('26.6.1'));
  });
}
