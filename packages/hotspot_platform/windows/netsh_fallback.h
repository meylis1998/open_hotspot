#pragma once
#include <string>
#include <vector>

namespace hotspot_platform {

class NetshFallback {
public:
    bool ConfigureHostedNetwork(const std::string& ssid, const std::string& password);
    bool StartHostedNetwork();
    bool StopHostedNetwork();
    bool IsHostedNetworkRunning();

private:
    std::string ExecuteCommand(const std::string& command);
    bool ParseSuccess(const std::string& output);
};

} // namespace hotspot_platform
