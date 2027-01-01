// What only the system knows or asks: the folder dialog, the size of the screens, the language and the
// accent colour of the user.
#import "apheresis_mac.h"

// Path of the folder the user picks, in UTF-8. Returns its length, or 0 when they cancel.
int32_t apheresis_choose_folder(uint8_t *out, uint64_t cap) {
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.canChooseDirectories = YES;
    panel.canChooseFiles = NO;
    panel.canCreateDirectories = YES;
    if ([panel runModal] != NSModalResponseOK) return 0;
    const char *path = panel.URL.fileSystemRepresentation;
    size_t n = path ? strlen(path) : 0;
    if (n == 0 || n > cap) return 0;
    memcpy(out, path, n);
    return (int32_t)n;
}

// Long side of the biggest screen in pixels.
int32_t apheresis_screen_edge(void) {
    CGFloat edge = 0;
    for (NSScreen *screen in NSScreen.screens) {
        NSSize size = [screen convertRectToBacking:screen.frame].size;
        edge = fmax(edge, fmax(size.width, size.height));
    }
    return (int32_t)edge;
}

// 1 for Spanish, 2 for any other language.
int32_t apheresis_system_language(void) { return [NSLocale.preferredLanguages.firstObject hasPrefix:@"es"] ? 1 : 2; }

// Only Windows can draw with the processor.
void apheresis_draw_on_processor(void) {}
void apheresis_ask_window_frame(void) {}

// 1 when the user prefers light windows, and 2 more when they ask for more contrast.
int32_t apheresis_system_look(void) {
    bool dark = [[NSUserDefaults.standardUserDefaults stringForKey:@"AppleInterfaceStyle"] isEqualToString:@"Dark"];
    return (dark ? 0 : 1) | (NSWorkspace.sharedWorkspace.accessibilityDisplayShouldIncreaseContrast ? 2 : 0);
}

// The accent colour of the user as 0xRRGGBB.
int32_t apheresis_mac_accent(int32_t light) {
    __block NSColor *color = nil;
    [[NSAppearance appearanceNamed:light ? NSAppearanceNameAqua : NSAppearanceNameDarkAqua] performAsCurrentDrawingAppearance:^{
        color = [NSColor.controlAccentColor colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    }];
    if (!color) return 0;
    int32_t r = (int32_t)lround(color.redComponent * 255), g = (int32_t)lround(color.greenComponent * 255);
    return r << 16 | g << 8 | (int32_t)lround(color.blueComponent * 255);
}

// macOS slows down a program whose window nobody sees. Not while it works on the photos.
void apheresis_mac_working(int32_t on) {
    static id<NSObject> activity;
    if (on && !activity) {
        NSActivityOptions options = NSActivityUserInitiatedAllowingIdleSystemSleep;
        activity = [NSProcessInfo.processInfo beginActivityWithOptions:options reason:@"Reading photos"];
    } else if (!on && activity) {
        [NSProcessInfo.processInfo endActivity:activity];
        activity = nil;
    }
}
