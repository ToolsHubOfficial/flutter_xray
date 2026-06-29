import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/xray.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  test('xrayVersion returns version string', () async {
    await Xray.init();
    final result = await Xray.xrayVersion();

    expect(result.success, true);
    expect(result.data, contains('26.6.27'));
  });
}
