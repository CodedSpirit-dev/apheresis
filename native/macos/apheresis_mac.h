// Shared by the files of this folder.
#pragma once
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>

// The window of a handle of the ui package.
extern void *blood_mac_nswindow(uint64_t host);

// Menus, the toolbar and the lists come from Blood as text: one line per entry, its parts separated
// by tabs. See `src/ui/native/model.blood`, which writes them.
//   menu  <role> <symbol> <title>
//   item  <number> <flags> <key> <role> <symbol> <title>
//   line
//   end
enum { ITEM_ENABLED = 1, ITEM_CHECKED = 2, ITEM_PROMINENT = 4 };

@interface MacEntry : NSObject
@property(nonatomic) NSInteger number;
@property(nonatomic) NSInteger flags;
@property(nonatomic, copy) NSString *kind, *key, *role, *symbol, *title;
@end

NSArray<MacEntry *> *mac_entries(const uint8_t *text, uint64_t len);

// Fills a menu from entries[at...]; returns the position after its end.
NSUInteger mac_fill_menu(NSMenu *menu, NSArray<MacEntry *> *entries, NSUInteger at);

// Keeps the number of a chosen entry until Blood asks for it.
@interface MacChooser : NSObject
+ (MacChooser *)shared;
- (void)choose:(id)sender;
- (void)chooseNumber:(NSInteger)number;
@end
