#include "hotspot_platform_plugin.h"

// This must be included before many other Windows headers.
#include <windows.h>

// For getPlatformVersion; remove unless needed for your plugin implementation.
#include <VersionHelpers.h>

#include <flutter/event_channel.h>
#include <flutter/event_stream_handler_functions.h>
#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <sstream>
#include <string>

namespace hotspot_platform {

// static
void HotspotPlatformPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto method_channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "hotspot_platform",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<HotspotPlatformPlugin>(registrar);

  method_channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  // Set up bandwidth EventChannel
  plugin->bandwidth_channel_ =
      std::make_unique<flutter::EventChannel<flutter::EncodableValue>>(
          registrar->messenger(), "hotspot_platform/bandwidth",
          &flutter::StandardMethodCodec::GetInstance());

  auto bandwidth_handler =
      std::make_unique<flutter::StreamHandlerFunctions<flutter::EncodableValue>>(
          [plugin_pointer = plugin.get()](
              const flutter::EncodableValue *arguments,
              std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> &&events)
              -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
            plugin_pointer->bandwidth_sink_ = std::move(events);
            return nullptr;
          },
          [plugin_pointer = plugin.get()](const flutter::EncodableValue *arguments)
              -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
            plugin_pointer->bandwidth_sink_ = nullptr;
            return nullptr;
          });
  plugin->bandwidth_channel_->SetStreamHandler(std::move(bandwidth_handler));

  // Set up clients EventChannel
  plugin->clients_channel_ =
      std::make_unique<flutter::EventChannel<flutter::EncodableValue>>(
          registrar->messenger(), "hotspot_platform/clients",
          &flutter::StandardMethodCodec::GetInstance());

  auto clients_handler =
      std::make_unique<flutter::StreamHandlerFunctions<flutter::EncodableValue>>(
          [plugin_pointer = plugin.get()](
              const flutter::EncodableValue *arguments,
              std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> &&events)
              -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
            plugin_pointer->clients_sink_ = std::move(events);
            return nullptr;
          },
          [plugin_pointer = plugin.get()](const flutter::EncodableValue *arguments)
              -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
            plugin_pointer->clients_sink_ = nullptr;
            return nullptr;
          });
  plugin->clients_channel_->SetStreamHandler(std::move(clients_handler));

  registrar->AddPlugin(std::move(plugin));
}

HotspotPlatformPlugin::HotspotPlatformPlugin(
    flutter::PluginRegistrarWindows *registrar)
    : registrar_(registrar) {}

HotspotPlatformPlugin::~HotspotPlatformPlugin() {
  bandwidth_monitor_.Stop();
}

void HotspotPlatformPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {

  const auto &method_name = method_call.method_name();

  if (method_name == "getPlatformVersion") {
    std::ostringstream version_stream;
    version_stream << "Windows ";
    if (IsWindows10OrGreater()) {
      version_stream << "10+";
    } else if (IsWindows8OrGreater()) {
      version_stream << "8";
    } else if (IsWindows7OrGreater()) {
      version_stream << "7";
    }
    result->Success(flutter::EncodableValue(version_stream.str()));

  } else if (method_name == "checkCapability") {
    bool modern_api = tethering_manager_.CheckModernApiAvailable();
    bool wifi_adapter = tethering_manager_.CheckWifiAdapterAvailable();

    flutter::EncodableMap response;
    response[flutter::EncodableValue("modernApiAvailable")] =
        flutter::EncodableValue(modern_api);
    response[flutter::EncodableValue("wifiAdapterAvailable")] =
        flutter::EncodableValue(wifi_adapter);
    result->Success(flutter::EncodableValue(response));

  } else if (method_name == "configureHotspot") {
    const auto *args = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (!args) {
      result->Error("INVALID_ARGUMENTS", "Expected a map of arguments");
      return;
    }

    std::string ssid;
    std::string password;
    int band = 2;

    auto ssid_it = args->find(flutter::EncodableValue("ssid"));
    if (ssid_it != args->end()) {
      ssid = std::get<std::string>(ssid_it->second);
    }
    auto password_it = args->find(flutter::EncodableValue("password"));
    if (password_it != args->end()) {
      password = std::get<std::string>(password_it->second);
    }
    auto band_it = args->find(flutter::EncodableValue("band"));
    if (band_it != args->end()) {
      band = std::get<int>(band_it->second);
    }

    bool success = tethering_manager_.ConfigureHotspot(ssid, password, band);
    result->Success(flutter::EncodableValue(success));

  } else if (method_name == "startHotspot") {
    const auto *args = std::get_if<flutter::EncodableMap>(method_call.arguments());
    bool use_fallback = false;

    if (args) {
      auto fallback_it = args->find(flutter::EncodableValue("useFallback"));
      if (fallback_it != args->end()) {
        use_fallback = std::get<bool>(fallback_it->second);
      }
    }

    bool success = false;
    if (use_fallback) {
      success = netsh_fallback_.StartHostedNetwork();
    } else {
      success = tethering_manager_.StartTethering();
    }
    result->Success(flutter::EncodableValue(success));

  } else if (method_name == "stopHotspot") {
    bool success = tethering_manager_.StopTethering();
    result->Success(flutter::EncodableValue(success));

  } else if (method_name == "getConnectedClients") {
    auto clients = tethering_manager_.GetConnectedClients();
    flutter::EncodableList client_list;

    for (const auto &client : clients) {
      flutter::EncodableMap client_map;
      client_map[flutter::EncodableValue("macAddress")] =
          flutter::EncodableValue(client.mac_address);
      client_map[flutter::EncodableValue("ipAddress")] =
          flutter::EncodableValue(client.ip_address);
      client_map[flutter::EncodableValue("hostname")] =
          flutter::EncodableValue(client.hostname);
      client_list.push_back(flutter::EncodableValue(client_map));
    }
    result->Success(flutter::EncodableValue(client_list));

  } else if (method_name == "startBandwidthMonitoring") {
    int interface_index = tethering_manager_.GetInterfaceIndex();
    if (interface_index < 0) {
      result->Error("NO_INTERFACE", "No active tethering interface found");
      return;
    }

    int interval_ms = 1000;
    const auto *args = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (args) {
      auto interval_it = args->find(flutter::EncodableValue("intervalMs"));
      if (interval_it != args->end()) {
        interval_ms = std::get<int>(interval_it->second);
      }
    }

    bool started = bandwidth_monitor_.Start(
        interface_index, interval_ms,
        [this](const BandwidthData &data) {
          if (bandwidth_sink_) {
            flutter::EncodableMap bw_map;
            bw_map[flutter::EncodableValue("uploadRate")] =
                flutter::EncodableValue(data.upload_rate);
            bw_map[flutter::EncodableValue("downloadRate")] =
                flutter::EncodableValue(data.download_rate);
            bw_map[flutter::EncodableValue("totalUpload")] =
                flutter::EncodableValue(data.total_upload);
            bw_map[flutter::EncodableValue("totalDownload")] =
                flutter::EncodableValue(data.total_download);
            bandwidth_sink_->Success(flutter::EncodableValue(bw_map));
          }
        });
    result->Success(flutter::EncodableValue(started));

  } else if (method_name == "stopBandwidthMonitoring") {
    bandwidth_monitor_.Stop();
    result->Success(flutter::EncodableValue(true));

  } else {
    result->NotImplemented();
  }
}

}  // namespace hotspot_platform
