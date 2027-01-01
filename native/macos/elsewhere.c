// The functions of this folder on the other systems, where nothing calls them.
#include <stdint.h>

#ifndef __APPLE__
int32_t apheresis_mac_accent(int32_t light) { (void)light; return 0; }
int32_t apheresis_mac_chosen(void) { return 0; }
int32_t apheresis_mac_pop_up(uint64_t host, const uint8_t *text, uint64_t len, float x, float y, float w, float h) {
    (void)host; (void)text; (void)len; (void)x; (void)y; (void)w; (void)h;
    return 0;
}
void apheresis_mac_menu_bar(const uint8_t *text, uint64_t len) { (void)text; (void)len; }
void apheresis_mac_dress(uint64_t host) { (void)host; }
void apheresis_mac_settings(uint64_t host) { (void)host; }
void apheresis_mac_working(int32_t on) { (void)on; }
void apheresis_mac_sidebar(float width) { (void)width; }
void apheresis_mac_toolbar(uint64_t host, const uint8_t *text, uint64_t len, const uint8_t *about, uint64_t about_len) {
    (void)host; (void)text; (void)len; (void)about; (void)about_len;
}
#endif
