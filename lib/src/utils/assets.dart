import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_xray/src/utils/platform_utils.dart';
import 'package:path/path.dart' as p;

class XrayAssets {
  static final _asset = 'packages/flutter_xray/assets/${_getZipPath()}';

  static Future<bool> ensureExtracted() async {
    final dir = _baseDirectory;
    final dll = _dllFile(dir);

    if (await dll.exists()) {
      return false;
    }

    await _extractArchive();
    return true;
  }

  static String getFullName() {
    final dir = _baseDirectory;
    final dll = _dllFile(dir);
    return dll.path;
  }

  static String getFileName() {
    if (PlatformUtils.isWindows) {
      return 'libXray.dll';
    } else if (PlatformUtils.isLinux) {
      return 'libxray.so';
    } else {
      throw UnsupportedError('Unsupported: ${Platform.operatingSystem}');
    }
  }

  // ─────────────────────────────────────────────
  // Helpers (clean separation)
  // ─────────────────────────────────────────────

  static String _getZipPath() {
    if (PlatformUtils.isWindows) {
      return 'windows/libXray.zip';
    } else if (PlatformUtils.isLinux) {
      return 'linux/libXray.zip';
    } else {
      throw UnsupportedError('Unsupported: ${Platform.operatingSystem}');
    }
  }

  static Directory get _baseDirectory {
    return File(Platform.resolvedExecutable).parent;
  }

  static File _dllFile(Directory dir) {
    return File(p.join(dir.path, getFileName()));
  }

  static Archive _decodeArchive(ByteData data) {
    return ZipDecoder().decodeBytes(data.buffer.asUint8List());
  }

  static Future<void> _extractArchive() async {
    await _baseDirectory.create(recursive: true);
    final data = await rootBundle.load(_asset);
    final archive = _decodeArchive(data);
    for (final file in archive) {
      final filePath = p.join(_baseDirectory.path, file.name);
      if (file.isFile) {
        final out = File(filePath);
        await out.create(recursive: true);
        await out.writeAsBytes(file.content as List<int>);
      } else {
        await Directory(filePath).create(recursive: true);
      }
    }
  }
}
