## 1.0.0

Rewritten for libXray 26.12.22 (Invoke API v3). **Breaking release.**

* One `CGoInvoke` entry point, JSON envelopes, no Base64.
* Typed results; failures throw `XrayException`.
* Lifecycle calls are serialized, other calls run in parallel off the UI thread.
* New: `resetConnections`, age keys, subscription decryption.
* Windows/Linux are FFI plugins: the library is bundled at build time.
* Fixed: native response memory leak, Linux library name (`libXray.so`),
  stale library after upgrades, desktop archives shipped inside every app.

| 0.0.1 | 1.0.0 |
|---|---|
| `Xray.init()` | `Xray.instance.init()` (optional) |
| `runXrayFromJSON(configJSON, datDir)` | `run(json, assetDir:)` |
| `runXray(configPath)` | read the file, then `run` |
| `stopXray()` / `xrayVersion()` | `stop()` / `version()` |
| `testXray(configPath)` | `test(json)` |
| `ping(...)` | `pingBatch` |
| `setTunFd(fd)` | `env["xray.tun.fd"]` in the config |
| `readGeoFiles` | removed by libXray |
