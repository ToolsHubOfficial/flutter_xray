import 'dart:convert';
import 'dart:isolate';

import 'package:flutter_xray/src/platform/flutter_xray_method_channel_platform.dart';
import 'package:flutter_xray/src/utils/assets.dart';
import 'package:flutter_xray/src/utils/platform_utils.dart';

import 'platform/flutter_xray_bindings_platform.dart';
import 'model/xray_response.dart';

class Xray {
  static final bool _isAndroid = PlatformUtils.isAndroid;

  // helper: String → Base64
  static String _toBase64(String text) => base64Encode(utf8.encode(text));

  /// Routes a call to the Android method channel or the native bindings
  /// and returns the raw String? result.
  ///
  /// [onDesktop] is a record `(heavy, call)`:
  /// - `heavy: true`  → runs inside [Isolate.run], for CPU/IO heavy native
  ///                    calls (running/testing xray, parsing configs...).
  /// - `heavy: false` → runs directly on the current isolate wrapped in a
  ///                    [Future], for cheap/instant calls (version, stop...).
  static Future<String?> _invoke(
    Future<String?> Function(FlutterXrayMethodChannelPlatform) onAndroid,
    (bool heavy, String? Function(FlutterXrayBindingsPlatform) call) onDesktop,
  ) async {
    if (_isAndroid) {
      return onAndroid(FlutterXrayMethodChannelPlatform.instance);
    }

    final (heavy, call) = onDesktop;
    if (heavy) {
      return Isolate.run(() => call(FlutterXrayBindingsPlatform.instance));
    }
    return Future(() => call(FlutterXrayBindingsPlatform.instance));
  }

  /// Same as [_invoke] but parses the result as a [XrayResponse].
  static Future<XrayResponse<T>> _invokeResponse<T>(
    Future<String?> Function(FlutterXrayMethodChannelPlatform) onAndroid,
    (bool heavy, String? Function(FlutterXrayBindingsPlatform) call) onDesktop,
    T Function(dynamic json)? fromData,
  ) async {
    final raw = await _invoke(onAndroid, onDesktop);
    return XrayResponse.fromJson<T>(raw, fromData);
  }

  /// Same as [_invoke] but parses the result as a void [XrayResponse].
  static Future<XrayResponse<void>> _invokeVoidResponse(
    Future<String?> Function(FlutterXrayMethodChannelPlatform) onAndroid,
    (bool heavy, String? Function(FlutterXrayBindingsPlatform) call) onDesktop,
  ) async {
    final raw = await _invoke(onAndroid, onDesktop);
    return XrayResponse.fromJsonVoid(raw);
  }

  static Future<bool> init() async {
    if (PlatformUtils.isWindows || PlatformUtils.isLinux) {
      await XrayAssets.ensureExtracted();
      return true;
    }
    return false;
  }

  /// Sets the TUN file descriptor (used on Android/Linux VPN mode).
  static Future<void> setTunFd({required int fd}) async {
    if (_isAndroid) {
      return await FlutterXrayMethodChannelPlatform.instance.setTunFd(fd);
    }

    return await Future(() {
      FlutterXrayBindingsPlatform.instance.setTunFd(fd);
    });
  }

  /// Runs Xray core using JSON configuration string.
  ///
  /// [datDir] path to geoip.dat / geosite.dat directory
  /// [configJSON] raw Xray configuration JSON string
  static Future<XrayResponse<void>> runXrayFromJSON({
    required String datDir,
    required String configJSON,
  }) async {
    final request = _toBase64(
      jsonEncode({'datDir': datDir, 'configJSON': configJSON}),
    );

    return _invokeVoidResponse((p) => p.runXrayFromJSON(request), (
      true,
      (p) => p.runXrayFromJSON(request),
    ));
  }

  /// Returns free available system ports.
  ///
  /// [count] number of ports to retrieve
  static Future<XrayResponse<Map<String, dynamic>>> getFreePorts({
    required int count,
  }) async {
    return _invokeResponse((a) => a.getFreePorts(count), (
      false,
      (d) => d.getFreePorts(count),
    ), (json) => Map<String, dynamic>.from(json));
  }

  /// Converts share links (vmess/vless/trojan) into Xray JSON configuration.
  ///
  /// [shareLinks] encoded or plain share links string
  static Future<XrayResponse<Map<String, dynamic>>>
  convertShareLinksToXrayJson({required String shareLinks}) async {
    final request = _toBase64(shareLinks);

    return _invokeResponse(
      (a) => a.convertShareLinksToXrayJson(request),
      (false, (d) => d.convertShareLinksToXrayJson(request)),
      (json) => jsonDecode(json) as Map<String, dynamic>,
    );
  }

  /// Converts Xray JSON configuration into share links.
  ///
  /// [xrayJson] full Xray configuration JSON string
  static Future<XrayResponse<String>> convertXrayJsonToShareLinks({
    required String xrayJson,
  }) async {
    final request = _toBase64(xrayJson);

    return _invokeResponse((a) => a.convertXrayJsonToShareLinks(request), (
      false,
      (d) => d.convertXrayJsonToShareLinks(request),
    ), (json) => json.toString());
  }

  /// Counts entries inside a geo database file (geoip/geosite).
  ///
  /// [datDir] directory containing geo files
  /// [name] file name without path (e.g. geoip / geosite)
  /// [geoType] type of geo database (ip or domain)
  static Future<XrayResponse<void>> countGeoData({
    required String datDir,
    required String name,
    required String geoType,
  }) async {
    final request = _toBase64(
      jsonEncode({'datDir': datDir, 'name': name, 'geoType': geoType}),
    );

    return _invokeVoidResponse((a) => a.countGeoData(request), (
      true,
      (d) => d.countGeoData(request),
    ));
  }

  /// Reads Xray configuration and extracts referenced geo files.
  ///
  /// [configJSON] raw Xray configuration JSON string
  static Future<XrayResponse<Map<String, dynamic>>> readGeoFiles({
    required String configJSON,
  }) async {
    final request = _toBase64(configJSON);

    return _invokeResponse((a) => a.readGeoFiles(request), (
      true,
      (d) => d.readGeoFiles(request),
    ), (json) => Map<String, dynamic>.from(json));
  }

  /// Tests connectivity and routing using Xray configuration.
  ///
  /// [datDir] path to geo database directory
  /// [configPath] path to Xray config file
  /// [proxy] optional proxy address
  /// [timeout] request timeout in seconds
  /// [url] test URL used for connectivity check
  static Future<XrayResponse<int>> ping({
    required String datDir,
    required String configPath,
    String? proxy,
    int timeout = 10,
    String url = "http://captive.apple.com/hotspot-detect.html",
  }) async {
    final request = _toBase64(
      jsonEncode({
        'datDir': datDir,
        'configPath': configPath,
        'timeout': timeout,
        'url': url,
        'proxy': proxy,
      }),
    );

    return _invokeResponse((a) => a.ping(request), (
      true,
      (d) => d.ping(request),
    ), (json) => int.tryParse(json.toString()) ?? -1);
  }

  /// Validates Xray configuration without fully running the engine.
  ///
  /// [datDir] path to geo database directory
  /// [configPath] path to configuration file
  static Future<XrayResponse<void>> testXray({
    required String datDir,
    required String configPath,
  }) async {
    final request = _toBase64(
      jsonEncode({'datDir': datDir, 'configPath': configPath}),
    );

    return _invokeVoidResponse((p) => p.testXray(request), (
      false,
      (p) => p.testXray(request),
    ));
  }

  /// Starts Xray core using configuration file.
  ///
  /// [datDir] path to geo database directory
  /// [configPath] path to Xray configuration file
  static Future<XrayResponse<void>> runXray({
    required String datDir,
    required String configPath,
  }) async {
    final request = _toBase64(
      jsonEncode({'datDir': datDir, 'configPath': configPath}),
    );

    return _invokeVoidResponse((a) => a.runXray(request), (
      true,
      (d) => d.runXray(request),
    ));
  }

  /// Stops running Xray core instance.
  static Future<XrayResponse<void>> stopXray() async {
    return _invokeVoidResponse((a) => a.stopXray(), (
      false,
      (d) => d.stopXray(),
    ));
  }

  /// Returns current libXray core version.
  static Future<XrayResponse<String>> xrayVersion() async {
    return _invokeResponse((a) => a.xrayVersion(), (
      false,
      (d) => d.xrayVersion(),
    ), (json) => json.toString());
  }
}
