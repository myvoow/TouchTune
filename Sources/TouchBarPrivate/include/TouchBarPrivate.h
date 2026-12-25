// Private Touch Bar functions. A macOS update can remove them: call TBPAvailable() first.
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

BOOL TBPAvailable(void);
/// Adds an item to the Control Strip, next to volume and brightness.
void TBPAddToControlStrip(NSTouchBarItem *item);
void TBPRemoveFromControlStrip(NSTouchBarItem *item);
/// Shows a bar over the current app's one. The Control Strip stays visible.
void TBPPresent(NSTouchBar *bar, NSTouchBarItemIdentifier trayIdentifier);
void TBPDismiss(NSTouchBar *bar);

NS_ASSUME_NONNULL_END
