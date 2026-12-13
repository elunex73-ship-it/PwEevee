#import "Core/SGCore.h"
#import "Redesigned/Kit/SGRKit.h"
#import "Shared/Player/SpeedPitch.h"
#import "Player.h"

static char kGlassKey, kCloseKey, kMoreKey;

static void glassInside(UIViewController *unit, NSArray<NSString *> *identifiers, const void **findKeys) {
    UIView *host = unit.viewIfLoaded;
    if (!host) return;
    NSUInteger found = 0;
    for (NSUInteger i = 0; i < identifiers.count; i++) {
        UIView *button = SGRFindByIdentifier(host, identifiers[i], findKeys[i]);
        if (!button) {
            static NSMutableSet<NSString *> *missing;
            if (!missing) missing = [NSMutableSet set];
            if (![missing containsObject:identifiers[i]]) {
                [missing addObject:identifiers[i]];
                SGLog(@"redesign player: %@ not found in %@, left as Spotify's", identifiers[i], NSStringFromClass(host.class));
            }
            continue;
        }
        // The glyph's own material is what read as a flat gray disc: it sat over the glass. The glass
        // now sits over it, just under the glyph, so the circle is one piece of glass and the cover
        // behind it shows through. The size and the glyph stay as they were.
        SGRGlassCapsuleInside(button, &kGlassKey, CGSizeMake(SGRGlassCircleSize, SGRGlassCircleSize), YES);
        UIView *glass = objc_getAssociatedObject(button, &kGlassKey);
        UIView *glyph = nil;
        for (UIView *sub in button.subviews) {
            if (sub == glass || sub.hidden) continue;
            NSString *name = NSStringFromClass(sub.class);
            if ([sub isKindOfClass:UIImageView.class] || [name containsString:@"Icon"] || [name containsString:@"Glyph"]) glyph = sub;
        }
        if (glyph && glass.superview == button) [button insertSubview:glass belowSubview:glyph];
        if ([identifiers[i] isEqualToString:@"Context menu"]) {
            SGPlayerMenuWatchMoreButton(button);
            SGRPlayerMenuWatchMoreButton(button);
        }
        found++;
    }

    static NSMutableSet<NSString *> *logged;
    if (!logged) logged = [NSMutableSet set];
    NSString *unitName = NSStringFromClass(unit.class);
    if (![logged containsObject:unitName]) {
        [logged addObject:unitName];
        SGLog(@"redesign player: glass inside %lu of %lu buttons in %@", (unsigned long)found, (unsigned long)identifiers.count, unitName);
    }
}


// The context line ("Playing from …") is left plain under the header's two buttons. It used to sit on a
// glass pill of its own; over a flat fill the blur showed only the pill's outline behind the text, which
// read as a stray button, so the label is Spotify's again.
static void styleHeader(UIViewController *unit) {
    static const void *keys[] = {&kCloseKey, &kMoreKey};
    glassInside(unit, @[@"now-playing-minimize-button", @"Context menu"], keys);
}

%hook _TtC20NowPlaying_ModesImpl18HeaderElementsUnit
- (void)viewDidLayoutSubviews {
    %orig;
    styleHeader((UIViewController *)self);
}
%end

// Spotify DJ has its own header unit, with the same close and context buttons. It used to keep the stock
// flat buttons while normal playback had the glass ones; style it through the same identifiers. This unit
// never implements viewDidLayoutSubviews, so its view is watched instead.
%hook _TtC19Endless_DJMusicImpl35DJMHeaderElementsUnitViewController
- (void)viewDidLoad {
    %orig;
    UIViewController *unit = (UIViewController *)self;
    UIView *host = unit.viewIfLoaded;
    if (!host) return;
    __weak UIViewController *weakUnit = unit;
    SGRObserveLayout(host, ^(UIView *view) {
        UIViewController *strongUnit = weakUnit;
        if (strongUnit && strongUnit.viewIfLoaded == view) styleHeader(strongUnit);
    });
    dispatch_async(dispatch_get_main_queue(), ^{ if (weakUnit) styleHeader(weakUnit); });
}
- (void)traitCollectionDidChange:(UITraitCollection *)previous {
    %orig;
    styleHeader((UIViewController *)self);
}
%end

%ctor {
    if (!SGRedesignedUI()) return;
    %init;
    SGRequireClasses(@[@"_TtC20NowPlaying_ModesImpl18HeaderElementsUnit",
                       @"_TtC19Endless_DJMusicImpl35DJMHeaderElementsUnitViewController"]);
}
