#include "include/flutter_xray/flutter_xray_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "flutter_xray_plugin.h"

void FlutterXrayPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  flutter_xray::FlutterXrayPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
