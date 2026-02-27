#include "include/hotspot_platform/hotspot_platform_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "hotspot_platform_plugin.h"

void HotspotPlatformPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  hotspot_platform::HotspotPlatformPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
