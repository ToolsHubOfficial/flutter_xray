import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_xray/src/utils/platform_utils.dart';
import 'package:path/path.dart' as p;

class XrayAssets {
  static final _asset = 'packages/flutter_xray/assets/${_getZipPath()}';

  static Future<Directory> ensureExtracted() async {
    final dir = _baseDirectory;

    final dll = _dllFile(dir);

    if (await dll.exists()) {
      return dir;
    }

    await dir.create(recursive: true);

    final data = await rootBundle.load(_asset);

    final archive = _decodeArchive(data);

    await _extractArchive(archive, dir);

    return dir;
  }

  // ─────────────────────────────────────────────
  // Helpers (clean separation)
  // ─────────────────────────────────────────────

  static Directory get _baseDirectory {
    return Directory(Directory.current.path);
  }

  static File _dllFile(Directory dir) {
    return File(p.join(dir.path, getFileName()));
  }

  static Archive _decodeArchive(ByteData data) {
    return ZipDecoder().decodeBytes(data.buffer.asUint8List());
  }

  static Future<void> _extractArchive(Archive archive, Directory dir) async {
    for (final file in archive) {
      final filePath = p.join(dir.path, file.name);

      if (file.isFile) {
        final out = File(filePath);

        await out.create(recursive: true);

        await out.writeAsBytes(file.content as List<int>);
      } else {
        await Directory(filePath).create(recursive: true);
      }
    }
  }

  // ─────────────────────────────────────────────
  // Platform-specific
  // ─────────────────────────────────────────────

  static String getFileName() {
    if (PlatformUtils.isWindows) {
      return 'libXray.dll';
    } else if (PlatformUtils.isLinux) {
      return 'libxray.so';
    } else {
      throw UnsupportedError('Unsupported: ${Platform.operatingSystem}');
    }
  }

  static String _getZipPath() {
    if (PlatformUtils.isWindows) {
      return 'windows/libXray.zip';
    } else if (PlatformUtils.isLinux) {
      return 'linux/libXray.zip';
    } else {
      throw UnsupportedError('Unsupported: ${Platform.operatingSystem}');
    }
  }
}
