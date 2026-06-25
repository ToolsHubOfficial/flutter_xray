#ifndef FLUTTER_PLUGIN_FLUTTER_XRAY_PLUGIN_H_
#define FLUTTER_PLUGIN_FLUTTER_XRAY_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace flutter_xray {

class FlutterXrayPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  FlutterXrayPlugin();

  virtual ~FlutterXrayPlugin();

  // Disallow copy and assign.
  FlutterXrayPlugin(const FlutterXrayPlugin&) = delete;
  FlutterXrayPlugin& operator=(const FlutterXrayPlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace flutter_xray

#endif  // FLUTTER_PLUGIN_FLUTTER_XRAY_PLUGIN_H_
