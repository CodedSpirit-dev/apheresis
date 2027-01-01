// What only the system knows: the size of the monitors, its language, and how the window is drawn.
#include <stddef.h>
#include <stdint.h>

#ifdef _WIN32
#include <windows.h>
#include <dwmapi.h>

static BOOL CALLBACK measure(HMONITOR monitor, HDC dc, LPRECT rect, LPARAM out) {
    MONITORINFO info = { .cbSize = sizeof(info) };
    int32_t *edge = (int32_t *)out;
    (void)dc; (void)rect;
    if (GetMonitorInfoW(monitor, &info)) {
        LONG w = info.rcMonitor.right - info.rcMonitor.left, h = info.rcMonitor.bottom - info.rcMonitor.top;
        if (w > *edge) *edge = w;
        if (h > *edge) *edge = h;
    }
    return TRUE;
}

// Long side of the biggest monitor in pixels; 0 when it is not known.
int32_t apheresis_screen_edge(void) {
    int32_t edge = 0;
    DPI_AWARENESS_CONTEXT before = SetThreadDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    EnumDisplayMonitors(NULL, NULL, measure, (LPARAM)&edge);
    if (before) SetThreadDpiAwarenessContext(before);
    return edge;
}

// 1 for Spanish, 2 for any other language, 0 when it is not known.
int32_t apheresis_system_language(void) { return PRIMARYLANGID(GetUserDefaultUILanguage()) == LANG_SPANISH ? 1 : 2; }

// 1 when the user prefers light programs, and 2 more when they ask for high contrast.
int32_t apheresis_system_look(void) {
    DWORD light = 0, size = sizeof(light);
    HIGHCONTRASTW contrast = { .cbSize = sizeof(contrast) };
    (void)RegGetValueW(HKEY_CURRENT_USER, L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
        L"AppsUseLightTheme", RRF_RT_REG_DWORD, NULL, &light, &size);
    BOOL known = SystemParametersInfoW(SPI_GETHIGHCONTRAST, sizeof(contrast), &contrast, 0);
    return (light ? 1 : 0) | (known && (contrast.dwFlags & HCF_HIGHCONTRASTON) ? 2 : 0);
}

static BOOL CALLBACK paint_title(HWND window, LPARAM light) {
    BOOL dark = !light;
    (void)DwmSetWindowAttribute(window, 20 /* DWMWA_USE_IMMERSIVE_DARK_MODE */, &dark, sizeof(dark));
    return TRUE;
}

// The title bar belongs to Windows: it only asks whether it is light or dark.
void apheresis_window_look(int32_t light, int32_t strong, int32_t accent) {
    (void)strong; (void)accent;
    EnumThreadWindows(GetCurrentThreadId(), paint_title, light);
}

// The ui package reads this variable when it opens its first window.
void apheresis_draw_on_processor(void) { SetEnvironmentVariableA("BLOOD_UI_FORCE_WARP", "1"); }
#elif !defined(__APPLE__)
int32_t apheresis_screen_edge(void) { return 0; }
int32_t apheresis_system_language(void) { return 0; }
int32_t apheresis_system_look(void) { return 0; }
void apheresis_window_look(int32_t light, int32_t strong, int32_t accent) { (void)light; (void)strong; (void)accent; }
void apheresis_draw_on_processor(void) {}
#endif
