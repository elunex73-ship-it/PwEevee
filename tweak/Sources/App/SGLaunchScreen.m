// The app's own launch screen: a dark card, the mark, "Launching Spotify", a bar of blocks that fills
// as the app starts, and a credit under it. It covers Spotify's launch image and its first frames, and
// goes by itself after the bar is full; nothing waits on the app's own loading, so a slow start never
// leaves it up.
#import <QuartzCore/QuartzCore.h>
#import <math.h>
#import "Core/SGCore.h"

static const NSTimeInterval kFill = 2.4;     // the bar crosses once in this long
static const NSTimeInterval kHold = 0.35;    // full, before it goes
static const NSTimeInterval kFade = 0.3;
static const NSInteger kBlocks = 36;
static const CGFloat kCardInset = 10, kCardRadius = 30, kBlockHeight = 7, kBlockGap = 4;

static UIWindow *sg_launchWindow;

static UIColor *litGreen(void) { return [UIColor colorWithRed:0.118 green:0.843 blue:0.376 alpha:1]; }      // #1ED760
static UIColor *dimGreen(void) { return [UIColor colorWithRed:0.051 green:0.216 blue:0.125 alpha:1]; }       // a dark #1ED760

// The mark: a green disc with three round-ended arcs, turned a little the way Spotify's is.
static void drawMark(CGContextRef ctx, CGRect rect) {
    CGContextSaveGState(ctx);
    CGRect square = rect;
    CGFloat side = MIN(square.size.width, square.size.height);
    CGRect circle = CGRectMake(CGRectGetMidX(square) - side / 2, CGRectGetMidY(square) - side / 2, side, side);
    CGContextSetFillColorWithColor(ctx, litGreen().CGColor);
    CGContextFillEllipseInRect(ctx, circle);
    CGContextTranslateCTM(ctx, CGRectGetMidX(circle), CGRectGetMidY(circle));
    CGContextRotateCTM(ctx, -8 * M_PI / 180);
    CGContextSetStrokeColorWithColor(ctx, UIColor.blackColor.CGColor);
    CGContextSetLineCap(ctx, kCGLineCapRound);
    CGContextSetLineWidth(ctx, side * 0.085);
    // Three arcs of widening circles, all centred above the middle, so each one smiles under it.
    static const CGFloat radii[] = {0.285, 0.205, 0.125};
    for (int i = 0; i < 3; i++) {
        CGFloat r = side * radii[i];
        CGContextAddArc(ctx, 0, -side * 0.08, r, 55 * M_PI / 180, 125 * M_PI / 180, 0);
        CGContextStrokePath(ctx);
    }
    CGContextRestoreGState(ctx);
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
        block.backgroundColor = dimGreen();
        block.layer.cornerRadius = 1.5;
        block.layer.cornerCurve = kCACornerCurveContinuous;
        block.layer.shadowColor = litGreen().CGColor;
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
        UIColor *colour = lit ? litGreen() : dimGreen();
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
}

- (void)tick {
    CFTimeInterval elapsed = CACurrentMediaTime() - _started;
    CGFloat t = MIN(1, elapsed / kFill);
    // Ease in and out, so the bar starts and stops softly instead of ticking off the blocks evenly.
    CGFloat eased = t < 0.5 ? 2 * t * t : 1 - pow(-2 * t + 2, 2) / 2;
    _bar.progress = eased;
    if (elapsed >= kFill + kHold && _link) {
        [_link invalidate];
        _link = nil;
        [self leave];
    }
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
    dispatch_async(dispatch_get_main_queue(), ^{
        attemptLaunchScreen(25);
    });
}
