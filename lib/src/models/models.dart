/// Result of testing one configuration with `pingBatch`.
class PingResult {
  const PingResult({required this.success, required this.delayMs, this.error});

  factory PingResult.fromJson(Map<String, dynamic> json) => PingResult(
    success: json['success'] == true,
    delayMs: (json['delay'] as num?)?.toInt() ?? errorDelay,
    error: json['error'] as String?,
  );

  /// Sentinel values libXray reports in [delayMs].
  static const int errorDelay = 10000;
  static const int timeoutDelay = 11000;

  final bool success;
  final int delayMs;
  final String? error;

  /// The measured latency, or null when the probe failed.
  Duration? get delay => success ? Duration(milliseconds: delayMs) : null;
  bool get isTimeout => !success && delayMs == timeoutDelay;
}

/// One entry of a ping request. Only the `outbounds` of [configJson] are used.
class PingTarget {
  const PingTarget(this.configJson, {this.outboundTag});

  final String configJson;

  /// Defaults to the outbound tagged `proxy`, then the first outbound.
  final String? outboundTag;

  Map<String, Object?> toJson() => {
    'xrayJson': configJson,
    'outboundTag': ?outboundTag,
  };
}

class AgeKeyPair {
  const AgeKeyPair({required this.secretKey, required this.publicKey});

  /// Never send or log this value.
  final String secretKey;
  final String publicKey;
}

enum AgeKeyType { x25519, hybrid }

enum GeoType { domain, ip }

/// Counts returned by `resetConnections`.
class ResetResult {
  const ResetResult({
    required this.closed,
    required this.kept,
    required this.canceled,
  });

  final int closed;
  final int kept;
  final int canceled;
}
