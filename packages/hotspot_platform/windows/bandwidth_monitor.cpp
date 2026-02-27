#include "bandwidth_monitor.h"

#include <windows.h>
#include <iphlpapi.h>
#include <chrono>

namespace hotspot_platform {

BandwidthMonitor::BandwidthMonitor() {}

BandwidthMonitor::~BandwidthMonitor() {
    Stop();
}

bool BandwidthMonitor::Start(int interface_index, int interval_ms,
                             BandwidthCallback callback) {
    if (running_.load()) {
        return false;
    }

    interface_index_ = interface_index;
    interval_ms_ = interval_ms;
    callback_ = callback;
    last_in_octets_ = 0;
    last_out_octets_ = 0;
    total_in_ = 0;
    total_out_ = 0;

    running_.store(true);
    monitor_thread_ = std::thread(&BandwidthMonitor::MonitorLoop, this);
    return true;
}

void BandwidthMonitor::Stop() {
    running_.store(false);
    if (monitor_thread_.joinable()) {
        monitor_thread_.join();
    }
}

bool BandwidthMonitor::IsRunning() const {
    return running_.load();
}

void BandwidthMonitor::MonitorLoop() {
    bool first_poll = true;

    while (running_.load()) {
        MIB_IF_ROW2 row{};
        row.InterfaceIndex = static_cast<NET_IFINDEX>(interface_index_);

        DWORD result = GetIfEntry2(&row);
        if (result == NO_ERROR) {
            int64_t current_in = static_cast<int64_t>(row.InOctets);
            int64_t current_out = static_cast<int64_t>(row.OutOctets);

            if (first_poll) {
                // Initialize baseline; don't report a delta on the first read
                last_in_octets_ = current_in;
                last_out_octets_ = current_out;
                first_poll = false;
            } else {
                int64_t delta_in = current_in - last_in_octets_;
                int64_t delta_out = current_out - last_out_octets_;

                // Guard against counter wraps or resets
                if (delta_in < 0) delta_in = 0;
                if (delta_out < 0) delta_out = 0;

                total_in_ += delta_in;
                total_out_ += delta_out;

                double seconds = interval_ms_ / 1000.0;
                BandwidthData data{};
                data.download_rate = delta_in / seconds;
                data.upload_rate = delta_out / seconds;
                data.total_download = total_in_;
                data.total_upload = total_out_;

                if (callback_) {
                    callback_(data);
                }

                last_in_octets_ = current_in;
                last_out_octets_ = current_out;
            }
        }

        std::this_thread::sleep_for(std::chrono::milliseconds(interval_ms_));
    }
}

} // namespace hotspot_platform
