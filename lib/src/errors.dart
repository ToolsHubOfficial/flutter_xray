/// A libXray (or platform bridge) call failed.
class XrayException implements Exception {
  const XrayException(this.method, this.message);

  /// The libXray method or bridge operation that failed.
  final String method;
  final String message;

  bool get isAlreadyRunning => message.contains('already running');

  @override
  String toString() => 'XrayException($method): $message';
}
