#include "netsh_fallback.h"

#include <windows.h>
#include <cstdio>
#include <array>

namespace hotspot_platform {

bool NetshFallback::ConfigureHostedNetwork(const std::string& ssid,
                                           const std::string& password) {
    std::string command = "netsh wlan set hostednetwork mode=allow ssid=\"" +
                          ssid + "\" key=\"" + password + "\"";
    std::string output = ExecuteCommand(command);
    return ParseSuccess(output);
}

bool NetshFallback::StartHostedNetwork() {
    std::string output = ExecuteCommand("netsh wlan start hostednetwork");
    return ParseSuccess(output);
}

bool NetshFallback::StopHostedNetwork() {
    std::string output = ExecuteCommand("netsh wlan stop hostednetwork");
    return ParseSuccess(output);
}

bool NetshFallback::IsHostedNetworkRunning() {
    std::string output = ExecuteCommand("netsh wlan show hostednetwork");
    // Check if status indicates "Started"
    return output.find("Started") != std::string::npos ||
           output.find("started") != std::string::npos;
}

std::string NetshFallback::ExecuteCommand(const std::string& command) {
    std::string result;

    SECURITY_ATTRIBUTES sa{};
    sa.nLength = sizeof(SECURITY_ATTRIBUTES);
    sa.bInheritHandle = TRUE;
    sa.lpSecurityDescriptor = nullptr;

    HANDLE read_pipe = nullptr;
    HANDLE write_pipe = nullptr;
    if (!CreatePipe(&read_pipe, &write_pipe, &sa, 0)) {
        return result;
    }

    // Ensure the read handle is not inherited
    SetHandleInformation(read_pipe, HANDLE_FLAG_INHERIT, 0);

    STARTUPINFOA si{};
    si.cb = sizeof(STARTUPINFOA);
    si.hStdOutput = write_pipe;
    si.hStdError = write_pipe;
    si.dwFlags |= STARTF_USESTDHANDLES;

    PROCESS_INFORMATION pi{};
    std::string cmd_line = "cmd.exe /C " + command;

    BOOL success = CreateProcessA(
        nullptr,
        cmd_line.data(),
        nullptr,
        nullptr,
        TRUE,
        CREATE_NO_WINDOW,
        nullptr,
        nullptr,
        &si,
        &pi
    );

    // Close the write end in the parent so ReadFile will eventually return
    CloseHandle(write_pipe);

    if (success) {
        std::array<char, 4096> buffer{};
        DWORD bytes_read = 0;
        while (ReadFile(read_pipe, buffer.data(), static_cast<DWORD>(buffer.size() - 1),
                        &bytes_read, nullptr) && bytes_read > 0) {
            buffer[bytes_read] = '\0';
            result += buffer.data();
        }

        WaitForSingleObject(pi.hProcess, INFINITE);
        CloseHandle(pi.hProcess);
        CloseHandle(pi.hThread);
    }

    CloseHandle(read_pipe);
    return result;
}

bool NetshFallback::ParseSuccess(const std::string& output) {
    // netsh commands typically output messages containing these on success
    if (output.find("hosted network started") != std::string::npos) return true;
    if (output.find("hosted network stopped") != std::string::npos) return true;
    if (output.find("successfully") != std::string::npos) return true;
    if (output.find("The hosted network mode has been set") != std::string::npos) return true;

    // Also check case-insensitive common patterns
    if (output.find("SSID") != std::string::npos &&
        output.find("key") != std::string::npos) {
        return true;
    }

    return false;
}

} // namespace hotspot_platform
