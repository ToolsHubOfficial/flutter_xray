import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_xray/src/client/xray_client.dart';
import 'package:flutter_xray/src/errors.dart';
import 'package:flutter_xray/src/transport/xray_transport.dart';

/// Records requests and lets the test decide when each one completes.
class FakeTransport implements XrayTransport {
  final requests = <Map<String, dynamic>>[];
  final pending = <Completer<String>>[];

  @override
  Future<String> invoke(String requestJson, {required bool exclusive}) {
    requests.add(jsonDecode(requestJson) as Map<String, dynamic>);
    final completer = Completer<String>();
    pending.add(completer);
    return completer.future;
  }

  void reply(int index, [Object data = const <String, Object>{}]) =>
      pending[index].complete(jsonEncode({'success': true, 'data': data}));
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeTransport transport;
  late XrayClient client;

  setUp(() {
    transport = FakeTransport();
    client = XrayClient(transport, maxConcurrency: 2);
  });

  test('lifecycle calls run one at a time, in call order', () async {
    final run = client.run('{}');
    final stop = client.stop();
    await settle();
    expect(transport.requests.map((r) => r['method']), ['runXray']);
    transport.reply(0);
    await run;
    await settle();
    expect(transport.requests.last['method'], 'stopXray');
    transport.reply(1);
    await stop;
  });

  test('stateless calls are bounded but do not wait for lifecycle', () async {
    unawaited(client.run('{}'));
    final ports = [for (var i = 0; i < 3; i++) client.getFreePorts(1)];
    await settle();
    expect(transport.requests, hasLength(3)); // runXray + two of the three
    transport.reply(1, {
      'ports': [1],
    });
    await settle();
    expect(transport.requests, hasLength(4));
    transport.reply(2, {
      'ports': [2],
    });
    transport.reply(3, {
      'ports': [3],
    });
    expect(await Future.wait(ports), [
      [1],
      [2],
      [3],
    ]);
    transport.reply(0);
  });

  test('a failed call throws and releases the lock', () async {
    final first = expectLater(client.stop(), throwsA(isA<XrayException>()));
    final second = client.stop();
    await settle();
    transport.pending[0].complete('{"success":false,"error":"boom"}');
    await first;
    await settle();
    transport.reply(1);
    await second;
  });

  test('run sends the configuration unchanged', () async {
    final run = client.run('{ "outbounds": [] }');
    await settle();
    expect(
      transport.requests.single['payload']['xrayJson'],
      '{ "outbounds": [] }',
    );
    transport.reply(0);
    await run;
  });
}
