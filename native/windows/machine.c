// The data that only the system knows: the size of the monitors, its language and how it draws the window.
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

// The long side of the largest monitor in pixels. It is 0 if the system does not know it.
int32_t apheresis_screen_edge(void) {
    int32_t edge = 0;
    DPI_AWARENESS_CONTEXT before = SetThreadDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    EnumDisplayMonitors(NULL, NULL, measure, (LPARAM)&edge);
    if (before) SetThreadDpiAwarenessContext(before);
    return edge;
}

// Returns 1 for Spanish, 2 for all other languages, and 0 if the system does not know the language.
int32_t apheresis_system_language(void) { return PRIMARYLANGID(GetUserDefaultUILanguage()) == LANG_SPANISH ? 1 : 2; }

// Returns 1 if the user prefers light programs, and adds 2 if the user asks for high contrast.
int32_t apheresis_system_look(void) {
    DWORD light = 0, size = sizeof(light);
    HIGHCONTRASTW contrast = { .cbSize = sizeof(contrast) };
    (void)RegGetValueW(HKEY_CURRENT_USER, L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
        L"AppsUseLightTheme", RRF_RT_REG_DWORD, NULL, &light, &size);
    BOOL known = SystemParametersInfoW(SPI_GETHIGHCONTRAST, sizeof(contrast), &contrast, 0);
    return (light ? 1 : 0) | (known && (contrast.dwFlags & HCF_HIGHCONTRASTON) ? 2 : 0);
}

// The installer puts the icon in the folder of the program. Without that icon, Windows shows its own.
static HICON icon_of(int size) {
    wchar_t path[MAX_PATH];
    DWORD n = GetModuleFileNameW(NULL, path, MAX_PATH);
    while (n > 0 && path[n - 1] != L'\\') n--;
    if (n == 0 || n + 14 > MAX_PATH) return NULL;
    lstrcpyW(path + n, L"apheresis.ico");
    return LoadImageW(NULL, path, IMAGE_ICON, size, size, LR_LOADFROMFILE | LR_SHARED);
}

static void show_icon(HWND window) {
    static HICON large, little;
    if (!large) large = icon_of(GetSystemMetrics(SM_CXICON)), little = icon_of(GetSystemMetrics(SM_CXSMICON));
    if (large) SendMessageW(window, WM_SETICON, ICON_BIG, (LPARAM)large);
    if (little) SendMessageW(window, WM_SETICON, ICON_SMALL, (LPARAM)little);
}

static BOOL CALLBACK paint_title(HWND window, LPARAM light) {
    BOOL dark = !light;
    (void)DwmSetWindowAttribute(window, 20 /* DWMWA_USE_IMMERSIVE_DARK_MODE */, &dark, sizeof(dark));
    show_icon(window);
    return TRUE;
}

// The title bar belongs to Windows. The program only tells Windows if the title bar is light or dark.
void apheresis_window_look(int32_t light, int32_t strong, int32_t accent) {
    (void)strong; (void)accent;
    EnumThreadWindows(GetCurrentThreadId(), paint_title, light);
}

// The ui package reads this variable when it opens its first window.
void apheresis_draw_on_processor(void) { SetEnvironmentVariableA("BLOOD_UI_FORCE_WARP", "1"); }
void apheresis_ask_window_frame(void) {}
#endif
