import 'package:flutter/material.dart';
import 'package:flutter_xray/xray.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _versionResult = 'Xray Version: -';

  Future<void> _getVersion() async {
    try {
      await Xray.init();
      final version = await Xray.xrayVersion();
      setState(() => _versionResult = 'Xray Version: ${version.data}');
    } catch (e) {
      setState(() => _versionResult = 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Flutter Xray Example')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_versionResult, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await _getVersion();
                },
                child: const Text('Get Xray Version'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
