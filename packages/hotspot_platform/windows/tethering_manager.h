#pragma once
#include <string>
#include <vector>
#include <functional>

namespace hotspot_platform {

struct ClientInfo {
    std::string mac_address;
    std::string ip_address;
    std::string hostname;
};

struct TetheringState {
    bool is_running;
    int client_count;
    std::string ssid;
    std::string password;
    int band; // 0=2.4GHz, 1=5GHz, 2=any
};

class TetheringManager {
public:
    TetheringManager();
    ~TetheringManager();

    // Check if modern WinRT tethering API is available
    bool CheckModernApiAvailable();
    // Check if WiFi adapter is present
    bool CheckWifiAdapterAvailable();

    // Configure hotspot SSID, password, band
    bool ConfigureHotspot(const std::string& ssid, const std::string& password, int band);

    // Start/stop tethering
    bool StartTethering();
    bool StopTethering();

    // Get current state
    TetheringState GetState();

    // Get connected clients
    std::vector<ClientInfo> GetConnectedClients();

    // Get the network interface index (for bandwidth monitoring)
    int GetInterfaceIndex();

private:
    bool is_running_ = false;
    std::string ssid_;
    std::string password_;
    int band_ = 2;
    int interface_index_ = -1;
};

} // namespace hotspot_platform
