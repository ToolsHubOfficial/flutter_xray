import 'dart:convert';

// Kept so that older stable Flutter releases still build.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_xray/xray.dart';

void main() => runApp(const MaterialApp(home: HomePage()));

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _link = TextEditingController();
  String _output = '';

  Future<void> _perform(Future<String> Function() action) async {
    String output;
    try {
      output = await action();
    } catch (e) {
      output = '$e';
    }
    if (mounted) setState(() => _output = output);
  }

  Future<String> _config() async => jsonEncode(
    await Xray.instance.convertShareLinksToXrayJson(_link.text.trim()),
  );

  Future<String> _ping() async {
    final results = await Xray.instance.pingBatch([
      PingTarget(await _config()),
    ]);
    final result = results.single;
    return result.success ? '${result.delayMs} ms' : result.error ?? 'failed';
  }

  Future<String> _run() async {
    await Xray.instance.run(await _config());
    return 'running';
  }

  Future<String> _stop() async {
    await Xray.instance.stop();
    return 'stopped';
  }

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actions = <String, Future<String> Function()>{
      'Version': Xray.instance.version,
      'Ping': _ping,
      'Run': _run,
      'Stop': _stop,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Xray')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _link,
            decoration: const InputDecoration(labelText: 'Share link'),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final MapEntry(:key, :value) in actions.entries)
                FilledButton(
                  onPressed: () => _perform(value),
                  child: Text(key),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SelectableText(_output),
        ],
      ),
    );
  }
}
