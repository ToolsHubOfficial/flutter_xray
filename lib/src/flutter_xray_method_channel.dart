import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';
import 'flutter_xray_platform_interface.dart';
import './gen/libxray_generated_bindings.dart';

class MethodChannelFlutterXray extends FlutterXrayPlatform {
  late final LibXrayBindings _bindings;

  MethodChannelFlutterXray() {
    final DynamicLibrary lib = _loadLibrary();
    _bindings = LibXrayBindings(lib);
  }

  DynamicLibrary _loadLibrary() {
    if (Platform.isWindows) {
      return DynamicLibrary.open('libxray.dll');
    } else if (Platform.isLinux) {
      return DynamicLibrary.open('libxray.so');
    } else if (Platform.isMacOS) {
      return DynamicLibrary.open('libxray.dylib');
    } else if (Platform.isAndroid) {
      return DynamicLibrary.open('libxray.so');
    } else if (Platform.isIOS) {
      return DynamicLibrary.process();
    }
    throw UnsupportedError(
      'Platform not supported: ${Platform.operatingSystem}',
    );
  }

  // helper: String → Pointer<Char>
  Pointer<Char> _toCharPtr(String text, Allocator allocator) =>
      text.toNativeUtf8(allocator: allocator).cast<Char>();

  // helper: Pointer<Char> → String
  String? _parseResult(Pointer<Char> ptr) {
    if (ptr == nullptr) return null;
    final raw = ptr.cast<Utf8>().toDartString();
    try {
      return utf8.decode(base64Decode(raw));
    } catch (_) {
      return raw;
    }
  }

  @override
  void setTunFd(int fd) {
    _bindings.CGoSetTunFd(fd);
  }

  @override
  String? initDns(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGoInitDns(_toCharPtr(base64Text, arena));
      return _parseResult(ptr);
    });
  }

  @override
  String? resetDns() {
    final ptr = _bindings.CGoResetDns();
    return _parseResult(ptr);
  }

  @override
  String? runXrayFromJSON(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGoRunXrayFromJSON(_toCharPtr(base64Text, arena));
      return _parseResult(ptr);
    });
  }

  @override
  String? getFreePorts(int count) {
    final ptr = _bindings.CGoGetFreePorts(count);
    return _parseResult(ptr);
  }

  @override
  String? convertShareLinksToXrayJson(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGoConvertShareLinksToXrayJson(
        _toCharPtr(base64Text, arena),
      );
      return _parseResult(ptr);
    });
  }

  @override
  String? convertXrayJsonToShareLinks(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGOConvertXrayJsonToShareLinks(
        _toCharPtr(base64Text, arena),
      );
      return _parseResult(ptr);
    });
  }

  @override
  String? countGeoData(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGoCountGeoData(_toCharPtr(base64Text, arena));
      return _parseResult(ptr);
    });
  }

  @override
  String? readGeoFiles(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGoReadGeoFiles(_toCharPtr(base64Text, arena));
      return _parseResult(ptr);
    });
  }

  @override
  String? ping(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGoPing(_toCharPtr(base64Text, arena));
      return _parseResult(ptr);
    });
  }

  @override
  String? queryStats(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGoQueryStats(_toCharPtr(base64Text, arena));
      return _parseResult(ptr);
    });
  }

  @override
  String? testXray(String base64Text) {
    return using((arena) {
      final ptr = _bindings.CGoTestXray(_toCharPtr(base64Text, arena));
      return _parseResult(ptr);
    });
  }

  @override
  String? runXray(String base64Text) {
    return using((arena) {
      return using((arena) {
        final ptr = _bindings.CGoRunXray(_toCharPtr(base64Text, arena));
        return _parseResult(ptr);
      });
    });
  }

  @override
  String? stopXray() {
    final ptr = _bindings.CGoStopXray();
    return _parseResult(ptr);
  }

  @override
  String? xrayVersion() {
    final ptr = _bindings.CGoXrayVersion();
    return _parseResult(ptr);
  }
}
