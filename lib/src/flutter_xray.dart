import 'dart:convert';
import 'dart:isolate';

import 'flutter_xray_platform_interface.dart';
import 'model/xray_response.dart';

class Xray {
  // helper: String → Base64
  static String _toBase64(String text) => base64Encode(utf8.encode(text));

  /// Sets the TUN file descriptor (used on Android/Linux VPN mode).
  static Future<void> setTunFd({required int fd}) async {
    return await Isolate.run(() {
      FlutterXrayPlatform.instance.setTunFd(fd);
    });
  }

  /// Initializes the internal DNS resolver of libXray.
  ///
  /// [dns] DNS server address (e.g. 8.8.8.8)
  /// [deviceName] logical device name used by Xray core
  static Future<XrayResponse<void>> initDns({
    required String dns,
    required String deviceName,
  }) async {
    return await Isolate.run(() {
      final request = jsonEncode({"dns": dns, "deviceName": deviceName});
      return XrayResponse.fromJsonVoid(
        FlutterXrayPlatform.instance.initDns(_toBase64(request)),
      );
    });
  }

  /// Resets all previously initialized DNS configurations.
  static Future<XrayResponse<void>> resetDns() async {
    return await Isolate.run(() {
      return XrayResponse.fromJsonVoid(FlutterXrayPlatform.instance.resetDns());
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
    return await Isolate.run(() {
      final request = jsonEncode({'datDir': datDir, 'configJSON': configJSON});
      return XrayResponse.fromJsonVoid(
        FlutterXrayPlatform.instance.runXrayFromJSON(_toBase64(request)),
      );
    });
  }

  /// Returns free available system ports.
  ///
  /// [count] number of ports to retrieve
  static Future<XrayResponse<Map<String, dynamic>>> getFreePorts({
    required int count,
  }) async {
    return await Isolate.run(() {
      return XrayResponse.fromJson(
        FlutterXrayPlatform.instance.getFreePorts(count),
        (json) => Map<String, dynamic>.from(json),
      );
    });
  }

  /// Converts share links (vmess/vless/trojan) into Xray JSON configuration.
  ///
  /// [shareLinks] encoded or plain share links string
  static Future<XrayResponse<Map<String, dynamic>>>
  convertShareLinksToXrayJson({required String shareLinks}) async {
    return await Isolate.run(() {
      return XrayResponse.fromJson(
        FlutterXrayPlatform.instance.convertShareLinksToXrayJson(
          _toBase64(shareLinks),
        ),
        (json) => jsonDecode(json) as Map<String, dynamic>,
      );
    });
  }

  /// Converts Xray JSON configuration into share links.
  ///
  /// [xrayJson] full Xray configuration JSON string
  static Future<XrayResponse<String>> convertXrayJsonToShareLinks({
    required String xrayJson,
  }) async {
    return await Isolate.run(() {
      return XrayResponse.fromJson(
        FlutterXrayPlatform.instance.convertXrayJsonToShareLinks(
          _toBase64(xrayJson),
        ),
        (json) => json.toString(),
      );
    });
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
    return await Isolate.run(() {
      final request = jsonEncode({
        'datDir': datDir,
        'name': name,
        'geoType': geoType,
      });

      return XrayResponse.fromJsonVoid(
        FlutterXrayPlatform.instance.countGeoData(_toBase64(request)),
      );
    });
  }

  /// Reads Xray configuration and extracts referenced geo files.
  ///
  /// [configJSON] raw Xray configuration JSON string
  static Future<XrayResponse<Map<String, dynamic>>> readGeoFiles({
    required String configJSON,
  }) async {
    return await Isolate.run(() {
      return XrayResponse.fromJson(
        FlutterXrayPlatform.instance.readGeoFiles(_toBase64(configJSON)),
        (json) => Map<String, dynamic>.from(json),
      );
    });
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
    return await Isolate.run(() {
      final Map<String, dynamic> model = {
        'datDir': datDir,
        'configPath': configPath,
        'timeout': timeout,
        'url': url,
        'proxy': proxy,
      };

      final request = jsonEncode(model);
      return XrayResponse.fromJson<int>(
        FlutterXrayPlatform.instance.ping(_toBase64(request)),
        (json) => int.tryParse(json.toString()) ?? -1,
      );
    });
  }

  /// Queries inbound and outbound traffic statistics.
  ///
  /// [server] is the metrics server URL, for example:
  /// `http://127.0.0.1:49227/debug/vars`.
  static Future<XrayResponse<Map<String, dynamic>>> queryStats({
    required String server,
  }) async {
    return await Isolate.run(() {
      return XrayResponse.fromJson(
        FlutterXrayPlatform.instance.queryStats(_toBase64(server)),
        (json) => Map<String, dynamic>.from(json),
      );
    });
  }

  /// Validates Xray configuration without fully running the engine.
  ///
  /// [datDir] path to geo database directory
  /// [configPath] path to configuration file
  static Future<XrayResponse<void>> testXray({
    required String datDir,
    required String configPath,
  }) async {
    return await Isolate.run(() {
      final request = jsonEncode({'datDir': datDir, 'configPath': configPath});
      return XrayResponse.fromJsonVoid(
        FlutterXrayPlatform.instance.testXray(_toBase64(request)),
      );
    });
  }

  /// Starts Xray core using configuration file.
  ///
  /// [datDir] path to geo database directory
  /// [configPath] path to Xray configuration file
  static Future<XrayResponse<void>> runXray({
    required String datDir,
    required String configPath,
  }) async {
    return await Isolate.run(() {
      final request = jsonEncode({'datDir': datDir, 'configPath': configPath});
      return XrayResponse.fromJsonVoid(
        FlutterXrayPlatform.instance.runXray(_toBase64(request)),
      );
    });
  }

  /// Stops running Xray core instance.
  static Future<XrayResponse<void>> stopXray() async {
    return await Isolate.run(() {
      return XrayResponse.fromJsonVoid(FlutterXrayPlatform.instance.stopXray());
    });
  }

  /// Returns current libXray core version.
  static Future<XrayResponse<String>> xrayVersion() async {
    return await Isolate.run(() {
      return XrayResponse.fromJson<String>(
        FlutterXrayPlatform.instance.xrayVersion(),
        (json) => json.toString(),
      );
    });
  }
}
