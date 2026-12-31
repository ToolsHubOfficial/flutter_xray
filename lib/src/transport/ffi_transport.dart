import 'dart:ffi';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

import '../errors.dart';
import '../gen/libxray_generated_bindings.dart';
import 'xray_transport.dart';

/// Desktop transport: every call runs on a short-lived background isolate.
///
/// All isolates share the same loaded library, and therefore one Go runtime.
class FfiTransport implements XrayTransport {
  const FfiTransport();

  @override
  Future<String> invoke(String requestJson, {required bool exclusive}) =>
      _invokeInBackground(requestJson);
}

Future<String> _invokeInBackground(String request) =>
    Isolate.run(() => _invokeNative(request));

String _invokeNative(String request) {
  final input = request.toNativeUtf8();

  try {
    final output = CGoInvoke(input.cast<Char>());

    if (output == nullptr) {
      throw const XrayException('invoke', 'libXray returned no response');
    }

    try {
      return output.cast<Utf8>().toDartString();
    } finally {
      CGoFree(output);
    }
  } finally {
    malloc.free(input);
  }
}
