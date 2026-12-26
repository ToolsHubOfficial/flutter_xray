# flutter_xray

Flutter plugin for [libXray](https://github.com/XTLS/libXray) (Xray-core).

**libXray:** `v26.12.22` (Invoke API v3)

Platforms: Android (API 24+), Windows x64, Linux x64.

This package only exposes libXray to Flutter. VPN services, tunnels and
configuration builders or parsers belong in other packages.

## Usage

```dart
import 'package:flutter_xray/xray.dart';

final xray = Xray.instance;

final config = jsonEncode(await xray.convertShareLinksToXrayJson(link));
await xray.run(config);
await xray.stop();
```

Every call returns a typed value or throws `XrayException`.

### Latency

```dart
final results = await xray.pingBatch([PingTarget(config)]);
```

libXray accepts one to five targets per batch.

## Concurrency

* `run`, `stop`, `test`, `pingBatch`, `isRunning`, `resetConnections` are queued
  and run one at a time.
* Other calls run in parallel (four at once).
* Nothing blocks the UI thread. On desktop each call uses a background isolate.
* libXray rejects `test` and `pingBatch` while Xray runs in the same process.

## Configuration

The JSON is passed to libXray unchanged. Set options such as
`xray.location.asset` in its root `env` object.

## Architecture

```
Xray                      public API
  XrayClient              envelope, typed results, queues
    XrayTransport
      FfiTransport        Windows, Linux (CGoInvoke / CGoFree)
      MethodChannel       Android
```

## Maintaining

* Android uses `io.github.toolshubofficial:libxray` (`android/build.gradle.kts`).
  It must be **26.12.22 or newer**.
* Desktop libraries live in `assets/<os>/libXray.zip`.
* Only one Go runtime may be loaded per process: do not combine with another
  Go-based native library.

## Testing

```sh
unzip assets/linux/libXray.zip -d /tmp/libxray
LIBXRAY_PATH=/tmp/libxray/libXray.so flutter test
```

## License

MIT
