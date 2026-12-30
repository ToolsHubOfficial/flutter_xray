# flutter_xray

A Flutter plugin for integrating **libXray** into Flutter applications.

**libXray version:** `v26.12.22`

## Installation

``` yaml
dependencies:
  flutter_xray: ^latest_version
```

``` bash
flutter pub get
```

## Import

``` dart
import 'package:flutter_xray/xray.dart';
```

This import exposes `Xray`, `XrayException` and the result models.

## Initialize

> **Note**
>
> `Xray.instance.init()` is **optional** on all platforms. It loads the native
> library and returns the Xray version, so you can detect problems early.

``` dart
final version = await Xray.instance.init();
```

## Basic Example

``` dart
import 'dart:convert';
 
import 'package:flutter_xray/xray.dart';
 
Future<void> connect(String shareLink) async {
  try {
    final config = await Xray.instance.convertShareLinksToXrayJson(shareLink);
    await Xray.instance.run(jsonEncode(config));
  } on XrayException catch (e) {
    print(e.message);
  }
}
 
Future<void> disconnect() => Xray.instance.stop();
```

> `run()` starts the Xray core with your configuration. It does not add inbounds
> or create a system VPN.

## Response Format

Every API returns its data directly. When a call fails, it throws
`XrayException`.

  | Property           |  Type     |   Description                  |
  |--------------------|-----------|--------------------------------|
  |`method`            | `String`  | The libXray method that failed |
  |`message`           | `String`  | Error message                  |
  |`isAlreadyRunning`  | `bool`    | Xray is already running        |

## Available APIs

  | Method                            |  Description                            |
  |-----------------------------------|-----------------------------------------|
  | `init()`                          | Initializes the native library.         |
  | `version()`                       | Returns the Xray version.               |
  | `run()`                           | Runs Xray using a JSON configuration.   |
  | `stop()`                          | Stops Xray.                             |
  | `isRunning()`                     | Returns whether Xray is running.        |
  | `test()`                          | Validates a configuration.              |
  | `pingBatch()`                     | Tests the latency of 1 to 5 configs.    |
  | `resetConnections()`              | Reconnects outbound TCP connections.    |
  | `getFreePorts()`                  | Returns free ports.                     |
  | `convertShareLinksToXrayJson()`   | Converts share links to JSON.           |
  | `convertXrayJsonToShareLinks()`   | Converts JSON to share links.           |
  | `decodeSubscriptionText()`        | Decrypts an age-encrypted subscription. |
  | `generateAgeKeyPair()`            | Generates an age key pair.              |
  | `countGeoData()`                  | Writes a summary of a geo database.     |
  | `getWindowsVpnUplink()`           | Detects uplink changes (Windows only).  |

All methods are called on `Xray.instance`.

## Ping

``` dart
final results = await Xray.instance.pingBatch(
  [PingTarget(configJson)],
  timeout: const Duration(seconds: 5),
);
 
final result = results.first;
print(result.success ? '${result.delayMs} ms' : result.error);
```

## Configuration

The JSON configuration is passed to libXray unchanged. Settings such as the geo
files folder belong in its `env` object:

``` json
{
  "env": { "xray.location.asset": "/path/to/geo" },
  "outbounds": []
}
```

To use `resetConnections()`, add `"libxray.conntrack": "true"` to `env` on the
first `run()`.

## Concurrency

Calls never block the UI thread.

- `run`, `stop`, `isRunning`, `test`, `pingBatch` and `resetConnections` run one
  at a time, in order.
- Other methods run in parallel.
- `test` and `pingBatch` fail while Xray is running in the same process.

## Supported Platforms

  | Platform | Support |
  |----------|---------|
  | Android  |   ✅    |
  | Windows  |   ✅    |
  | Linux    |   ✅    |
  | macOS    |   🚧    |
  | iOS      |   🚧    |

Android requires API 24 or newer. Windows and Linux support x64 only.

## License

MIT License.
