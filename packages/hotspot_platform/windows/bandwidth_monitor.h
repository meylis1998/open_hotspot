#pragma once
#include <functional>
#include <thread>
#include <atomic>
#include <cstdint>

namespace hotspot_platform {

struct BandwidthData {
    double upload_rate;     // bytes/sec
    double download_rate;   // bytes/sec
    int64_t total_upload;   // total bytes
    int64_t total_download; // total bytes
};

using BandwidthCallback = std::function<void(const BandwidthData&)>;

class BandwidthMonitor {
public:
    BandwidthMonitor();
    ~BandwidthMonitor();

    bool Start(int interface_index, int interval_ms, BandwidthCallback callback);
    void Stop();
    bool IsRunning() const;

private:
    void MonitorLoop();

    std::atomic<bool> running_{false};
    std::thread monitor_thread_;
    int interface_index_ = -1;
    int interval_ms_ = 1000;
    BandwidthCallback callback_;

    int64_t last_in_octets_ = 0;
    int64_t last_out_octets_ = 0;
    int64_t total_in_ = 0;
    int64_t total_out_ = 0;
};

} // namespace hotspot_platform
