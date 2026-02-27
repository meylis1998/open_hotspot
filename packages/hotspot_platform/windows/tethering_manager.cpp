#include "tethering_manager.h"

#include <windows.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Networking.Connectivity.h>
#include <winrt/Windows.Networking.NetworkOperators.h>

using namespace winrt;
using namespace Windows::Foundation;
using namespace Windows::Networking::Connectivity;
using namespace Windows::Networking::NetworkOperators;

namespace hotspot_platform {

TetheringManager::TetheringManager() {
    winrt::init_apartment(winrt::apartment_type::single_threaded);
}

TetheringManager::~TetheringManager() {}

bool TetheringManager::CheckModernApiAvailable() {
    try {
        auto profile = NetworkInformation::GetInternetConnectionProfile();
        if (!profile) {
            return false;
        }
        auto manager = NetworkOperatorTetheringManager::CreateFromConnectionProfile(profile);
        return manager != nullptr;
    } catch (...) {
        return false;
    }
}

bool TetheringManager::CheckWifiAdapterAvailable() {
    try {
        auto profiles = NetworkInformation::GetConnectionProfiles();
        for (const auto& profile : profiles) {
            if (profile.IsWlanConnectionProfile()) {
                return true;
            }
        }
        return false;
    } catch (...) {
        return false;
    }
}

bool TetheringManager::ConfigureHotspot(const std::string& ssid,
                                        const std::string& password,
                                        int band) {
    try {
        auto profile = NetworkInformation::GetInternetConnectionProfile();
        if (!profile) {
            return false;
        }

        auto manager = NetworkOperatorTetheringManager::CreateFromConnectionProfile(profile);
        auto config = NetworkOperatorTetheringAccessPointConfiguration();

        config.Ssid(winrt::to_hstring(ssid));
        config.Passphrase(winrt::to_hstring(password));

        // Set the band if supported
        switch (band) {
            case 0: // 2.4 GHz
                config.Band(TetheringWiFiBand::TwoPointFourGigahertz);
                break;
            case 1: // 5 GHz
                config.Band(TetheringWiFiBand::FiveGigahertz);
                break;
            case 2: // any
            default:
                config.Band(TetheringWiFiBand::Auto);
                break;
        }

        auto result = manager.ConfigureAccessPointAsync(config).get();

        if (result == NetworkOperatorTetheringOperationResult::Success) {
            ssid_ = ssid;
            password_ = password;
            band_ = band;
            return true;
        }
        return false;
    } catch (...) {
        return false;
    }
}

bool TetheringManager::StartTethering() {
    try {
        auto profile = NetworkInformation::GetInternetConnectionProfile();
        if (!profile) {
            return false;
        }

        auto manager = NetworkOperatorTetheringManager::CreateFromConnectionProfile(profile);
        auto result = manager.StartTetheringAsync().get();

        if (result.Status() == TetheringOperationStatus::Success) {
            is_running_ = true;

            // Try to get the interface index for bandwidth monitoring
            auto ap_profile = manager.GetCurrentAccessPointConfiguration();
            auto connections = NetworkInformation::GetConnectionProfiles();
            for (const auto& conn : connections) {
                if (conn.IsWlanConnectionProfile()) {
                    auto adapter = conn.NetworkAdapter();
                    if (adapter) {
                        interface_index_ = static_cast<int>(adapter.NetworkAdapterId().Data1);
                    }
                }
            }
            return true;
        }
        return false;
    } catch (...) {
        return false;
    }
}

bool TetheringManager::StopTethering() {
    try {
        auto profile = NetworkInformation::GetInternetConnectionProfile();
        if (!profile) {
            return false;
        }

        auto manager = NetworkOperatorTetheringManager::CreateFromConnectionProfile(profile);
        auto result = manager.StopTetheringAsync().get();

        if (result.Status() == TetheringOperationStatus::Success) {
            is_running_ = false;
            interface_index_ = -1;
            return true;
        }
        return false;
    } catch (...) {
        return false;
    }
}

TetheringState TetheringManager::GetState() {
    TetheringState state{};
    try {
        auto profile = NetworkInformation::GetInternetConnectionProfile();
        if (!profile) {
            return state;
        }

        auto manager = NetworkOperatorTetheringManager::CreateFromConnectionProfile(profile);
        state.is_running =
            (manager.TetheringOperationalState() == TetheringOperationalState::On);
        state.client_count = static_cast<int>(manager.ClientCount());

        auto config = manager.GetCurrentAccessPointConfiguration();
        state.ssid = winrt::to_string(config.Ssid());
        state.password = winrt::to_string(config.Passphrase());

        auto winrt_band = config.Band();
        if (winrt_band == TetheringWiFiBand::TwoPointFourGigahertz) {
            state.band = 0;
        } else if (winrt_band == TetheringWiFiBand::FiveGigahertz) {
            state.band = 1;
        } else {
            state.band = 2;
        }

        is_running_ = state.is_running;
    } catch (...) {
        // Return default state on error
    }
    return state;
}

std::vector<ClientInfo> TetheringManager::GetConnectedClients() {
    std::vector<ClientInfo> clients;
    try {
        auto profile = NetworkInformation::GetInternetConnectionProfile();
        if (!profile) {
            return clients;
        }

        auto manager = NetworkOperatorTetheringManager::CreateFromConnectionProfile(profile);
        auto tethering_clients = manager.GetTetheringClients();

        for (const auto& client : tethering_clients) {
            ClientInfo info;
            info.mac_address = winrt::to_string(client.MacAddress());
            auto host_names = client.HostNames();
            if (host_names.Size() > 0) {
                info.hostname = winrt::to_string(host_names.GetAt(0).DisplayName());
                // Use the first hostname entry as IP if available
                if (host_names.Size() > 1) {
                    info.ip_address = winrt::to_string(host_names.GetAt(1).DisplayName());
                }
            }
            clients.push_back(info);
        }
    } catch (...) {
        // Return empty list on error
    }
    return clients;
}

int TetheringManager::GetInterfaceIndex() {
    return interface_index_;
}

} // namespace hotspot_platform
