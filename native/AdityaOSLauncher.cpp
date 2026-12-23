// Small native launcher for the shared PowerShell setup engine.
#include <windows.h>
#include <string>

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    wchar_t path[MAX_PATH]{};
    if (!GetModuleFileNameW(nullptr, path, MAX_PATH)) return 2;
    std::wstring command = L"powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"";
    std::wstring exePath(path);
    const auto slash = exePath.find_last_of(L"\\/");
    if (slash == std::wstring::npos) return 3;
    command += exePath.substr(0, slash + 1) + L"AdityaOS.Setup.ps1\"";
    STARTUPINFOW startup{sizeof(startup)};
    PROCESS_INFORMATION process{};
    if (!CreateProcessW(nullptr, command.data(), nullptr, nullptr, FALSE, 0, nullptr, nullptr, &startup, &process)) {
        MessageBoxW(nullptr, L"Could not start AdityaOS Setup.", L"AdityaOS", MB_ICONERROR);
        return 4;
    }
    WaitForSingleObject(process.hProcess, INFINITE);
    DWORD code = 1;
    GetExitCodeProcess(process.hProcess, &code);
    CloseHandle(process.hThread);
    CloseHandle(process.hProcess);
    return static_cast<int>(code);
}
