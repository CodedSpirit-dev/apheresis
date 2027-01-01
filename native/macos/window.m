// The parts around the image that Blood draws: the sidebar of the system, the toolbar and the title.
#import "apheresis_mac.h"

@interface MacToolbar : NSObject <NSToolbarDelegate>
@property(nonatomic, strong) NSToolbar *toolbar;
@property(nonatomic, strong) NSArray<MacEntry *> *entries;
@property(nonatomic, strong) NSArray<NSString *> *names;
@end

static NSSplitViewController *split;
static MacToolbar *tools;
// The color of the primary button of the toolbar. It is nil for the color of the system.
static NSColor *main_color;

static NSViewController *empty_pane(void) {
    NSViewController *pane = [NSViewController new];
    pane.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 200, 200)];
    return pane;
}

// The sidebar of AppKit is below the view on which Blood draws. That view leaves the area of the sidebar clear.
static void add_sidebar(NSWindow *window) {
    split = [NSSplitViewController new];
    NSSplitViewItem *side = [NSSplitViewItem sidebarWithViewController:empty_pane()];
    side.canCollapse = YES;
    [split addSplitViewItem:side];
    [split addSplitViewItem:[NSSplitViewItem splitViewItemWithViewController:empty_pane()]];
    NSView *root = window.contentView, *drawing = nil;
    for (NSView *view in root.subviews) if ([view.layer isKindOfClass:CAMetalLayer.class] && !drawing) drawing = view;
    split.view.frame = root.bounds;
    split.view.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [root addSubview:split.view positioned:NSWindowBelow relativeTo:drawing];
    // The glass of the sidebar gets its color from the view below it. Without this view it is black.
    NSBox *under = [[NSBox alloc] initWithFrame:root.bounds];
    under.boxType = NSBoxCustom;
    under.borderWidth = 0;
    under.fillColor = NSColor.windowBackgroundColor;
    under.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [root addSubview:under positioned:NSWindowBelow relativeTo:split.view];
}

static NSUInteger entry_end(NSArray<MacEntry *> *entries, NSUInteger at) {
    NSUInteger depth = 1;
    while (at < entries.count && depth > 0) {
        NSString *kind = entries[at++].kind;
        if ([kind isEqualToString:@"menu"]) depth++;
        if ([kind isEqualToString:@"end"]) depth--;
    }
    return at;
}

@implementation MacToolbar
- (NSArray<NSString *> *)toolbarAllowedItemIdentifiers:(NSToolbar *)toolbar { (void)toolbar; return self.names; }
- (NSArray<NSString *> *)toolbarDefaultItemIdentifiers:(NSToolbar *)toolbar { (void)toolbar; return self.names; }

- (NSToolbarItem *)toolbar:(NSToolbar *)toolbar itemForItemIdentifier:(NSString *)name willBeInsertedIntoToolbar:(BOOL)in_bar {
    (void)toolbar; (void)in_bar;
    for (MacEntry *entry in self.entries) {
        if (![entry.role isEqualToString:name]) continue;
        bool opens = [entry.kind isEqualToString:@"menu"];
        NSToolbarItem *item = opens ? [[NSMenuToolbarItem alloc] initWithItemIdentifier:name]
                                    : [[NSToolbarItem alloc] initWithItemIdentifier:name];
        item.bordered = YES;
        item.autovalidates = NO;
        if (!opens) { item.target = self; item.action = @selector(press:); }
        if ([name isEqualToString:@"back"]) item.navigational = YES;
        return item;
    }
    return nil;
}

- (void)press:(NSToolbarItem *)item { [MacChooser.shared chooseNumber:item.tag]; }

- (NSToolbarItem *)item:(NSString *)name {
    for (NSToolbarItem *item in self.toolbar.items) if ([item.itemIdentifier isEqualToString:name]) return item;
    return nil;
}

// The name of each entry of the toolbar is its role.
- (void)show:(NSArray<MacEntry *> *)entries {
    NSMutableArray<NSString *> *names = [NSMutableArray array];
    for (NSUInteger at = 0; at < entries.count;) {
        MacEntry *entry = entries[at++];
        if ([entry.kind isEqualToString:@"line"]) [names addObject:NSToolbarSpaceItemIdentifier];
        else if ([entry.role isEqualToString:@"separator"]) [names addObject:NSToolbarSidebarTrackingSeparatorItemIdentifier];
        else if ([entry.role isEqualToString:@"flexible"]) [names addObject:NSToolbarFlexibleSpaceItemIdentifier];
        else [names addObject:entry.role];
        if ([entry.kind isEqualToString:@"menu"]) at = entry_end(entries, at);
    }
    self.entries = entries;
    if (![names isEqualToArray:self.names]) {
        self.names = names;
        while (self.toolbar.items.count > 0) [self.toolbar removeItemAtIndex:0];
        for (NSUInteger i = 0; i < names.count; i++) [self.toolbar insertItemWithItemIdentifier:names[i] atIndex:(NSInteger)i];
    }
    for (NSUInteger at = 0; at < entries.count;) {
        MacEntry *entry = entries[at++];
        NSToolbarItem *item = [self item:entry.role];
        [self update:item with:entry];
        if (![entry.kind isEqualToString:@"menu"]) continue;
        if ([item isKindOfClass:NSMenuToolbarItem.class]) {
            NSMenu *menu = [[NSMenu alloc] initWithTitle:entry.title];
            (void)mac_fill_menu(menu, entries, at);
            ((NSMenuToolbarItem *)item).menu = menu;
        }
        at = entry_end(entries, at);
    }
}

- (void)update:(NSToolbarItem *)item with:(MacEntry *)entry {
    if (!item || entry.title.length == 0) return;
    bool opens = [entry.kind isEqualToString:@"menu"];
    bool strong = (entry.flags & ITEM_PROMINENT) != 0;
    item.tag = entry.number;
    item.label = item.toolTip = item.paletteLabel = entry.title;
    item.enabled = opens || (entry.flags & ITEM_ENABLED) != 0;
    item.image = entry.symbol.length == 0 ? nil
        : [NSImage imageWithSystemSymbolName:entry.symbol accessibilityDescription:entry.title];
    if (!item.image) item.title = entry.title;
    if (@available(macOS 26.0, *)) {
        item.style = strong && item.enabled ? NSToolbarItemStyleProminent : NSToolbarItemStylePlain;
        item.backgroundTintColor = strong && item.enabled ? main_color : nil;
    }
}
@end

// The system draws its parts light or dark, and with the color that the user selected in this program.
void apheresis_window_look(int32_t light, int32_t strong, int32_t accent) {
    NSAppearanceName name = light ? NSAppearanceNameAqua : NSAppearanceNameDarkAqua;
    if (strong) name = light ? NSAppearanceNameAccessibilityHighContrastAqua : NSAppearanceNameAccessibilityHighContrastDarkAqua;
    NSApp.appearance = [NSAppearance appearanceNamed:name]
        ?: [NSAppearance appearanceNamed:light ? NSAppearanceNameAqua : NSAppearanceNameDarkAqua];
    // The library gives each window its own dark look, which hides the look of the program.
    for (NSWindow *window in NSApp.windows) window.appearance = nil;
    main_color = accent <= 0 ? nil
        : [NSColor colorWithSRGBRed:(accent >> 16 & 255) / 255.0 green:(accent >> 8 & 255) / 255.0 blue:(accent & 255) / 255.0 alpha:1];
    if (tools.entries) [tools show:tools.entries];
}

// Adds the parts that all Mac windows have. Call this function one time, when the window opens.
void apheresis_mac_dress(uint64_t host) {
    NSWindow *window = (__bridge NSWindow *)blood_mac_nswindow(host);
    if (!window || split) return;
    add_sidebar(window);
    tools = [MacToolbar new];
    tools.names = @[];
    tools.toolbar = [[NSToolbar alloc] initWithIdentifier:@"apheresis"];
    tools.toolbar.delegate = tools;
    tools.toolbar.displayMode = NSToolbarDisplayModeIconOnly;
    tools.toolbar.allowsUserCustomization = NO;
    NSRect frame = window.frame;
    window.toolbar = tools.toolbar;
    window.toolbarStyle = NSWindowToolbarStyleUnified;
    window.titleVisibility = NSWindowTitleVisible;
    [window setFrame:frame display:YES];
}

// Sets the toolbar, and a line below the title about the content of the window.
void apheresis_mac_toolbar(uint64_t host, const uint8_t *text, uint64_t len, const uint8_t *about, uint64_t about_len) {
    NSWindow *window = (__bridge NSWindow *)blood_mac_nswindow(host);
    if (!window) return;
    [tools show:mac_entries(text, len)];
    window.subtitle = [[NSString alloc] initWithBytes:about length:about_len encoding:NSUTF8StringEncoding] ?: @"";
}

// The width of the sidebar in points. The value 0 hides the sidebar.
void apheresis_mac_sidebar(float width) {
    NSSplitViewItem *side = split.splitViewItems.firstObject;
    if (!side) return;
    side.collapsed = width <= 0;
    if (width <= 0) return;
    side.minimumThickness = side.maximumThickness = width;
    [split.splitView setPosition:width ofDividerAtIndex:0];
}

// A settings window has a title and one size. Only its close button operates.
void apheresis_mac_settings(uint64_t host) {
    NSWindow *window = (__bridge NSWindow *)blood_mac_nswindow(host);
    if (!window || window.titleVisibility == NSWindowTitleVisible) return;
    window.appearance = nil;
    window.titleVisibility = NSWindowTitleVisible;
    window.styleMask &= ~(NSWindowStyleMaskResizable | NSWindowStyleMaskMiniaturizable);
    window.collectionBehavior = NSWindowCollectionBehaviorFullScreenNone;
}
