// What only the system knows: the size of the monitors, its language, and how the window is drawn.
#include <stddef.h>
#include <stdint.h>

#ifdef _WIN32
#include <windows.h>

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

// The ui package reads this variable when it opens its first window.
void apheresis_draw_on_processor(void) { SetEnvironmentVariableA("BLOOD_UI_FORCE_WARP", "1"); }
#else
int32_t apheresis_screen_edge(void) { return 0; }
int32_t apheresis_system_language(void) { return 0; }
void apheresis_draw_on_processor(void) {}
#endif
