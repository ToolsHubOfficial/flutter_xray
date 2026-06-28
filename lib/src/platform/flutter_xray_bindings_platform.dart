import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import '../flutter_xray_bindings.dart';

abstract class FlutterXrayBindingsPlatform extends PlatformInterface {
  FlutterXrayBindingsPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterXrayBindingsPlatform _instance = FlutterXrayBindings();

  static FlutterXrayBindingsPlatform get instance => _instance;

  static set instance(FlutterXrayBindingsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  void setTunFd(int fd) {
    throw UnimplementedError('setTunFd() has not been implemented.');
  }

  String? initDns(String base64Text) {
    throw UnimplementedError('initDns() has not been implemented.');
  }

  String? resetDns() {
    throw UnimplementedError('resetDns() has not been implemented.');
  }

  String? runXrayFromJSON(String base64Text) {
    throw UnimplementedError('runXrayFromJSON() has not been implemented.');
  }

  String? getFreePorts(int count) {
    throw UnimplementedError('getFreePorts() has not been implemented.');
  }

  String? convertShareLinksToXrayJson(String base64Text) {
    throw UnimplementedError(
      'convertShareLinksToXrayJson() has not been implemented.',
    );
  }

  String? convertXrayJsonToShareLinks(String base64Text) {
    throw UnimplementedError(
      'convertXrayJsonToShareLinks() has not been implemented.',
    );
  }

  String? countGeoData(String base64Text) {
    throw UnimplementedError('countGeoData() has not been implemented.');
  }

  String? readGeoFiles(String base64Text) {
    throw UnimplementedError('readGeoFiles() has not been implemented.');
  }

  String? ping(String base64Text) {
    throw UnimplementedError('ping() has not been implemented.');
  }

  String? queryStats(String base64Text) {
    throw UnimplementedError('queryStats() has not been implemented.');
  }

  String? testXray(String base64Text) {
    throw UnimplementedError('testXray() has not been implemented.');
  }

  String? runXray(String base64Text) {
    throw UnimplementedError('runXray() has not been implemented.');
  }

  String? stopXray() {
    throw UnimplementedError('stopXray() has not been implemented.');
  }

  String? xrayVersion() {
    throw UnimplementedError('xrayVersion() has not been implemented.');
  }
}
