// The app's own launch screen: a dark card, the mark, "Launching Spotify", a bar of blocks that fills
// as the app starts, and a credit under it. The bar follows the app's real start: it creeps toward its
// last stretch while the app loads, and crosses it and goes once Spotify's own screen is up. The clock
// is only the fallback for a start that never shows one.
#import <QuartzCore/QuartzCore.h>
#import <math.h>
#import "Core/SGCore.h"
#import "Shared/Venmoth/Venmoth.h"
#import "SGLaunchMarkImage.h"

static const NSTimeInterval kLeast = 0.8;    // the bar is on screen at least this long, however fast the app is
static const NSTimeInterval kSettle = 0.2;   // the app's screen must stay up this long before the bar crosses
static const NSTimeInterval kCross = 0.3;    // the last stretch takes this long once the screen is up
static const NSTimeInterval kHold = 0.15;    // full, before it goes
static const NSTimeInterval kFade = 0.3;
static const NSTimeInterval kFallback = 7;   // no screen after this long is a start that never shows one
static const CGFloat kWaitingMost = 0.92;    // where the bar waits until the app's screen is up
static const NSInteger kBlocks = 36;
static const CGFloat kCardInset = 10, kCardRadius = 30, kBlockHeight = 7, kBlockGap = 4;

static UIWindow *sg_launchWindow;

// Spotify's own window, or nothing this screen is in.
static UIWindow *mainWindow(void) {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        if (((UIWindowScene *)scene).activationState != UISceneActivationStateForegroundActive) continue;
        for (UIWindow *window in ((UIWindowScene *)scene).windows) {
            if (window == sg_launchWindow || window.hidden || window.alpha < 0.05) continue;
            if (window.windowLevel != UIWindowLevelNormal) continue;
            if (!window.rootViewController.viewIfLoaded.window) continue;
            return window;
        }
    }
    return nil;
}

static NSInteger visibleChildren(UIView *view) {
    NSInteger count = 0;
    for (UIView *child in view.subviews) {
        if (!child.hidden && child.alpha > 0.05 && child.bounds.size.width > 1 && child.bounds.size.height > 1) count++;
    }
    return count;
}

static UIColor *litRed(void) { return [UIColor colorWithRed:0.980 green:0.137 blue:0.231 alpha:1]; }        // #FA233B
static UIColor *dimRed(void) { return [UIColor colorWithRed:0.196 green:0.067 blue:0.098 alpha:1]; }         // a dark #FA233B
static UIColor *pinkRed(void) { return [UIColor colorWithRed:0.984 green:0.361 blue:0.455 alpha:1]; }        // #FB5C74

// Apple Music's mark, the app's own note set into SGLaunchMarkImage.h: the white note on the red to pink
// gradient, in the rounded square the icon wears. The note struck below is only the fallback for a build
// that lost the picture.
static UIImage *markImage(void) {
    static UIImage *image;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSData *data = [[NSData alloc] initWithBase64EncodedString:kSGLaunchMarkPNG options:0];
        image = data ? [UIImage imageWithData:data] : nil;
    });
    return image;
}

static void drawMark(CGContextRef ctx, CGRect rect) {
    CGFloat side = MIN(rect.size.width, rect.size.height);
    CGRect circle = CGRectMake(CGRectGetMidX(rect) - side / 2, CGRectGetMidY(rect) - side / 2, side, side);
    UIImage *image = markImage();
    if (image) {
        [image drawInRect:circle];
        return;
    }
    // The rounded square, red into pink on the diagonal, as the icon has it.
    UIBezierPath *square = [UIBezierPath bezierPathWithRoundedRect:circle cornerRadius:side * 0.2237];
    CGContextSaveGState(ctx);
    [square addClip];
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    NSArray *colours = @[(id)pinkRed().CGColor, (id)litRed().CGColor];
    CGGradientRef gradient = CGGradientCreateWithColors(space, (__bridge CFArrayRef)colours, NULL);
    CGContextDrawLinearGradient(ctx, gradient, CGPointMake(CGRectGetMinX(circle), CGRectGetMinY(circle)),
                                CGPointMake(CGRectGetMaxX(circle), CGRectGetMaxY(circle)), 0);
    CGGradientRelease(gradient);
    CGColorSpaceRelease(space);
    CGContextRestoreGState(ctx);
    // The note: two noteheads, a stem up from each, and the beam that joins the stems. Shares of the
    // square's side, from its top-left corner.
    CGContextSetFillColorWithColor(ctx, UIColor.whiteColor.CGColor);
    CGContextSetStrokeColorWithColor(ctx, UIColor.whiteColor.CGColor);
    CGContextSetLineWidth(ctx, side * 0.055);
    CGContextSetLineCap(ctx, kCGLineCapButt);
    for (int i = 0; i < 2; i++) {
        CGFloat cx = circle.origin.x + (i ? 0.655 : 0.355) * side;
        CGFloat cy = circle.origin.y + (i ? 0.700 : 0.760) * side;
        CGContextFillEllipseInRect(ctx, CGRectMake(cx - side * 0.098, cy - side * 0.072, side * 0.196, side * 0.144));
        CGContextMoveToPoint(ctx, cx + side * 0.083, cy);
        CGContextAddLineToPoint(ctx, cx + side * 0.083, circle.origin.y + 0.250 * side);
        CGContextStrokePath(ctx);
    }
    CGContextMoveToPoint(ctx, circle.origin.x + 0.355 * side, circle.origin.y + 0.300 * side);
    CGContextAddLineToPoint(ctx, circle.origin.x + 0.738 * side, circle.origin.y + 0.230 * side);
    CGContextStrokePath(ctx);
}

@interface SGLaunchMark : UIView
@end

@implementation SGLaunchMark
- (BOOL)isOpaque { return NO; }
- (void)drawRect:(CGRect)rect { drawMark(UIGraphicsGetCurrentContext(), self.bounds); }
@end

@interface SGLaunchBar : UIView
@property (nonatomic) CGFloat progress;   // 0 to 1, the share of the blocks that are lit
- (void)setProgress:(CGFloat)progress;
@end

@implementation SGLaunchBar {
    NSArray<UIView *> *_blocks;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (!(self = [super initWithFrame:frame])) return nil;
    NSMutableArray<UIView *> *blocks = [NSMutableArray arrayWithCapacity:kBlocks];
    for (NSInteger i = 0; i < kBlocks; i++) {
        UIView *block = [UIView new];
        block.backgroundColor = dimRed();
        block.layer.cornerRadius = 1.5;
        block.layer.cornerCurve = kCACornerCurveContinuous;
        block.layer.shadowColor = litRed().CGColor;
        block.layer.shadowOffset = CGSizeZero;
        block.layer.shadowRadius = 7;
        block.layer.shadowOpacity = 0;
        [self addSubview:block];
        [blocks addObject:block];
    }
    _blocks = blocks;
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = self.bounds.size.width;
    CGFloat block = (width - kBlockGap * (kBlocks - 1)) / kBlocks;
    for (NSInteger i = 0; i < _blocks.count; i++) {
        _blocks[i].frame = CGRectMake(i * (block + kBlockGap), (self.bounds.size.height - kBlockHeight) / 2, block, kBlockHeight);
    }
}

- (void)setProgress:(CGFloat)progress {
    _progress = MAX(0, MIN(1, progress));
    // Lit up to the edge, and the last lit block carries the glow, so the bar reads as moving.
    CGFloat edge = _progress * kBlocks;
    NSInteger last = (NSInteger)floor(edge);
    for (NSInteger i = 0; i < _blocks.count; i++) {
        UIView *block = _blocks[i];
        BOOL lit = i < last;
        UIColor *colour = lit ? litRed() : dimRed();
        if (![block.backgroundColor isEqual:colour]) block.backgroundColor = colour;
        BOOL glow = _progress > 0 && _progress < 1 && i == last;
        block.layer.shadowOpacity = glow ? 0.95 : (lit ? 0.35 : 0);
    }
}
@end

@interface SGLaunchScreenView : UIView
- (void)begin;
@end

@implementation SGLaunchScreenView {
    UIView *_card;
    SGLaunchMark *_mark;
    UILabel *_title;
    SGLaunchBar *_bar;
    UILabel *_credit;
    CADisplayLink *_link;
    CFTimeInterval _started;
    // What the app's window looked like when this screen came up, so its own first screen can be told
    // from the launch time one: a different root, or the content it adds once it is drawn.
    __weak UIViewController *_firstRoot;
    NSInteger _firstChildren;
    CFTimeInterval _readySince;
    BOOL _crossing;
    CGFloat _crossFrom;
    CFTimeInterval _crossStarted;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (!(self = [super initWithFrame:frame])) return nil;
    self.backgroundColor = UIColor.blackColor;
    _card = [UIView new];
    _card.backgroundColor = [UIColor colorWithWhite:0.035 alpha:1];
    _card.layer.cornerRadius = kCardRadius;
    _card.layer.cornerCurve = kCACornerCurveContinuous;
    _card.layer.borderWidth = 1;
    _card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.06].CGColor;
    [self addSubview:_card];

    _mark = [SGLaunchMark new];
    _mark.backgroundColor = UIColor.clearColor;
    [_card addSubview:_mark];

    _title = [UILabel new];
    _title.text = @"Launching Spotify";
    _title.textColor = UIColor.whiteColor;
    _title.font = [UIFont systemFontOfSize:31 weight:UIFontWeightBold];
    _title.textAlignment = NSTextAlignmentCenter;
    _title.adjustsFontSizeToFitWidth = YES;
    _title.minimumScaleFactor = 0.6;
    [_card addSubview:_title];

    _bar = [SGLaunchBar new];
    _bar.backgroundColor = UIColor.clearColor;
    [_card addSubview:_bar];

    _credit = [UILabel new];
    _credit.text = @"custom tweaks by Venmoth";
    _credit.textColor = [UIColor colorWithWhite:1 alpha:0.55];
    _credit.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    _credit.textAlignment = NSTextAlignmentCenter;
    [_card addSubview:_credit];
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _card.frame = CGRectInset(self.bounds, kCardInset, kCardInset);
    CGFloat width = _card.bounds.size.width, height = _card.bounds.size.height;
    CGFloat side = MIN(MAX(width * 0.24, 84), 156);
    CGFloat top = height * 0.27;
    _mark.frame = CGRectMake((width - side) / 2, top, side, side);
    CGFloat titleY = top + side + height * 0.09;
    _title.frame = CGRectMake(28, titleY, width - 56, 42);
    CGFloat barWidth = MIN(width - 96, 430);
    _bar.frame = CGRectMake((width - barWidth) / 2, CGRectGetMaxY(_title.frame) + height * 0.07, barWidth, kBlockHeight + 12);
    _credit.frame = CGRectMake(24, CGRectGetMaxY(_bar.frame) + height * 0.035, width - 48, 20);
}

- (void)begin {
    _started = CACurrentMediaTime();
    _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)];
    [_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    _bar.progress = 0;
    UIWindow *window = mainWindow();
    _firstRoot = window.rootViewController;
    _firstChildren = window ? visibleChildren(window.rootViewController.viewIfLoaded) : 0;
}

// YES once Spotify's own screen is the one on show: the window's root is no longer the one that was
// there when this screen came up, or it has drawn the content it had not drawn then.
- (BOOL)appScreenUp {
    UIWindow *window = mainWindow();
    UIViewController *root = window.rootViewController;
    UIView *view = root.viewIfLoaded;
    if (!view) return NO;
    if (!_firstRoot) {
        // The app's window came after this screen: what it starts with is the state to compare with,
        // not the change itself, or the bar would cross the moment the window appeared.
        _firstRoot = root;
        _firstChildren = visibleChildren(view);
        return NO;
    }
    if (root != _firstRoot) return YES;
    return visibleChildren(view) >= _firstChildren + 2;
}

- (void)tick {
    CFTimeInterval now = CACurrentMediaTime();
    CFTimeInterval elapsed = now - _started;
    if (!_crossing) {
        if ([self appScreenUp]) {
            if (_readySince == 0) _readySince = now;
        } else {
            _readySince = 0;
        }
        BOOL ready = _readySince > 0 && now - _readySince >= kSettle && elapsed >= kLeast;
        // The clock is the fallback only: a start that never shows a screen still lets the bar go.
        BOOL late = elapsed >= kFallback;
        if (ready || late) {
            _crossing = YES;
            _crossFrom = _bar.progress;
            _crossStarted = now;
            SGLog(@"launch screen: %@ after %.2fs, bar at %.0f%%", ready ? @"the app's screen is up" : @"fallback, no screen", elapsed, _bar.progress * 100);
        }
    }
    if (_crossing) {
        CGFloat t = MIN(1, (now - _crossStarted) / kCross);
        _bar.progress = _crossFrom + (1 - _crossFrom) * t;
        if (now - _crossStarted >= kCross + kHold && _link) {
            [_link invalidate];
            _link = nil;
            [self leave];
        }
        return;
    }
    // While the app starts, the bar creeps toward its last stretch and waits there, so it moves with a
    // slow start and does not finish before the screen does.
    _bar.progress = kWaitingMost * (1 - exp(-elapsed / 1.3));
}

- (void)leave {
    __weak SGLaunchScreenView *weakSelf = self;
    __weak UIWindow *window = self.window;
    NSTimeInterval shown = CACurrentMediaTime() - _started;
    [UIView animateWithDuration:kFade animations:^{
        weakSelf.alpha = 0;
    } completion:^(BOOL finished) {
        weakSelf.hidden = YES;
        window.hidden = YES;
        if (sg_launchWindow == window) sg_launchWindow = nil;
        SGLog(@"launch screen: gone after %.1fs", shown);
    }];
}
@end

static void showLaunchScreen(void) {
    if (sg_launchWindow) return;
    UIWindowScene *scene = nil;
    for (UIScene *candidate in UIApplication.sharedApplication.connectedScenes) {
        if (![candidate isKindOfClass:UIWindowScene.class]) continue;
        if (candidate.activationState == UISceneActivationStateForegroundInactive ||
            candidate.activationState == UISceneActivationStateForegroundActive) {
            scene = (UIWindowScene *)candidate;
            break;
        }
        if (!scene) scene = (UIWindowScene *)candidate;
    }
    if (!scene) return;
    UIWindow *window = [[UIWindow alloc] initWithWindowScene:scene];
    window.windowLevel = UIWindowLevelAlert + 10;
    window.backgroundColor = UIColor.blackColor;
    UIViewController *root = [UIViewController new];
    SGLaunchScreenView *view = [[SGLaunchScreenView alloc] initWithFrame:window.bounds];
    view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    root.view = view;
    window.rootViewController = root;
    window.hidden = NO;
    sg_launchWindow = window;
    SGLog(@"launch screen: up on %@", NSStringFromClass(scene.class));
    // A turn of the run loop later, so the scene has its size and the bar has something to draw in.
    dispatch_async(dispatch_get_main_queue(), ^{ [view begin]; });
}

// The scene can exist after the tweak is first asked, and the launch screen belongs under nothing else,
// so it is tried a few times before the app is left alone.
static void attemptLaunchScreen(NSInteger tries) {
    if (sg_launchWindow || UIApplication.sharedApplication.applicationState == UIApplicationStateBackground) return;
    showLaunchScreen();
    if (sg_launchWindow) return;
    if (tries <= 0) return;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.08 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        attemptLaunchScreen(tries - 1);
    });
}

__attribute__((constructor)) static void sg_launchScreenEntry(void) {
    // "ven's setting › Custom loading screen": off, Spotify's own launch image stays.
    if (!SGEnabled(SGKeyVenmothLaunchScreen)) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        attemptLaunchScreen(25);
    });
}
