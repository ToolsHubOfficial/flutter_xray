import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

import '../errors.dart';
import '../gen/libxray_generated_bindings.dart';
import 'xray_transport.dart';

/// Desktop transport: every call runs on a short-lived background isolate.
///
/// All isolates share the same loaded library, and therefore one Go runtime.
class FfiTransport implements XrayTransport {
  FfiTransport({this.libraryPath});

  /// Overrides the bundled library, e.g. for `flutter test` on the host.
  String? libraryPath;

  static String get defaultLibraryName {
    if (Platform.isWindows) return 'libXray.dll';
    if (Platform.isLinux) return 'libXray.so';
    throw UnsupportedError(
      'libXray is not bundled for ${Platform.operatingSystem}',
    );
  }

  @override
  Future<String> invoke(String requestJson, {required bool exclusive}) =>
      _invokeInBackground(libraryPath ?? defaultLibraryName, requestJson);
}

// Top-level on purpose: the isolate closure must capture only these strings.
Future<String> _invokeInBackground(String library, String request) =>
    Isolate.run(() => _invokeNative(library, request));

String _invokeNative(String library, String request) {
  final bindings = LibXrayBindings(DynamicLibrary.open(library));
  final input = request.toNativeUtf8();
  try {
    final output = bindings.CGoInvoke(input.cast<Char>());
    if (output == nullptr) {
      throw const XrayException('invoke', 'libXray returned no response');
    }
    try {
      return output.cast<Utf8>().toDartString();
    } finally {
      bindings.CGoFree(output);
    }
  } finally {
    malloc.free(input);
  }
}
