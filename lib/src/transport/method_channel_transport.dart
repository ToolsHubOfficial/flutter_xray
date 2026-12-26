import 'package:flutter/services.dart';

import '../errors.dart';
import 'xray_transport.dart';

/// Android transport over the plugin's method channel.
class MethodChannelTransport implements XrayTransport {
  const MethodChannelTransport();

  static const MethodChannel _channel = MethodChannel('flutter_xray');

  @override
  Future<String> invoke(String requestJson, {required bool exclusive}) async {
    try {
      final response = await _channel.invokeMethod<String>('invoke', {
        'requestJson': requestJson,
        'exclusive': exclusive,
      });
      if (response == null) {
        throw XrayException('invoke', 'empty platform response');
      }
      return response;
    } on PlatformException catch (e) {
      throw XrayException('invoke', e.message ?? e.code);
    }
  }
}
