import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:flutter_xray/src/flutter_xray_platform_interface.dart';

class MockFlutterXrayPlatform
    with MockPlatformInterfaceMixin
    implements FlutterXrayPlatform {
  @override
  void setTunFd(int fd) {}

  @override
  String? initDns(String base64) => '{"success":true}';

  @override
  String? resetDns() => '{"success":true}';

  @override
  String? runXrayFromJSON(String base64) => '{"success":true}';

  @override
  String? getFreePorts(int count) => '{"success":true,"data":[1080,1081]}';

  @override
  String? convertShareLinksToXrayJson(String base64) =>
      '{"success":true,"data":"{}"}';

  @override
  String? convertXrayJsonToShareLinks(String base64) =>
      '{"success":true,"data":"vmess://..."}';

  @override
  String? countGeoData(String base64) => '{"success":true}';

  @override
  String? readGeoFiles(String base64) => '{"success":true,"data":{}}';

  @override
  String? ping(String base64) => '{"success":true,"data":626}';

  @override
  String? queryStats(String base64Text) {
    throw UnimplementedError();
  }

  @override
  String? testXray(String base64) => '{"success":true}';

  @override
  String? runXray(String base64) => '{"success":true}';

  @override
  String? stopXray() => '{"success":true}';

  @override
  String? xrayVersion() => '{"success":true,"data":"26.6.1"}';
}
