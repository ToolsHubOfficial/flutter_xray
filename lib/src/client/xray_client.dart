import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import '../concurrency/async_semaphore.dart';
import '../errors.dart';
import '../models/models.dart';
import '../transport/xray_transport.dart';

/// Typed, concurrency-safe access to one libXray runtime.
///
/// * Lifecycle calls ([run], [stop], [test], [pingBatch], [isRunning],
///   [resetConnections]) run one at a time, in the order they were made. This
///   mirrors libXray's global lock without parking threads on it.
/// * All other calls run in parallel, at most [maxConcurrency] at once.
///
/// Every method throws [XrayException] on failure.
class XrayClient {
  XrayClient(this.transport, {int maxConcurrency = 4})
    : _parallel = AsyncSemaphore(maxConcurrency);

  static const int apiVersion = 3;
  static const int maxPingBatchSize = 5;
  static const int _decodeOffThreadLength = 256 * 1024;

  final XrayTransport transport;
  final AsyncSemaphore _lifecycle = AsyncSemaphore(1);
  final AsyncSemaphore _parallel;

  // ── Lifecycle ────────────────────────────────────────────────────────────

  /// Starts Xray with [configJson], passed to libXray unchanged. Geo asset
  /// location and other settings belong in the configuration's `env` object.
  Future<void> run(String configJson) async =>
      _exclusive('runXray', {'xrayJson': configJson});

  /// Stops the running instance. Does nothing when none is running.
  Future<void> stop() async => _exclusive('stopXray');

  Future<bool> isRunning() async =>
      (await _exclusive('getXrayState'))['running'] == true;

  /// Builds a temporary instance from [configJson] without starting it.
  /// libXray rejects this while an instance is running in the same process.
  Future<void> test(String configJson) async =>
      _exclusive('testXray', {'xrayJson': configJson});

  /// Closes outbound TCP connections so that they are dialed again.
  Future<ResetResult> resetConnections({
    List<String> keepLocalAddresses = const [],
  }) async {
    final data = await _exclusive('resetConnections', {
      'keepLocalAddrs': keepLocalAddresses,
    });
    return ResetResult(
      closed: data['closed'] as int? ?? 0,
      kept: data['kept'] as int? ?? 0,
      canceled: data['canceled'] as int? ?? 0,
    );
  }

  // ── Latency ──────────────────────────────────────────────────────────────

  /// Probes up to [maxPingBatchSize] targets concurrently inside libXray.
  /// Results keep the order of [targets].
  Future<List<PingResult>> pingBatch(
    List<PingTarget> targets, {
    Duration timeout = const Duration(seconds: 5),
    String url = 'https://cp.cloudflare.com/',
    bool warm = false,
  }) async {
    if (targets.isEmpty || targets.length > maxPingBatchSize) {
      throw ArgumentError.value(
        targets.length,
        'targets',
        'must contain 1 to $maxPingBatchSize entries',
      );
    }
    final data = await _exclusive('pingBatch', {
      'configs': [for (final target in targets) target.toJson()],
      'timeout': max(1, (timeout.inMilliseconds / 1000).ceil()),
      'url': url,
      'warm': warm,
    });
    return [
      for (final item in data['results'] as List)
        PingResult.fromJson(item as Map<String, dynamic>),
    ];
  }

  // ── Stateless helpers ────────────────────────────────────────────────────

  Future<String> version() async =>
      (await _shared('xrayVersion'))['version'] as String;

  Future<List<int>> getFreePorts(
    int count, {
    List<int> excludePorts = const [],
  }) async {
    final data = await _shared('getFreePorts', {
      'count': count,
      'excludePorts': excludePorts,
    });
    return List<int>.from((data['ports'] as List?) ?? const []);
  }

  /// Parses share links, a subscription or Xray JSON into
  /// `{"outbounds": [...]}`.
  Future<Map<String, dynamic>> convertShareLinksToXrayJson(
    String text, {
    String? ageSecretKey,
  }) => _shared('convertShareLinksToXrayJson', {
    'text': text,
    if (ageSecretKey != null) 'age': {'secretKey': ageSecretKey},
  });

  Future<String> convertXrayJsonToShareLinks(String configJson) async {
    final data = await _shared('convertXrayJsonToShareLinks', {
      'xrayJson': configJson,
    });
    return data['links'] as String? ?? '';
  }

  /// Removes age encryption only; the text is otherwise returned unchanged.
  Future<String> decodeSubscriptionText(
    String text, {
    String? ageSecretKey,
  }) async {
    final data = await _shared('decodeSubscriptionText', {
      'text': text,
      if (ageSecretKey != null) 'age': {'secretKey': ageSecretKey},
    });
    return data['text'] as String;
  }

  Future<AgeKeyPair> generateAgeKeyPair({
    AgeKeyType type = AgeKeyType.x25519,
  }) async {
    final data = await _shared('generateAgeKeyPair', {'keyType': type.name});
    return AgeKeyPair(
      secretKey: data['secretKey'] as String,
      publicKey: data['publicKey'] as String,
    );
  }

  /// Makes libXray write a summary of `<datDir>/<name>.dat` to
  /// `<datDir>/<name>.json`.
  Future<void> countGeoData({
    required String datDir,
    required String name,
    required GeoType type,
  }) async => _shared('countGeoData', {
    'datDir': datDir,
    'name': name,
    'geoType': type.name,
  });

  /// Windows only: an opaque value that changes when the VPN uplink changes.
  Future<String> getWindowsVpnUplink() async =>
      (await _shared('getWindowsVpnUplink'))['fingerprint'] as String? ?? '';

  // ── Envelope ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _exclusive(
    String method, [
    Map<String, Object?> payload = const {},
  ]) => _lifecycle.run(() => _send(method, payload, exclusive: true));

  Future<Map<String, dynamic>> _shared(
    String method, [
    Map<String, Object?> payload = const {},
  ]) => _parallel.run(() => _send(method, payload, exclusive: false));

  Future<Map<String, dynamic>> _send(
    String method,
    Map<String, Object?> payload, {
    required bool exclusive,
  }) async {
    final response = await transport.invoke(
      jsonEncode({
        'apiVersion': apiVersion,
        'method': method,
        'payload': payload,
      }),
      exclusive: exclusive,
    );
    final Object? decoded;
    try {
      decoded = response.length > _decodeOffThreadLength
          ? await _decodeInBackground(response)
          : jsonDecode(response);
    } on FormatException catch (e) {
      throw XrayException(method, 'invalid response: ${e.message}');
    }
    if (decoded is! Map<String, dynamic>) {
      throw XrayException(method, 'invalid response');
    }
    if (decoded['success'] != true) {
      throw XrayException(method, decoded['error'] as String? ?? 'failed');
    }
    return decoded['data'] as Map<String, dynamic>? ?? const {};
  }
}

Future<Object?> _decodeInBackground(String text) =>
    Isolate.run(() => jsonDecode(text));
