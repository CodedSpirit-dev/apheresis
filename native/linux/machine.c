// The data that only the system knows, on Linux.
#include <stdint.h>

#ifdef __linux__
#include <glob.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// The first mode of each monitor is its own resolution, in the format `3840x2160`.
int32_t apheresis_screen_edge(void) {
    int32_t edge = 0;
    glob_t found;
    if (glob("/sys/class/drm/card*-*/modes", 0, NULL, &found) != 0) return 0;
    for (size_t i = 0; i < found.gl_pathc; i++) {
        int w = 0, h = 0;
        FILE *modes = fopen(found.gl_pathv[i], "r");
        if (!modes) continue;
        if (fscanf(modes, "%dx%d", &w, &h) == 2) {
            if (w > edge) edge = w;
            if (h > edge) edge = h;
        }
        fclose(modes);
    }
    globfree(&found);
    return edge;
}

// GNOME draws no title bar around the windows of Wayland, and the ui package does not draw one. Through X11 the window
// gets the title bar of GNOME. Call this function before the first window opens.
void apheresis_ask_window_frame(void) {
    const char *desktop = getenv("XDG_CURRENT_DESKTOP"), *x11 = getenv("DISPLAY");
    if (desktop && strstr(desktop, "GNOME") && x11 && x11[0]) unsetenv("WAYLAND_DISPLAY");
}

int32_t apheresis_system_language(void) { return 0; }
int32_t apheresis_system_look(void) { return 0; }
void apheresis_window_look(int32_t light, int32_t strong, int32_t accent) { (void)light; (void)strong; (void)accent; }
void apheresis_draw_on_processor(void) {}
#endif
