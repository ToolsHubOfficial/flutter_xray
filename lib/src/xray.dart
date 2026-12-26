import 'dart:io';

import 'client/xray_client.dart';
import 'transport/ffi_transport.dart';
import 'transport/method_channel_transport.dart';
import 'transport/xray_transport.dart';

/// The libXray runtime of the current app process.
///
/// ```dart
/// final version = await Xray.instance.version();
/// ```
class Xray extends XrayClient {
  Xray._(super.transport);

  static final Xray instance = Xray._(_platformTransport());

  /// Loads and checks the native library; calling it is optional.
  /// [libraryPath] replaces the bundled desktop library.
  Future<String> init({String? libraryPath}) {
    final current = transport;
    if (current is FfiTransport && libraryPath != null) {
      current.libraryPath = libraryPath;
    }
    return version();
  }

  static XrayTransport _platformTransport() =>
      Platform.isAndroid ? const MethodChannelTransport() : FfiTransport();
}
