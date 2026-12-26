// Runs against the real desktop library:
//   unzip assets/linux/libXray.zip -d /tmp/libxray
//   LIBXRAY_PATH=/tmp/libxray/libXray.so flutter test
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/src/client/xray_client.dart';
import 'package:flutter_xray/src/errors.dart';
import 'package:flutter_xray/src/models/models.dart';
import 'package:flutter_xray/src/transport/ffi_transport.dart';

void main() {
  final path = Platform.environment['LIBXRAY_PATH'];
  final skip = path == null ? 'LIBXRAY_PATH is not set' : null;
  final client = XrayClient(FfiTransport(libraryPath: path));
  const direct = '{"outbounds":[{"tag":"proxy","protocol":"freedom"}]}';

  test('reports the bundled core version', () async {
    expect(await client.version(), '26.12.22');
  }, skip: skip);

  test('stateless helpers work concurrently', () async {
    final results = await Future.wait([
      for (var i = 0; i < 40; i++) client.getFreePorts(2),
    ]);
    expect(results.every((ports) => ports.length == 2), isTrue);

    final config = await client.convertShareLinksToXrayJson(
      'vless://00000000-0000-0000-0000-000000000000@example.com:443'
      '?security=tls&type=tcp#node',
    );
    expect(config['outbounds'], hasLength(1));
    final links = await client.convertXrayJsonToShareLinks(jsonEncode(config));
    expect(links, startsWith('vless://'));

    final key = await client.generateAgeKeyPair();
    expect(key.secretKey, startsWith('AGE-SECRET-KEY-1'));
    expect(await client.decodeSubscriptionText('plain'), 'plain');
  }, skip: skip);

  test('runs the full lifecycle', () async {
    await client.test(direct);
    await client.run(direct);
    expect(await client.isRunning(), isTrue);
    await expectLater(
      client.run(direct),
      throwsA(isA<XrayException>().having((e) => e.isAlreadyRunning, '', true)),
    );
    await expectLater(client.test(direct), throwsA(isA<XrayException>()));
    await client.stop();
    expect(await client.isRunning(), isFalse);
  }, skip: skip);

  test('pings through a direct outbound', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) => request.response.close());
    final results = await client.pingBatch(
      List.filled(5, const PingTarget(direct)),
      url: 'http://127.0.0.1:${server.port}/',
      warm: true,
    );
    await server.close(force: true);
    expect(results, hasLength(5));
    expect(
      results.every((r) => r.success),
      isTrue,
      reason: '${results.first.error}',
    );
  }, skip: skip);
}
