// The menu bar and the menus that open over the window.
#import "apheresis_mac.h"

@implementation MacEntry
@end

static NSString *part(NSArray<NSString *> *parts, NSUInteger at) { return at < parts.count ? parts[at] : @""; }

NSArray<MacEntry *> *mac_entries(const uint8_t *text, uint64_t len) {
    NSString *all = [[NSString alloc] initWithBytes:text length:len encoding:NSUTF8StringEncoding] ?: @"";
    NSMutableArray<MacEntry *> *out = [NSMutableArray array];
    for (NSString *line in [all componentsSeparatedByString:@"\n"]) {
        NSArray<NSString *> *parts = [line componentsSeparatedByString:@"\t"];
        MacEntry *entry = [MacEntry new];
        entry.kind = part(parts, 0);
        if ([entry.kind isEqualToString:@"menu"]) {
            entry.role = part(parts, 1);
            entry.symbol = part(parts, 2);
            entry.title = part(parts, 3);
        } else if ([entry.kind isEqualToString:@"item"]) {
            entry.number = part(parts, 1).integerValue;
            entry.flags = part(parts, 2).integerValue;
            entry.key = part(parts, 3);
            entry.role = part(parts, 4);
            entry.symbol = part(parts, 5);
            entry.title = part(parts, 6);
        }
        if (entry.kind.length > 0) [out addObject:entry];
    }
    return out;
}

static NSMutableArray<NSNumber *> *chosen;

@implementation MacChooser
+ (MacChooser *)shared {
    static MacChooser *one;
    if (!one) one = [MacChooser new];
    return one;
}
- (void)choose:(id)sender { [self chooseNumber:[sender tag]]; }
- (void)openHelp:(id)sender {
    (void)sender;
    [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"https://github.com/CodedSpirit-dev/apheresis#readme"]];
}
- (void)chooseNumber:(NSInteger)number {
    if (!chosen) chosen = [NSMutableArray array];
    [chosen addObject:@(number)];
}
@end

static NSInteger mac_chosen_count(void) { return (NSInteger)chosen.count; }

// The number of the next entry that the user selected. It is 0 if there is no entry.
int32_t apheresis_mac_chosen(void) {
    if (chosen.count == 0) return 0;
    NSInteger number = chosen.firstObject.integerValue;
    [chosen removeObjectAtIndex:0];
    return (int32_t)number;
}

// The actions of the system, with the names that the Blood code gives them.
static SEL system_action(NSString *role) {
    static NSDictionary<NSString *, NSString *> *actions;
    if (!actions) actions = @{
        @"about": @"orderFrontStandardAboutPanel:", @"hide": @"hide:", @"hide-others": @"hideOtherApplications:",
        @"show-all": @"unhideAllApplications:", @"undo": @"undo:", @"redo": @"redo:", @"cut": @"cut:", @"copy": @"copy:",
        @"paste": @"paste:", @"select-all": @"selectAll:", @"full-screen": @"toggleFullScreen:",
        @"minimize": @"performMiniaturize:", @"zoom": @"performZoom:", @"front": @"arrangeInFront:", @"close": @"performClose:",
    };
    NSString *name = actions[role];
    return name ? NSSelectorFromString(name) : NULL;
}

// The text of a key is the same as in the menus: its modifiers and then the character, as in "⇧⌘Z".
static void set_key(NSMenuItem *item, NSString *key) {
    if (key.length == 0) return;
    NSEventModifierFlags mods = 0;
    NSUInteger at = 0;
    for (; at + 1 < key.length; at++) {
        unichar c = [key characterAtIndex:at];
        if (c == u'⌘') mods |= NSEventModifierFlagCommand;
        else if (c == u'⇧') mods |= NSEventModifierFlagShift;
        else if (c == u'⌥') mods |= NSEventModifierFlagOption;
        else if (c == u'⌃') mods |= NSEventModifierFlagControl;
        else break;
    }
    item.keyEquivalent = [key substringFromIndex:at].lowercaseString;
    item.keyEquivalentModifierMask = mods;
}

static NSImage *symbol(NSString *name) {
    return name.length > 0 ? [NSImage imageWithSystemSymbolName:name accessibilityDescription:nil] : nil;
}

static NSMenuItem *menu_item(MacEntry *entry) {
    SEL action = system_action(entry.role);
    NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:entry.title action:action ?: @selector(choose:) keyEquivalent:@""];
    if (!action) item.target = [MacChooser shared];
    if ([entry.role isEqualToString:@"help-page"]) item.action = @selector(openHelp:);
    item.tag = entry.number;
    item.enabled = (entry.flags & ITEM_ENABLED) != 0;
    item.state = (entry.flags & ITEM_CHECKED) ? NSControlStateValueOn : NSControlStateValueOff;
    item.image = symbol(entry.symbol);
    set_key(item, entry.key);
    return item;
}

NSUInteger mac_fill_menu(NSMenu *menu, NSArray<MacEntry *> *entries, NSUInteger at) {
    menu.autoenablesItems = NO;
    while (at < entries.count) {
        MacEntry *entry = entries[at++];
        if ([entry.kind isEqualToString:@"end"]) break;
        if ([entry.kind isEqualToString:@"line"]) {
            [menu addItem:[NSMenuItem separatorItem]];
        } else if ([entry.kind isEqualToString:@"menu"]) {
            NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:entry.title action:NULL keyEquivalent:@""];
            item.image = symbol(entry.symbol);
            item.submenu = [[NSMenu alloc] initWithTitle:entry.title];
            at = mac_fill_menu(item.submenu, entries, at);
            [menu addItem:item];
            if ([entry.role isEqualToString:@"services"]) NSApp.servicesMenu = item.submenu;
        } else if ([entry.role isEqualToString:@"heading"]) {
            [menu addItem:[NSMenuItem sectionHeaderWithTitle:entry.title]];
        } else {
            [menu addItem:menu_item(entry)];
        }
    }
    return at;
}

// The ui package made the Edit menu and the Close item, and it reads their keys. Thus this code does not replace them.
static NSMenu *edit_menu(void) {
    static NSMenu *edit;
    if (edit) return edit;
    for (NSMenuItem *top in NSApp.mainMenu.itemArray)
        for (NSMenuItem *item in top.submenu.itemArray)
            if (item.action == @selector(selectAll:)) edit = top.submenu;
    return edit;
}

static NSMenuItem *close_item(void) {
    static NSMenuItem *close;
    if (close) return close;
    for (NSMenuItem *item in NSApp.windowsMenu.itemArray)
        if (item.action == @selector(performClose:)) close = item;
    return close;
}

// Replaces the full menu bar.
void apheresis_mac_menu_bar(const uint8_t *text, uint64_t len) {
    NSArray<MacEntry *> *entries = mac_entries(text, len);
    NSMenu *edit = edit_menu(), *bar = NSApp.mainMenu;
    NSMenuItem *close = close_item();
    [close.menu removeItem:close];
    for (NSMenuItem *top in bar.itemArray) top.submenu = nil;
    [bar removeAllItems];
    for (NSUInteger at = 0; at < entries.count;) {
        MacEntry *entry = entries[at++];
        if (![entry.kind isEqualToString:@"menu"]) continue;
        bool is_edit = [entry.role isEqualToString:@"edit"] && edit != nil;
        NSMenu *menu = is_edit ? edit : [[NSMenu alloc] initWithTitle:entry.title];
        if (is_edit) { [menu removeAllItems]; menu.title = entry.title; }
        at = mac_fill_menu(menu, entries, at);
        NSMenuItem *top = [[NSMenuItem alloc] initWithTitle:entry.title action:NULL keyEquivalent:@""];
        top.submenu = menu;
        [bar addItem:top];
        for (NSUInteger i = 0; close && i < menu.itemArray.count; i++) {
            NSMenuItem *ours = menu.itemArray[i];
            if (ours.action != @selector(performClose:)) continue;
            close.title = ours.title;
            [menu removeItemAtIndex:(NSInteger)i];
            [menu insertItem:close atIndex:(NSInteger)i];
        }
        if ([entry.role isEqualToString:@"window"]) NSApp.windowsMenu = menu;
        if ([entry.role isEqualToString:@"help"]) NSApp.helpMenu = menu;
    }
}

// A menu takes the release of the button that opened it, but the window waits for that release.
static void release_button(NSWindow *window, bool right) {
    NSEvent *up = [NSEvent mouseEventWithType:right ? NSEventTypeRightMouseUp : NSEventTypeLeftMouseUp
                                     location:window.mouseLocationOutsideOfEventStream modifierFlags:0
                                    timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:window.windowNumber
                                      context:nil eventNumber:0 clickCount:1 pressure:0];
    [NSApp postEvent:up atStart:NO];
}

// Opens a menu over a control of the window and waits for it. The rectangle is the control, measured from the top of
// the window. Without a width, it is a contextual menu, which opens at the pointer.
// Returns the number of the selected entry. It adds 1 << 30 if the user holds the Command key. Returns 0 if there is no
// selection.
int32_t apheresis_mac_pop_up(uint64_t host, const uint8_t *text, uint64_t len, float x, float y, float w, float h) {
    NSWindow *window = (__bridge NSWindow *)blood_mac_nswindow(host);
    if (!window) return 0;
    NSMenu *menu = [[NSMenu alloc] initWithTitle:@""];
    (void)mac_fill_menu(menu, mac_entries(text, len), 0);
    menu.minimumWidth = w;
    bool contextual = w <= 0;
    NSMenuItem *now = nil;
    for (NSMenuItem *item in menu.itemArray) if (!now && item.state == NSControlStateValueOn) now = item;
    NSView *root = window.contentView;
    CGFloat top = root.isFlipped ? y : root.bounds.size.height - y;
    // The selected entry is over the control, as in the pop-up buttons of the system.
    NSPoint at = contextual ? window.mouseLocationOutsideOfEventStream : NSMakePoint(x - 14, now ? top : top - h);
    NSInteger before = mac_chosen_count();
    [menu popUpMenuPositioningItem:contextual ? nil : now atLocation:at inView:root];
    release_button(window, contextual);
    if (mac_chosen_count() == before) return 0;
    bool more = (NSEvent.modifierFlags & NSEventModifierFlagCommand) != 0;
    int32_t number = apheresis_mac_chosen();
    return more ? number | 1 << 30 : number;
}
