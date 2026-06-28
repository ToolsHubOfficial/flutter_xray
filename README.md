# flutter_xray

A Flutter plugin for integrating **libXray** into Flutter applications.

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

This import exposes both `Xray` and `XrayResponse<T>`.

## Initialize

> **Note**
>
> `Xray.init()` is only required on **desktop platforms** (Windows and Linux). It prepares the native library by extracting the required binary files.
>
> On **Android**, calling this method is **optional** and has no effect, so you can safely omit it.

``` dart
await Xray.init();
```

## Basic Example

``` dart
final response = await Xray.xrayVersion();

if (response.success) {
  print(response.data);
} else {
  print(response.error);
}
```

## Response Format

Almost every API returns `XrayResponse<T>`.

  | Property   |  Type                   |   Description            |
  |------------|-------------------------|--------------------------|
  |`success`   | `bool`                  | Operation status         |
  |`data`      | `T?`                    | Returned data            |
  |`error`     | `String?`               | Error message            |
  |`raw`       | `Map<String,dynamic>`   | Original native response |

## Available APIs

  | Method                            |  Description                          |
  |-----------------------------------|---------------------------------------|
  | `init()`                          | Initializes the native library.       |
  | `setTunFd()`                      | Sets the TUN file descriptor.         |
  | `initDns()`                       | Initializes DNS.                      |
  | `resetDns()`                      | Resets DNS.                           |
  | `runXray()`                       | Runs Xray using a config file.        |
  | `runXrayFromJSON()`               | Runs Xray using a JSON configuration. |
  | `stopXray()`                      | Stops Xray.                           |
  | `ping()`                          | Connectivity test.                    |
  | `queryStats()`                    | Returns traffic statistics.           |
  | `getFreePorts()`                  | Returns free ports.                   |
  | `convertShareLinksToXrayJson()`   | Converts share links to JSON.         |
  | `convertXrayJsonToShareLinks()`   | Converts JSON to share links.         |
  | `readGeoFiles()`                  | Reads geo database references.        |
  | `countGeoData()`                  | Counts geo database entries.          |
  | `testXray()`                      | Validates configuration.              |
  | `xrayVersion()`                   | Returns libXray version.              |

## Supported Platforms

  | Platform | Support |
  |----------|---------|
  | Android  |   ✅    |
  | Windows  |   ✅    |
  | Linux    |   ✅    |
  | macOS    |   🚧    |
  | iOS      |   🚧    |

## License

MIT License.
