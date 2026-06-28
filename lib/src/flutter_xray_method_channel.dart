import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_xray/src/platform/flutter_xray_method_channel_platform.dart';

class FlutterXrayMethodChannel extends FlutterXrayMethodChannelPlatform {
  static const MethodChannel _channel = MethodChannel('flutter_xray');

  String? _parseResult(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return utf8.decode(base64Decode(raw));
    } catch (_) {
      return raw;
    }
  }

  Future<String?> _invokeMethod(
    String method, [
    Map<String, dynamic>? args,
  ]) async {
    final raw = await _channel.invokeMethod<String>(method, args);
    return _parseResult(raw);
  }

  Future<String?> _call(String method, Map<String, dynamic>? args) {
    return _invokeMethod(method, args);
  }

  Future<String?> _callNoArgs(String method) {
    return _invokeMethod(method);
  }

  Future<void> _callVoid(String method, Map<String, dynamic>? args) {
    return _invokeMethod(method, args);
  }

  @override
  Future<void> setTunFd(int fd) {
    return _callVoid('setTunFd', {'fd': fd});
  }

  @override
  Future<String?> initDns(String base64Text) {
    return _call('initDns', {'base64Text': base64Text});
  }

  @override
  Future<String?> resetDns() async {
    return _callNoArgs("resetDns");
  }

  @override
  Future<String?> runXrayFromJSON(String base64Text) {
    return _call("runXrayFromJSON", {'base64Text': base64Text});
  }

  @override
  Future<String?> getFreePorts(int count) {
    return _call("getFreePorts", {'count': count});
  }

  @override
  Future<String?> convertShareLinksToXrayJson(String base64Text) {
    return _call("convertShareLinksToXrayJson", {'base64Text': base64Text});
  }

  @override
  Future<String?> convertXrayJsonToShareLinks(String base64Text) {
    return _call("convertXrayJsonToShareLinks", {'base64Text': base64Text});
  }

  @override
  Future<String?> countGeoData(String base64Text) {
    return _call("countGeoData", {'base64Text': base64Text});
  }

  @override
  Future<String?> readGeoFiles(String base64Text) {
    return _call('readGeoFiles', {'base64Text': base64Text});
  }

  @override
  Future<String?> ping(String base64Text) {
    return _call('ping', {'base64Text': base64Text});
  }

  @override
  Future<String?> queryStats(String base64Text) {
    return _call('queryStats', {'base64Text': base64Text});
  }

  @override
  Future<String?> testXray(String base64Text) {
    return _call('testXray', {'base64Text': base64Text});
  }

  @override
  Future<String?> runXray(String base64Text) {
    return _call('runXray', {'base64Text': base64Text});
  }

  @override
  Future<String?> stopXray() {
    return _callNoArgs('stopXray');
  }

  @override
  Future<String?> xrayVersion() {
    return _callNoArgs('xrayVersion');
  }
}
