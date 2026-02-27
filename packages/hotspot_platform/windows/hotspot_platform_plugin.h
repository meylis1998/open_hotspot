#ifndef FLUTTER_PLUGIN_HOTSPOT_PLATFORM_PLUGIN_H_
#define FLUTTER_PLUGIN_HOTSPOT_PLATFORM_PLUGIN_H_

#include <flutter/event_channel.h>
#include <flutter/event_stream_handler_functions.h>
#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

#include "tethering_manager.h"
#include "bandwidth_monitor.h"
#include "netsh_fallback.h"

namespace hotspot_platform {

class HotspotPlatformPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  HotspotPlatformPlugin(flutter::PluginRegistrarWindows *registrar);

  virtual ~HotspotPlatformPlugin();

  // Disallow copy and assign.
  HotspotPlatformPlugin(const HotspotPlatformPlugin&) = delete;
  HotspotPlatformPlugin& operator=(const HotspotPlatformPlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

 private:
  flutter::PluginRegistrarWindows *registrar_;

  TetheringManager tethering_manager_;
  BandwidthMonitor bandwidth_monitor_;
  NetshFallback netsh_fallback_;

  std::unique_ptr<flutter::EventChannel<flutter::EncodableValue>> bandwidth_channel_;
  std::unique_ptr<flutter::EventChannel<flutter::EncodableValue>> clients_channel_;

  std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> bandwidth_sink_;
  std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> clients_sink_;
};

}  // namespace hotspot_platform

#endif  // FLUTTER_PLUGIN_HOTSPOT_PLATFORM_PLUGIN_H_
