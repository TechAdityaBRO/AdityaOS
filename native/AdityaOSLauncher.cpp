#define UNICODE
#define _UNICODE
#include <windows.h>
#include <shellapi.h>
#include <string>
#pragma comment(lib, "Shell32.lib")

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    wchar_t module[MAX_PATH]{};
    const DWORD length = GetModuleFileNameW(nullptr, module, MAX_PATH);
    if (length == 0 || length >= MAX_PATH) {
        MessageBoxW(nullptr, L"Could not locate the AdityaOS installation folder.", L"AdityaOS Setup", MB_OK | MB_ICONERROR);
        return 2;
    }

    std::wstring directory(module, length);
    const auto separator = directory.find_last_of(L"\\/");
    if (separator == std::wstring::npos) return 3;
    const std::wstring script = directory.substr(0, separator + 1) + L"AdityaOS.Setup.ps1";
    const std::wstring arguments =
        L"-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"" + script + L"\" -Gui";

    const auto result = reinterpret_cast<INT_PTR>(
        ShellExecuteW(nullptr, L"open", L"powershell.exe", arguments.c_str(), nullptr, SW_HIDE));
    if (result <= 32) {
        MessageBoxW(nullptr, L"AdityaOS Setup could not start Windows PowerShell.", L"AdityaOS Setup", MB_OK | MB_ICONERROR);
        return 4;
    }
    return 0;
}
