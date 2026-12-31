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

  static XrayTransport _platformTransport() =>
      Platform.isAndroid ? const MethodChannelTransport() : FfiTransport();
}
