/// Carries one Invoke request envelope to a libXray runtime.
abstract interface class XrayTransport {
  /// [exclusive] marks calls that touch libXray's global lifecycle lock.
  Future<String> invoke(String requestJson, {required bool exclusive});
}
