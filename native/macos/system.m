// The data that only the system knows or asks for: the folder dialog, the size of the screens, the language and the
// accent color of the user.
#import "apheresis_mac.h"

// Writes the path of the folder that the user selects, in UTF-8. Returns its length, or 0 if the user cancels.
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

// The long side of the largest screen in pixels.
int32_t apheresis_screen_edge(void) {
    CGFloat edge = 0;
    for (NSScreen *screen in NSScreen.screens) {
        NSSize size = [screen convertRectToBacking:screen.frame].size;
        edge = fmax(edge, fmax(size.width, size.height));
    }
    return (int32_t)edge;
}

// Returns 1 for Spanish and 2 for all other languages.
int32_t apheresis_system_language(void) { return [NSLocale.preferredLanguages.firstObject hasPrefix:@"es"] ? 1 : 2; }

// Only Windows can draw with the processor.
void apheresis_draw_on_processor(void) {}
void apheresis_ask_window_frame(void) {}

// Returns 1 if the user prefers light windows, and adds 2 if the user asks for more contrast.
int32_t apheresis_system_look(void) {
    bool dark = [[NSUserDefaults.standardUserDefaults stringForKey:@"AppleInterfaceStyle"] isEqualToString:@"Dark"];
    return (dark ? 0 : 1) | (NSWorkspace.sharedWorkspace.accessibilityDisplayShouldIncreaseContrast ? 2 : 0);
}

// The accent color of the user as 0xRRGGBB.
int32_t apheresis_mac_accent(int32_t light) {
    __block NSColor *color = nil;
    [[NSAppearance appearanceNamed:light ? NSAppearanceNameAqua : NSAppearanceNameDarkAqua] performAsCurrentDrawingAppearance:^{
        color = [NSColor.controlAccentColor colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    }];
    if (!color) return 0;
    int32_t r = (int32_t)lround(color.redComponent * 255), g = (int32_t)lround(color.greenComponent * 255);
    return r << 16 | g << 8 | (int32_t)lround(color.blueComponent * 255);
}

// macOS makes a program slow if its window is not visible. This function prevents that while the program processes the
// photos.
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
