import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/xray.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Xray Version', (tester) async {
    await Xray.init();
    final result = await Xray.xrayVersion();
    expect(result.success, true);
    expect(result.data, contains('26.6.27'));
  });
}
