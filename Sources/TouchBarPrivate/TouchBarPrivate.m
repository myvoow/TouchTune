#import "TouchBarPrivate.h"
#import <dlfcn.h>

@interface NSTouchBar (Private)
+ (void)presentSystemModalTouchBar:(NSTouchBar *)bar systemTrayItemIdentifier:(NSTouchBarItemIdentifier)identifier;
+ (void)dismissSystemModalTouchBar:(NSTouchBar *)bar;
@end

@interface NSTouchBarItem (Private)
+ (void)addSystemTrayItem:(NSTouchBarItem *)item;
+ (void)removeSystemTrayItem:(NSTouchBarItem *)item;
@end

static void (*SetPresence)(NSTouchBarItemIdentifier, BOOL);
static void (*ShowsCloseBox)(BOOL);

static void Load(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        void *dfr = dlopen("/System/Library/PrivateFrameworks/DFRFoundation.framework/DFRFoundation", RTLD_NOW);
        if (!dfr) return;
        SetPresence = dlsym(dfr, "DFRElementSetControlStripPresenceForIdentifier");
        ShowsCloseBox = dlsym(dfr, "DFRSystemModalShowsCloseBoxWhenFrontMost");
    });
}

BOOL TBPAvailable(void) {
    Load();
    return SetPresence && ShowsCloseBox
        && [NSTouchBar respondsToSelector:@selector(presentSystemModalTouchBar:systemTrayItemIdentifier:)]
        && [NSTouchBar respondsToSelector:@selector(dismissSystemModalTouchBar:)]
        && [NSTouchBarItem respondsToSelector:@selector(addSystemTrayItem:)]
        && [NSTouchBarItem respondsToSelector:@selector(removeSystemTrayItem:)];
}

void TBPAddToControlStrip(NSTouchBarItem *item) {
    ShowsCloseBox(YES);
    [NSTouchBarItem addSystemTrayItem:item];
    SetPresence(item.identifier, YES);
}

void TBPRemoveFromControlStrip(NSTouchBarItem *item) {
    SetPresence(item.identifier, NO);
    [NSTouchBarItem removeSystemTrayItem:item];
}

void TBPPresent(NSTouchBar *bar, NSTouchBarItemIdentifier trayIdentifier) {
    [NSTouchBar presentSystemModalTouchBar:bar systemTrayItemIdentifier:trayIdentifier];
}

void TBPDismiss(NSTouchBar *bar) {
    [NSTouchBar dismissSystemModalTouchBar:bar];
}
