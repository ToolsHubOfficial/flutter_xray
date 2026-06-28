import 'package:flutter_xray/src/flutter_xray_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

abstract class FlutterXrayMethodChannelPlatform extends PlatformInterface {
  FlutterXrayMethodChannelPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterXrayMethodChannelPlatform _instance =
      FlutterXrayMethodChannel();

  static FlutterXrayMethodChannelPlatform get instance => _instance;

  static set instance(FlutterXrayMethodChannelPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<void> setTunFd(int fd) {
    throw UnimplementedError('setTunFd() has not been implemented.');
  }

  Future<String?> initDns(String base64Text) {
    throw UnimplementedError('initDns() has not been implemented.');
  }

  Future<String?> resetDns() {
    throw UnimplementedError('resetDns() has not been implemented.');
  }

  Future<String?> runXrayFromJSON(String base64Text) {
    throw UnimplementedError('runXrayFromJSON() has not been implemented.');
  }

  Future<String?> getFreePorts(int count) {
    throw UnimplementedError('getFreePorts() has not been implemented.');
  }

  Future<String?> convertShareLinksToXrayJson(String base64Text) {
    throw UnimplementedError(
      'convertShareLinksToXrayJson() has not been implemented.',
    );
  }

  Future<String?> convertXrayJsonToShareLinks(String base64Text) {
    throw UnimplementedError(
      'convertXrayJsonToShareLinks() has not been implemented.',
    );
  }

  Future<String?> countGeoData(String base64Text) {
    throw UnimplementedError('countGeoData() has not been implemented.');
  }

  Future<String?> readGeoFiles(String base64Text) {
    throw UnimplementedError('readGeoFiles() has not been implemented.');
  }

  Future<String?> ping(String base64Text) {
    throw UnimplementedError('ping() has not been implemented.');
  }

  Future<String?> queryStats(String base64Text) {
    throw UnimplementedError('queryStats() has not been implemented.');
  }

  Future<String?> testXray(String base64Text) {
    throw UnimplementedError('testXray() has not been implemented.');
  }

  Future<String?> runXray(String base64Text) {
    throw UnimplementedError('runXray() has not been implemented.');
  }

  Future<String?> stopXray() {
    throw UnimplementedError('stopXray() has not been implemented.');
  }

  Future<String?> xrayVersion() {
    throw UnimplementedError('xrayVersion() has not been implemented.');
  }
}
