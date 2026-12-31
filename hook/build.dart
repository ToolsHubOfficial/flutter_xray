import 'dart:io';

import 'package:archive/archive.dart';
import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

const String libXrayVersion = 'v26.12.22';

const String repository = 'XTLS/libXray';

const String baseUrl =
    'https://github.com/$repository/releases/download/$libXrayVersion';

void log(String message, {String level = 'INFO'}) {
  final timestamp = DateTime.now().toIso8601String();

  stderr.writeln('[$timestamp] [libXray] [$level] $message');
}

Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    log('========== BUILD HOOK START ==========');

    try {
      log('Package: ${input.packageName}');
      log('Version: $libXrayVersion');
      log('Build code assets: ${input.config.buildCodeAssets}');

      if (!input.config.buildCodeAssets) {
        log('Code assets are disabled.', level: 'WARNING');
        return;
      }

      final targetOS = input.config.code.targetOS;
      final targetArch = input.config.code.targetArchitecture;

      log('Target OS: $targetOS');
      log('Target architecture: $targetArch');

      if (targetOS != OS.windows && targetOS != OS.linux) {
        log('Unsupported OS: $targetOS', level: 'WARNING');
        return;
      }

      final platform = switch (targetOS) {
        OS.windows => 'windows',
        OS.linux => 'linux',
        _ => throw UnsupportedError('Unsupported OS: $targetOS'),
      };

      final architecture = switch (targetArch) {
        Architecture.x64 => 'x64',
        Architecture.arm64 => 'arm64',
        _ => throw UnsupportedError('Unsupported architecture: $targetArch'),
      };

      final libraryName = switch (targetOS) {
        OS.windows => 'libxray.dll',
        OS.linux => 'libxray.so',
        _ => throw UnsupportedError('Unsupported OS: $targetOS'),
      };

      final zipName = 'libxray-$platform-$architecture.zip';

      final downloadUrl = Uri.parse('$baseUrl/$zipName');

      log('Platform: $platform');
      log('Architecture: $architecture');
      log('Library: $libraryName');
      log('Archive: $zipName');
      log('Download URL: $downloadUrl');

      // Shared cache directory.
      final cacheDirectory = Directory.fromUri(
        input.outputDirectoryShared.resolve(
          'libxray/$libXrayVersion/$platform/$architecture/',
        ),
      );

      log('Cache directory: ${cacheDirectory.path}');

      await cacheDirectory.create(recursive: true);

      final cachedLibrary = File.fromUri(
        cacheDirectory.uri.resolve(libraryName),
      );

      if (!await cachedLibrary.exists()) {
        log('Cached library not found.');

        log('Downloading libXray $libXrayVersion');

        final zipBytes = await downloadFile(downloadUrl);

        log('Download completed.');
        log('Archive size: ${formatSize(zipBytes.length)}');

        log('Extracting ZIP archive...');

        final archive = ZipDecoder().decodeBytes(zipBytes);

        log('Archive entries: ${archive.files.length}');

        final matches = archive.files.where((file) {
          final fileName = file.name.split('/').last;

          return file.isFile &&
              fileName.toLowerCase() == libraryName.toLowerCase();
        }).toList();

        if (matches.length != 1) {
          throw StateError(
            'Expected one $libraryName, found ${matches.length}.',
          );
        }

        await cachedLibrary.writeAsBytes(matches.single.content, flush: true);

        log('Extracted: ${cachedLibrary.path}');
        log('Library size: ${formatSize(await cachedLibrary.length())}');
      } else {
        log('Using cached library: ${cachedLibrary.path}');
      }

      // Copy the library into the current build output.
      final outputDirectory = Directory.fromUri(input.outputDirectory);

      await outputDirectory.create(recursive: true);

      final outputLibrary = File.fromUri(
        input.outputDirectory.resolve(libraryName),
      );

      log('Copying library to build output...');

      await cachedLibrary.copy(outputLibrary.path);

      log('Copied to: ${outputLibrary.path}');

      // Register the native library with Flutter.
      output.assets.code.add(
        CodeAsset(
          package: input.packageName,
          name: 'src/gen/libxray_generated_bindings.dart',
          file: outputLibrary.uri,
          linkMode: DynamicLoadingBundled(),
        ),
      );

      log('Code asset registered successfully.');
      log('libXray ready: ${outputLibrary.path}');
    } catch (error, stackTrace) {
      log('Build failed: $error', level: 'ERROR');
      log('Stack trace:\n$stackTrace', level: 'ERROR');

      rethrow;
    } finally {
      log('========== BUILD HOOK END ==========');
    }
  });
}

String formatSize(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }

  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(2)} KB';
  }

  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}

Future<List<int>> downloadFile(Uri url) async {
  final client = HttpClient();
  final stopwatch = Stopwatch()..start();

  try {
    log('Connecting to $url');

    final request = await client.getUrl(url);

    final response = await request.close();

    log('HTTP status: ${response.statusCode}');

    if (response.statusCode != HttpStatus.ok) {
      throw HttpException(
        'Download failed: HTTP ${response.statusCode}',
        uri: url,
      );
    }

    final totalBytes = response.contentLength;

    log('Total size: ${totalBytes > 0 ? formatSize(totalBytes) : 'Unknown'}');

    final bytes = <int>[];

    int receivedBytes = 0;
    int lastPercentage = -1;
    int lastLoggedSecond = -1;

    await for (final chunk in response) {
      bytes.addAll(chunk);

      receivedBytes += chunk.length;

      if (totalBytes > 0) {
        final percentage = (receivedBytes * 100 ~/ totalBytes);

        if (percentage >= lastPercentage + 5 || percentage == 100) {
          lastPercentage = percentage;

          log(
            'Downloading: $percentage% '
            '(${formatSize(receivedBytes)} / ${formatSize(totalBytes)})',
          );
        }
      } else {
        final seconds = stopwatch.elapsed.inSeconds;

        if (seconds >= lastLoggedSecond + 2) {
          lastLoggedSecond = seconds;

          log('Downloaded: ${formatSize(receivedBytes)}');
        }
      }
    }

    stopwatch.stop();

    log('Download finished.');
    log('Downloaded: ${formatSize(receivedBytes)}');
    log('Duration: ${stopwatch.elapsedMilliseconds} ms');

    return bytes;
  } catch (error, stackTrace) {
    log('Download failed: $error', level: 'ERROR');
    log('Stack trace:\n$stackTrace', level: 'ERROR');

    rethrow;
  } finally {
    client.close(force: true);
  }
}
