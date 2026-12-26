import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/xray.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Xray version and lifecycle', (tester) async {
    expect(await Xray.instance.init(), '26.12.22');
    const config = '{"outbounds":[{"protocol":"freedom"}]}';
    await Xray.instance.run(config);
    expect(await Xray.instance.isRunning(), isTrue);
    await Xray.instance.stop();
  });
}
