#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreText/CoreText.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>

#pragma mark - Configuration Manager

static NSString * const kTetSuite = @"com.tet2027.fbmod.prefs";

@interface TetConfig : NSObject
+ (NSUserDefaults *)prefs;
+ (UIColor *)colorFromHex:(NSString *)hex fallback:(UIColor *)fallback;
+ (UIColor *)tetRedColor;
+ (UIColor *)peachPinkColor;
+ (UIColor *)glassTintColor;
+ (CGFloat)glassAlpha;
+ (NSString *)customTitle;
+ (BOOL)enablePetals;
+ (BOOL)enableGoatRefresh;
+ (NSMutableSet<NSNumber *> *)hiddenTabIndices;
+ (NSInteger)fontPreset;
+ (NSString *)customFontURL;
+ (NSString *)customFontName;
+ (BOOL)enableVerifiedBadge;
+ (NSString *)verifiedTargetName;
+ (BOOL)enableIntroVideo;
+ (NSString *)introVideoURL;
+ (CGFloat)introVideoDuration;
+ (void)registerDefaults;
@end

@implementation TetConfig

+ (NSUserDefaults *)prefs {
    static NSUserDefaults *defaults = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        defaults = [[NSUserDefaults alloc] initWithSuiteName:kTetSuite] ?: [NSUserDefaults standardUserDefaults];
    });
    return defaults;
}

+ (void)registerDefaults {
    [[self prefs] registerDefaults:@{
        @"tetRedHex": @"#D32F2F",
        @"peachPinkHex": @"#F48FB1",
        @"glassTintHex": @"#FFCDD2",
        @"glassAlpha": @(0.38),
        @"customTitle": @"Tết Đinh Mùi",
        @"enablePetals": @(YES),
        @"enableGoatRefresh": @(YES),
        @"hiddenTabIndices": @[],
        @"fontPreset": @(0),
        @"customFontURL": @"",
        @"customFontName": @"",
        @"enableVerifiedBadge": @(NO),
        @"verifiedTargetName": @"",
        @"enableIntroVideo": @(NO),
        @"introVideoURL": @"",
        @"introVideoDuration": @(4.0)
    }];
}

+ (UIColor *)colorFromHex:(NSString *)hex fallback:(UIColor *)fallback {
    if (!hex || hex.length == 0) return fallback;
    NSString *clean = [[hex stringByReplacingOccurrencesOfString:@"#" withString:@""]
                       stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (clean.length != 6) return fallback;
    unsigned int rgb = 0;
    [[NSScanner scannerWithString:clean] scanHexInt:&rgb];
    return [UIColor colorWithRed:((rgb >> 16) & 0xFF) / 255.0
                           green:((rgb >> 8) & 0xFF) / 255.0
                            blue:(rgb & 0xFF) / 255.0
                           alpha:1.0];
}

+ (UIColor *)tetRedColor {
    return [self colorFromHex:[[self prefs] stringForKey:@"tetRedHex"]
                     fallback:[UIColor colorWithRed:0.827 green:0.184 blue:0.184 alpha:1.0]];
}

+ (UIColor *)peachPinkColor {
    return [self colorFromHex:[[self prefs] stringForKey:@"peachPinkHex"]
                     fallback:[UIColor colorWithRed:0.957 green:0.561 blue:0.694 alpha:1.0]];
}

+ (UIColor *)glassTintColor {
    return [self colorFromHex:[[self prefs] stringForKey:@"glassTintHex"]
                     fallback:[UIColor colorWithRed:1.0 green:0.804 blue:0.824 alpha:1.0]];
}

+ (CGFloat)glassAlpha { return [[self prefs] floatForKey:@"glassAlpha"]; }
+ (NSString *)customTitle { return [[self prefs] stringForKey:@"customTitle"] ?: @"facebook"; }
+ (BOOL)enablePetals { return [[self prefs] boolForKey:@"enablePetals"]; }
+ (BOOL)enableGoatRefresh { return [[self prefs] boolForKey:@"enableGoatRefresh"]; }
+ (NSMutableSet<NSNumber *> *)hiddenTabIndices {
    NSArray *arr = [[self prefs] arrayForKey:@"hiddenTabIndices"] ?: @[];
    return [NSMutableSet setWithArray:arr];
}
+ (NSInteger)fontPreset { return [[self prefs] integerForKey:@"fontPreset"]; }
+ (NSString *)customFontURL { return [[self prefs] stringForKey:@"customFontURL"] ?: @""; }
+ (NSString *)customFontName { return [[self prefs] stringForKey:@"customFontName"] ?: @""; }
+ (BOOL)enableVerifiedBadge { return [[self prefs] boolForKey:@"enableVerifiedBadge"]; }
+ (NSString *)verifiedTargetName { return [[self prefs] stringForKey:@"verifiedTargetName"] ?: @""; }
+ (BOOL)enableIntroVideo { return [[self prefs] boolForKey:@"enableIntroVideo"]; }
+ (NSString *)introVideoURL { return [[self prefs] stringForKey:@"introVideoURL"] ?: @""; }
+ (CGFloat)introVideoDuration {
    CGFloat d = [[self prefs] floatForKey:@"introVideoDuration"];
    return d >= 1.0 ? d : 4.0;
}

@end

#pragma mark - Vector Artwork (Peach Petal, Cute 2027 Goat, Verified Badge)

@interface TetArtwork : NSObject
+ (UIImage *)peachPetalImage;
+ (UIImage *)cuteDinhMuiGoatImage;
+ (UIImage *)verifiedBadgeImage;
@end

@implementation TetArtwork

+ (UIImage *)peachPetalImage {
    static UIImage *img = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(24, 24)];
        img = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
            CGContextRef c = ctx.CGContext;
            CGPoint center = CGPointMake(12, 12);
            [[UIColor colorWithRed:1.0 green:0.65 blue:0.77 alpha:0.95] setFill];
            for (int i = 0; i < 5; i++) {
                CGContextSaveGState(c);
                CGContextTranslateCTM(c, center.x, center.y);
                CGContextRotateCTM(c, i * (2.0 * M_PI / 5.0));
                UIBezierPath *petal = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(-3.5, -10.5, 7.0, 9.5)];
                [petal fill];
                CGContextRestoreGState(c);
            }
            [[UIColor colorWithRed:1.0 green:0.84 blue:0.25 alpha:1.0] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(9.5, 9.5, 5, 5)] fill];
        }];
    });
    return img;
}

+ (UIImage *)cuteDinhMuiGoatImage {
    static UIImage *goatImg = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        CGSize sz = CGSizeMake(96, 76);
        UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:sz];
        goatImg = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
            // Cute golden curved horns (nổi bật chủ đề Tết 2027)
            UIBezierPath *hornBack = [UIBezierPath bezierPath];
            [hornBack moveToPoint:CGPointMake(62, 22)];
            [hornBack addQuadCurveToPoint:CGPointMake(48, 8) controlPoint:CGPointMake(56, 6)];
            hornBack.lineWidth = 4.5;
            hornBack.lineCapStyle = kCGLineCapRound;
            [[UIColor colorWithRed:0.95 green:0.72 blue:0.15 alpha:1.0] setStroke];
            [hornBack stroke];

            // Back legs (running pose)
            [[UIColor colorWithRed:0.92 green:0.88 blue:0.82 alpha:1.0] setFill];
            UIBezierPath *leg1 = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(24, 52, 8, 16) cornerRadius:4];
            [leg1 fill];
            UIBezierPath *leg2 = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(56, 52, 8, 16) cornerRadius:4];
            [leg2 fill];

            // Fluffy cream-white body
            [[UIColor colorWithRed:1.0 green:0.98 blue:0.93 alpha:1.0] setFill];
            [[UIColor colorWithRed:0.85 green:0.20 blue:0.20 alpha:0.9] setStroke];
            UIBezierPath *body = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(20, 28, 44, 30) cornerRadius:15];
            body.lineWidth = 2.0;
            [body fill];
            [body stroke];

            // Cute little tail
            UIBezierPath *tail = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(12, 30, 12, 9)];
            [[UIColor whiteColor] setFill];
            [tail fill];

            // Front legs with dark hooves
            [[UIColor colorWithRed:1.0 green:0.98 blue:0.93 alpha:1.0] setFill];
            UIBezierPath *leg3 = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(32, 50, 8, 18) cornerRadius:4];
            [leg3 fill];
            UIBezierPath *leg4 = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(62, 48, 8, 18) cornerRadius:4];
            [leg4 fill];
            [[UIColor colorWithRed:0.35 green:0.22 blue:0.18 alpha:1.0] setFill];
            [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(32, 63, 8, 5) cornerRadius:2] fill];
            [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(62, 61, 8, 5) cornerRadius:2] fill];

            // Festive Red Tet Scarf fluttering behind
            [[UIColor colorWithRed:0.90 green:0.10 blue:0.15 alpha:1.0] setFill];
            UIBezierPath *scarfTrail = [UIBezierPath bezierPath];
            [scarfTrail moveToPoint:CGPointMake(58, 36)];
            [scarfTrail addQuadCurveToPoint:CGPointMake(34, 24) controlPoint:CGPointMake(46, 22)];
            [scarfTrail addLineToPoint:CGPointMake(37, 32)];
            [scarfTrail addQuadCurveToPoint:CGPointMake(58, 42) controlPoint:CGPointMake(48, 34)];
            [scarfTrail closePath];
            [scarfTrail fill];
            [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(54, 34, 15, 8) cornerRadius:4] fill];

            // Head (facing right)
            [[UIColor colorWithRed:1.0 green:0.98 blue:0.94 alpha:1.0] setFill];
            UIBezierPath *head = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(56, 16, 30, 26)];
            head.lineWidth = 2.0;
            [head fill];
            [head stroke];

            // Cute floppy ear
            UIBezierPath *ear = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(53, 21, 11, 7)];
            [[UIColor colorWithRed:1.0 green:0.84 blue:0.86 alpha:1.0] setFill];
            [ear fill];

            // Front golden horn
            UIBezierPath *hornFront = [UIBezierPath bezierPath];
            [hornFront moveToPoint:CGPointMake(68, 20)];
            [hornFront addQuadCurveToPoint:CGPointMake(55, 6) controlPoint:CGPointMake(65, 5)];
            hornFront.lineWidth = 4.5;
            hornFront.lineCapStyle = kCGLineCapRound;
            [[UIColor colorWithRed:1.0 green:0.80 blue:0.20 alpha:1.0] setStroke];
            [hornFront stroke];

            // Little cute goatee (râu dê)
            UIBezierPath *beard = [UIBezierPath bezierPath];
            [beard moveToPoint:CGPointMake(76, 40)];
            [beard addLineToPoint:CGPointMake(80, 48)];
            [beard addLineToPoint:CGPointMake(83, 39)];
            [beard closePath];
            [[UIColor whiteColor] setFill];
            [beard fill];

            // Sparkling eye + rosy cheek + happy smile
            [[UIColor colorWithRed:0.12 green:0.12 blue:0.15 alpha:1.0] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(72, 24, 5, 5)] fill];
            [[UIColor whiteColor] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(74.5, 25, 1.8, 1.8)] fill];

            [[UIColor colorWithRed:1.0 green:0.55 blue:0.68 alpha:0.75] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(68, 30, 7, 4.5)] fill];

            UIBezierPath *smile = [UIBezierPath bezierPath];
            [smile moveToPoint:CGPointMake(78, 33)];
            [smile addQuadCurveToPoint:CGPointMake(84, 32) controlPoint:CGPointMake(81, 36)];
            smile.lineWidth = 1.6;
            [[UIColor colorWithRed:0.25 green:0.15 blue:0.15 alpha:1.0] setStroke];
            [smile stroke];
        }];
    });
    return goatImg;
}

+ (UIImage *)verifiedBadgeImage {
    static UIImage *badge = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(16, 16)];
        badge = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
            [[UIColor colorWithRed:0.094 green:0.467 blue:0.949 alpha:1.0] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(1, 1, 14, 14)] fill];
            UIBezierPath *check = [UIBezierPath bezierPath];
            [check moveToPoint:CGPointMake(4.5, 8.2)];
            [check addLineToPoint:CGPointMake(7.0, 10.6)];
            [check addLineToPoint:CGPointMake(11.6, 5.5)];
            check.lineWidth = 2.0;
            check.lineCapStyle = kCGLineCapRound;
            check.lineJoinStyle = kCGLineJoinRound;
            [[UIColor whiteColor] setStroke];
            [check stroke];
        }];
    });
    return badge;
}

@end

#pragma mark - Font Engine (Presets + Online URL)

@interface TetFontManager : NSObject
+ (void)loadSavedCustomFont;
+ (void)downloadAndRegisterFontFromURL:(NSString *)urlStr completion:(void(^)(BOOL ok, NSString *msg))completion;
+ (NSString *)activeFontNameForBold:(BOOL)isBold;
@end

@implementation TetFontManager

+ (NSString *)savedFontPath {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    return [docs stringByAppendingPathComponent:@"TetCustomFont.ttf"];
}

+ (NSString *)registerFontAtPath:(NSString *)path {
    NSData *data = [NSData dataWithContentsOfFile:path];
    if (!data || data.length < 100) return nil;
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
    CGFontRef font = CGFontCreateWithDataProvider(provider);
    NSString *postScriptName = nil;
    if (font) {
        CFErrorRef err = NULL;
        CTFontManagerRegisterGraphicsFont(font, &err);
        postScriptName = CFBridgingRelease(CGFontCopyPostScriptName(font));
        if (err) CFRelease(err);
        CGFontRelease(font);
    }
    if (provider) CGDataProviderRelease(provider);
    return postScriptName;
}

+ (void)loadSavedCustomFont {
    NSString *path = [self savedFontPath];
    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
        NSString *name = [self registerFontAtPath:path];
        if (name.length > 0) {
            [[TetConfig prefs] setObject:name forKey:@"customFontName"];
        }
    }
}

+ (void)downloadAndRegisterFontFromURL:(NSString *)urlStr completion:(void(^)(BOOL ok, NSString *msg))completion {
    NSURL *url = [NSURL URLWithString:urlStr];
    if (!url) {
        if (completion) completion(NO, @"URL font không hợp lệ.");
        return;
    }
    [[[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *res, NSError *error) {
        if (error || !data || data.length < 256) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(NO, @"Không tải được file font (.ttf/.otf).");
            });
            return;
        }
        NSString *path = [self savedFontPath];
        [data writeToFile:path atomically:YES];
        NSString *fontName = [self registerFontAtPath:path];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (fontName.length > 0) {
                [[TetConfig prefs] setObject:urlStr forKey:@"customFontURL"];
                [[TetConfig prefs] setObject:fontName forKey:@"customFontName"];
                [[TetConfig prefs] setInteger:4 forKey:@"fontPreset"];
                if (completion) completion(YES, [NSString stringWithFormat:@"Đã nạp font: %@", fontName]);
            } else {
                if (completion) completion(NO, @"File tải về không phải định dạng .ttf/.otf hợp lệ.");
            }
        });
    }] resume];
}

+ (NSString *)activeFontNameForBold:(BOOL)isBold {
    NSInteger preset = [TetConfig fontPreset];
    switch (preset) {
        case 1: return isBold ? @"AvenirNext-DemiBold" : @"AvenirNext-Regular";       // Kiểu Android hiện đại (giống Product Sans / Roboto sạch)
        case 2: return isBold ? @"HelveticaNeue-Medium" : @"HelveticaNeue-Light";     // Kiểu Jailbreak mảnh gọn
        case 3: return isBold ? @"ChalkboardSE-Bold" : @"ChalkboardSE-Regular";       // Kiểu dễ thương / bo tròn
        case 4: {
            NSString *custom = [TetConfig customFontName];
            return custom.length > 0 ? custom : nil;
        }
        default: return nil;
    }
}

@end

#pragma mark - Main Mod Controller (Overlays, Goat Animation, Liquid Glass, Intro Video)

@interface TetModManager : NSObject
+ (instancetype)shared;
- (UIWindow *)activeKeyWindow;
- (void)refreshAllThemes;
- (void)triggerGoatRunAnimation;
- (void)playIntroVideoIfNeeded;
- (void)openSettingsMenu;
@end

@interface TetSettingsViewController : UITableViewController
@end

@implementation TetModManager {
    UIView *_petalContainer;
    CAEmitterLayer *_petalEmitter;
    UIView *_customHeaderHost;
    UILabel *_customHeaderLabel;
    NSTimeInterval _lastGoatTime;
    BOOL _hasPlayedIntro;
    UIWindow *_introWindow;
    AVPlayer *_introPlayer;
}

+ (instancetype)shared {
    static TetModManager *mgr = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        mgr = [[TetModManager alloc] init];
    });
    return mgr;
}

- (UIWindow *)activeKeyWindow {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive && [scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *ws = (UIWindowScene *)scene;
            for (UIWindow *w in ws.windows) {
                if (w.isKeyWindow && w != _introWindow) return w;
            }
            if (ws.windows.firstObject && ws.windows.firstObject != _introWindow) return ws.windows.firstObject;
        }
    }
    return [UIApplication sharedApplication].windows.firstObject;
}

- (void)refreshAllThemes {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [self activeKeyWindow];
        if (!win) return;

        // 1. Accent Color (Đỏ Tết cổ truyền)
        win.tintColor = [TetConfig tetRedColor];

        // 2. Cánh hoa đào rơi nhẹ ở khu vực phía trên
        [self setupAmbientPetalsInWindow:win];

        // 3. Đổi chữ Facebook + Nhấn giữ để mở Menu
        [self setupCustomTopLogoAndMenuTriggerInWindow:win];

        // 4. Liquid Glass cho thanh Taskbar dưới + Ẩn/Căn giữa icon
        [self applyLiquidGlassAndTabLayoutInView:win];

        // 5. Fallback: Chạm 3 ngón 2 lần để mở Menu (phòng trường hợp Facebook ẩn header ở màn phụ)
        BOOL hasBackupGesture = NO;
        for (UIGestureRecognizer *gr in win.gestureRecognizers) {
            if ([gr.name isEqualToString:@"TetBackupMenuGesture"]) { hasBackupGesture = YES; break; }
        }
        if (!hasBackupGesture) {
            UITapGestureRecognizer *triple = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openSettingsMenu)];
            triple.numberOfTouchesRequired = 3;
            triple.numberOfTapsRequired = 2;
            triple.name = @"TetBackupMenuGesture";
            [win addGestureRecognizer:triple];
        }
    });
}

#pragma mark - Ambient Peach Blossoms

- (void)setupAmbientPetalsInWindow:(UIWindow *)win {
    if (![TetConfig enablePetals]) {
        [_petalContainer removeFromSuperview];
        _petalContainer = nil;
        return;
    }
    if (!_petalContainer || _petalContainer.superview != win) {
        [_petalContainer removeFromSuperview];
        _petalContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, win.bounds.size.width, 150)];
        _petalContainer.userInteractionEnabled = NO;
        _petalContainer.clipsToBounds = YES;
        _petalContainer.layer.zPosition = 999;

        _petalEmitter = [CAEmitterLayer layer];
        _petalEmitter.emitterPosition = CGPointMake(win.bounds.size.width / 2.0, -10);
        _petalEmitter.emitterSize = CGSizeMake(win.bounds.size.width, 2);
        _petalEmitter.emitterShape = kCAEmitterLayerLine;

        CAEmitterCell *petal = [CAEmitterCell emitterCell];
        petal.contents = (id)[TetArtwork peachPetalImage].CGImage;
        petal.birthRate = 3.2;
        petal.lifetime = 4.5;
        petal.velocity = 32;
        petal.velocityRange = 18;
        petal.yAcceleration = 14;
        petal.xAcceleration = 8;
        petal.emissionLongitude = M_PI;
        petal.emissionRange = 0.6;
        petal.spin = 1.2;
        petal.spinRange = 2.0;
        petal.scale = 0.55;
        petal.scaleRange = 0.25;
        petal.alphaSpeed = -0.15;

        _petalEmitter.emitterCells = @[petal];
        [_petalContainer.layer addSublayer:_petalEmitter];
        [win addSubview:_petalContainer];
    }
    [win bringSubviewToFront:_petalContainer];
}

#pragma mark - Cute Đinh Mùi 2027 Goat Pull-to-Refresh Animation

- (void)triggerGoatRunAnimation {
    if (![TetConfig enableGoatRefresh]) return;
    NSTimeInterval now = [NSDate date].timeIntervalSince1970;
    if (now - _lastGoatTime < 3.0) return;
    _lastGoatTime = now;

    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [self activeKeyWindow];
        if (!win) return;

        CGFloat topY = win.safeAreaInsets.top + 8;
        CGFloat screenW = win.bounds.size.width;

        // Cơn gió hoa đào thổi ngang cùng con dê
        CAEmitterLayer *windBurst = [CAEmitterLayer layer];
        windBurst.emitterPosition = CGPointMake(-10, topY + 26);
        windBurst.emitterSize = CGSizeMake(10, 50);
        windBurst.emitterShape = kCAEmitterLayerLine;
        windBurst.zPosition = 1000;

        CAEmitterCell *gust = [CAEmitterCell emitterCell];
        gust.contents = (id)[TetArtwork peachPetalImage].CGImage;
        gust.birthRate = 28;
        gust.lifetime = 2.2;
        gust.velocity = 260;
        gust.velocityRange = 90;
        gust.emissionLongitude = 0.08;
        gust.emissionRange = 0.35;
        gust.spin = 4.0;
        gust.scale = 0.65;
        gust.scaleRange = 0.3;
        gust.alphaSpeed = -0.35;
        windBurst.emitterCells = @[gust];
        [win.layer addSublayer:windBurst];

        // Con dê Đinh Mùi hoạt hình chạy nhảy qua
        UIImageView *goat = [[UIImageView alloc] initWithImage:[TetArtwork cuteDinhMuiGoatImage]];
        goat.frame = CGRectMake(-100, topY, 84, 66);
        goat.userInteractionEnabled = NO;
        goat.layer.zPosition = 1001;
        goat.layer.shadowColor = [TetConfig tetRedColor].CGColor;
        goat.layer.shadowOpacity = 0.45;
        goat.layer.shadowRadius = 6;
        goat.layer.shadowOffset = CGSizeMake(0, 3);
        [win addSubview:goat];

        // Chuyển động chạy từ trái sang phải
        CABasicAnimation *runX = [CABasicAnimation animationWithKeyPath:@"position.x"];
        runX.fromValue = @(-60);
        runX.toValue = @(screenW + 70);
        runX.duration = 2.1;
        runX.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];

        // Nhịp nhảy tưng tưng dễ thương
        CAKeyframeAnimation *hopY = [CAKeyframeAnimation animationWithKeyPath:@"position.y"];
        CGFloat baseY = topY + 33;
        hopY.values = @[@(baseY), @(baseY - 12), @(baseY), @(baseY - 14), @(baseY), @(baseY - 11), @(baseY)];
        hopY.duration = 2.1;

        [goat.layer addAnimation:runX forKey:@"goatRunX"];
        [goat.layer addAnimation:hopY forKey:@"goatHopY"];

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            windBurst.birthRate = 0;
        });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [goat removeFromSuperview];
            [windBurst removeFromSuperlayer];
        });
    });
}

#pragma mark - Top-Left Facebook Title Override & Long-Press Menu

- (void)setupCustomTopLogoAndMenuTriggerInWindow:(UIWindow *)win {
    CGFloat topY = win.safeAreaInsets.top + 4;
    NSString *title = [TetConfig customTitle];

    // Tìm và thay chữ trên label/logo Facebook gốc nếu có ở vùng trên-trái
    [self patchFacebookLogoRecursivelyInView:win rootWindow:win title:title];

    // Lớp phủ nhỏ gọn đặt đúng vị trí chữ Facebook góc trên-trái để đảm bảo nhấn giữ luôn nhạy
    if (!_customHeaderHost || _customHeaderHost.superview != win) {
        [_customHeaderHost removeFromSuperview];
        _customHeaderHost = [[UIView alloc] initWithFrame:CGRectMake(14, topY, 175, 38)];
        _customHeaderHost.layer.zPosition = 998;
        _customHeaderHost.backgroundColor = [UIColor clearColor];

        _customHeaderLabel = [[UILabel alloc] initWithFrame:_customHeaderHost.bounds];
        _customHeaderLabel.font = [UIFont boldSystemFontOfSize:24];
        _customHeaderLabel.adjustsFontSizeToFitWidth = YES;
        _customHeaderLabel.minimumScaleFactor = 0.6;
        [_customHeaderHost addSubview:_customHeaderLabel];

        UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLogoLongPress:)];
        lp.minimumPressDuration = 0.55;
        [_customHeaderHost addGestureRecognizer:lp];

        [win addSubview:_customHeaderHost];
    }

    _customHeaderHost.frame = CGRectMake(14, topY, 175, 38);
    _customHeaderLabel.text = title;
    _customHeaderLabel.textColor = [TetConfig tetRedColor];
    [win bringSubviewToFront:_customHeaderHost];
}

- (void)patchFacebookLogoRecursivelyInView:(UIView *)view rootWindow:(UIWindow *)win title:(NSString *)title {
    if (view == _customHeaderHost || view == _petalContainer) return;
    CGRect frameInWin = [view convertRect:view.bounds toView:win];
    if (frameInWin.origin.y < win.safeAreaInsets.top + 60 && frameInWin.origin.x < 180) {
        if ([view isKindOfClass:[UILabel class]]) {
            UILabel *lbl = (UILabel *)view;
            if (lbl.text && [[lbl.text lowercaseString] isEqualToString:@"facebook"]) {
                lbl.text = title;
                lbl.textColor = [TetConfig tetRedColor];
                lbl.alpha = 0.01; // Ẩn chữ gốc để không bị đè 2 lớp
            }
        } else if ([view isKindOfClass:[UIImageView class]] &&
                   frameInWin.size.width >= 85 && frameInWin.size.width <= 170 &&
                   frameInWin.size.height >= 18 && frameInWin.size.height <= 46) {
            // Ẩn ảnh wordmark "facebook" gốc của Meta
            view.alpha = 0.01;
        }
    }
    for (UIView *sub in view.subviews) {
        [self patchFacebookLogoRecursivelyInView:sub rootWindow:win title:title];
    }
}

- (void)handleLogoLongPress:(UILongPressGestureRecognizer *)gr {
    if (gr.state == UIGestureRecognizerStateBegan) {
        UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
        [haptic impactOccurred];
        [self openSettingsMenu];
    }
}

#pragma mark - Liquid Glass Bottom Taskbar & Hide/Center Icons

- (void)applyLiquidGlassAndTabLayoutInView:(UIView *)root {
    UIWindow *win = [self activeKeyWindow];
    if (!win) return;
    CGFloat screenH = win.bounds.size.height;
    CGFloat screenW = win.bounds.size.width;

    NSMutableArray<UIView *> *tabBarCandidates = [NSMutableArray array];
    [self collectTabBarsInView:root window:win screenH:screenH screenW:screenW out:tabBarCandidates];

    NSSet<NSNumber *> *hiddenSet = [TetConfig hiddenTabIndices];
    UIColor *tint = [[TetConfig glassTintColor] colorWithAlphaComponent:[TetConfig glassAlpha]];

    for (UIView *bar in tabBarCandidates) {
        // 1. Gắn lớp hiệu ứng Liquid Glass (kính mờ + viền sáng phản chiếu + màu tùy chỉnh)
        UIView *glassTag = [bar viewWithTag:202701];
        if (!glassTag) {
            UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
            UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
            blurView.tag = 202701;
            blurView.userInteractionEnabled = NO;
            blurView.layer.cornerRadius = 22.0;
            blurView.layer.masksToBounds = YES;
            blurView.layer.borderWidth = 1.1;
            blurView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.42].CGColor;
            [bar insertSubview:blurView atIndex:0];
            glassTag = blurView;
        }
        glassTag.frame = CGRectInset(bar.bounds, 8, 2);
        glassTag.backgroundColor = tint;
        bar.backgroundColor = [UIColor clearColor];
        bar.tintColor = [TetConfig tetRedColor];

        // 2. Ẩn icon theo thiết lập và tự căn chỉnh cân đối ở giữa
        NSMutableArray<UIView *> *buttons = [NSMutableArray array];
        for (UIView *sub in bar.subviews) {
            if (sub.tag == 202701) continue;
            NSString *cls = NSStringFromClass([sub class]);
            BOOL isTabBtn = [cls containsString:@"TabBarButton"] ||
                            [cls containsString:@"TabBarItem"] ||
                            [sub isKindOfClass:[UIControl class]] ||
                            (sub.bounds.size.width >= 36 && sub.bounds.size.width <= screenW / 3.0 && sub.bounds.size.height >= 30);
            if (isTabBtn) [buttons addObject:sub];
        }

        if (buttons.count >= 3 && buttons.count <= 7) {
            [buttons sortUsingComparator:^NSComparisonResult(UIView *a, UIView *b) {
                return a.frame.origin.x < b.frame.origin.x ? NSOrderedAscending : NSOrderedDescending;
            }];

            NSMutableArray<UIView *> *visible = [NSMutableArray array];
            for (NSUInteger i = 0; i < buttons.count; i++) {
                UIView *btn = buttons[i];
                BOOL shouldHide = [hiddenSet containsObject:@(i)];
                btn.hidden = shouldHide;
                btn.userInteractionEnabled = !shouldHide;
                if (!shouldHide) [visible addObject:btn];
            }

            if (visible.count > 0) {
                CGFloat usableW = bar.bounds.size.width - 24.0;
                CGFloat slotW = usableW / (CGFloat)visible.count;
                for (NSUInteger idx = 0; idx < visible.count; idx++) {
                    UIView *v = visible[idx];
                    CGRect f = v.frame;
                    f.origin.x = 12.0 + (idx * slotW) + (slotW - f.size.width) / 2.0;
                    v.frame = f;
                }
            }
        }
    }
}

- (void)collectTabBarsInView:(UIView *)view window:(UIWindow *)win screenH:(CGFloat)h screenW:(CGFloat)w out:(NSMutableArray *)outArr {
    NSString *cls = NSStringFromClass([view class]);
    CGRect f = [view convertRect:view.bounds toView:win];
    BOOL nearBottom = (f.origin.y >= h - 115.0) && (f.size.width >= w * 0.85) && (f.size.height >= 44.0 && f.size.height <= 105.0);
    if ([view isKindOfClass:[UITabBar class]] || (nearBottom && ([cls containsString:@"TabBar"] || [cls containsString:@"NavigationBar"]))) {
        [outArr addObject:view];
        return;
    }
    for (UIView *sub in view.subviews) {
        [self collectTabBarsInView:sub window:win screenH:h screenW:w out:outArr];
    }
}

#pragma mark - Custom Intro Video Splash

- (void)playIntroVideoIfNeeded {
    if (_hasPlayedIntro || ![TetConfig enableIntroVideo]) return;
    NSString *urlStr = [TetConfig introVideoURL];
    if (urlStr.length == 0) return;
    _hasPlayedIntro = YES;

    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *localPath = [docs stringByAppendingPathComponent:@"TetIntroVideo.mp4"];
    NSURL *videoURL = nil;

    if ([[NSFileManager defaultManager] fileExistsAtPath:localPath]) {
        videoURL = [NSURL fileURLWithPath:localPath];
    } else if ([urlStr hasPrefix:@"http"]) {
        videoURL = [NSURL URLWithString:urlStr];
        // Tải ngầm lưu cục bộ cho các lần mở sau phát tức thì
        [[[NSURLSession sharedSession] dataTaskWithURL:videoURL completionHandler:^(NSData *data, NSURLResponse *r, NSError *e) {
            if (!e && data.length > 1000) [data writeToFile:localPath atomically:YES];
        }] resume];
    }
    if (!videoURL) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *baseWin = [self activeKeyWindow];
        if (!baseWin) return;

        self->_introWindow = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        if (@available(iOS 13.0, *)) {
            self->_introWindow.windowScene = baseWin.windowScene;
        }
        self->_introWindow.windowLevel = UIWindowLevelAlert + 50;
        self->_introWindow.backgroundColor = [UIColor blackColor];

        UIViewController *vc = [[UIViewController alloc] init];
        vc.view.backgroundColor = [UIColor blackColor];
        self->_introWindow.rootViewController = vc;

        self->_introPlayer = [AVPlayer playerWithURL:videoURL];
        AVPlayerLayer *layer = [AVPlayerLayer playerLayerWithPlayer:self->_introPlayer];
        layer.frame = vc.view.bounds;
        layer.videoGravity = AVLayerVideoGravityResizeAspectFill;
        [vc.view.layer addSublayer:layer];

        // Chạm để bỏ qua sớm nếu muốn
        UITapGestureRecognizer *skipTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissIntroVideo)];
        [vc.view addGestureRecognizer:skipTap];

        [self->_introWindow makeKeyAndVisible];
        [self->_introPlayer play];

        CGFloat duration = [TetConfig introVideoDuration];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(duration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self dismissIntroVideo];
        });
    });
}

- (void)dismissIntroVideo {
    if (!_introWindow) return;
    [_introPlayer pause];
    _introPlayer = nil;
    UIWindow *w = _introWindow;
    _introWindow = nil;
    [UIView animateWithDuration:0.35 animations:^{
        w.alpha = 0;
    } completion:^(BOOL finished) {
        w.hidden = YES;
    }];
}

#pragma mark - Present Mod Menu

- (void)openSettingsMenu {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [self activeKeyWindow];
        UIViewController *top = win.rootViewController;
        while (top.presentedViewController) top = top.presentedViewController;
        if (!top || [top isKindOfClass:[UINavigationController class]] && [((UINavigationController *)top).topViewController isKindOfClass:[TetSettingsViewController class]]) {
            return;
        }
        TetSettingsViewController *settings = [[TetSettingsViewController alloc] initWithStyle:UITableViewStyleInsetGrouped];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settings];
        nav.modalPresentationStyle = UIModalPresentationPageSheet;
        [top presentViewController:nav animated:YES completion:nil];
    });
}

@end

#pragma mark - Settings UI (Tet 2027 Control Panel)

@implementation TetSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Tết Đinh Mùi 2027 Mod";
    self.navigationController.navigationBar.tintColor = [TetConfig tetRedColor];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Áp dụng"
                                                                              style:UIBarButtonItemStyleDone
                                                                             target:self
                                                                             action:@selector(closeAndApply)];
}

- (void)closeAndApply {
    [[TetModManager shared] refreshAllThemes];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 6; }

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case 0: return @"1. Giao diện Tết & Liquid Glass";
        case 1: return @"2. Tiêu đề & Hiệu ứng Đinh Mùi 2027";
        case 2: return @"3. Ẩn & Căn giữa Icon Thanh Taskbar";
        case 3: return @"4. Font chữ (Kiểu Android / Link Online)";
        case 4: return @"5. Tích xanh cá nhân (Local Troll)";
        case 5: return @"6. Video mở đầu ứng dụng";
        default: return nil;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case 0: return 4;
        case 1: return 4;
        case 2: return 6;
        case 3: return 2;
        case 4: return 2;
        case 5: return 3;
        default: return 0;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;

    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Màu đỏ nhấn (Hex)";
            cell.detailTextLabel.text = [[TetConfig prefs] stringForKey:@"tetRedHex"];
            cell.detailTextLabel.textColor = [TetConfig tetRedColor];
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Màu hồng hoa đào (Hex)";
            cell.detailTextLabel.text = [[TetConfig prefs] stringForKey:@"peachPinkHex"];
            cell.detailTextLabel.textColor = [TetConfig peachPinkColor];
        } else if (indexPath.row == 2) {
            cell.textLabel.text = @"Màu Liquid Glass Taskbar";
            cell.detailTextLabel.text = [[TetConfig prefs] stringForKey:@"glassTintHex"];
        } else {
            cell.textLabel.text = [NSString stringWithFormat:@"Độ đậm Liquid Glass (%.0f%%)", [TetConfig glassAlpha] * 100];
            cell.detailTextLabel.text = @"Chạm để chỉnh";
        }
    } else if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Đổi chữ 'facebook' ở trên";
            cell.detailTextLabel.text = [TetConfig customTitle];
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Hoa đào rơi khi lướt";
            cell.accessoryView = [self makeSwitchWithKey:@"enablePetals"];
        } else if (indexPath.row == 2) {
            cell.textLabel.text = @"Dê Đinh Mùi chạy khi vuốt mới";
            cell.accessoryView = [self makeSwitchWithKey:@"enableGoatRefresh"];
        } else {
            cell.textLabel.text = @"▶ Chạy thử hiệu ứng Dê & Hoa Đào";
            cell.textLabel.textColor = [TetConfig tetRedColor];
        }
    } else if (indexPath.section == 2) {
        NSArray *names = @[@"Icon 1 (Trang chủ)", @"Icon 2 (Video/Reels)", @"Icon 3 (Bạn bè)", @"Icon 4 (Marketplace)", @"Icon 5 (Thông báo)", @"Icon 6 (Menu)"];
        cell.textLabel.text = [NSString stringWithFormat:@"Hiển thị %@", names[indexPath.row]];
        UISwitch *sw = [[UISwitch alloc] init];
        sw.tag = 500 + indexPath.row;
        sw.on = ![[TetConfig hiddenTabIndices] containsObject:@(indexPath.row)];
        [sw addTarget:self action:@selector(tabVisibilityChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    } else if (indexPath.section == 3) {
        if (indexPath.row == 0) {
            NSArray *presets = @[@"Mặc định Facebook", @"Avenir Next (Android Clean)", @"Helvetica Light (JB)", @"Chalkboard (Bo tròn)", @"Font tải từ URL"];
            NSInteger idx = [TetConfig fontPreset];
            cell.textLabel.text = @"Kiểu Font chữ";
            cell.detailTextLabel.text = (idx >= 0 && idx < presets.count) ? presets[idx] : @"Mặc định";
        } else {
            cell.textLabel.text = @"Tải Font online (.ttf / .otf URL)";
            cell.detailTextLabel.text = [TetConfig customFontName].length > 0 ? [TetConfig customFontName] : @"Nhập link";
        }
    } else if (indexPath.section == 4) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Bật Tích Xanh (chỉ mình thấy)";
            cell.accessoryView = [self makeSwitchWithKey:@"enableVerifiedBadge"];
        } else {
            cell.textLabel.text = @"Tên Facebook cần gắn tích";
            cell.detailTextLabel.text = [TetConfig verifiedTargetName].length > 0 ? [TetConfig verifiedTargetName] : @"Chưa nhập";
        }
    } else if (indexPath.section == 5) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Bật Video mở đầu";
            cell.accessoryView = [self makeSwitchWithKey:@"enableIntroVideo"];
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Link Video (.mp4 trực tiếp)";
            cell.detailTextLabel.text = [TetConfig introVideoURL].length > 0 ? @"Đã cài" : @"Nhập URL";
        } else {
            cell.textLabel.text = @"Thời lượng phát Video";
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%.1f giây", [TetConfig introVideoDuration]];
        }
    }
    return cell;
}

- (UISwitch *)makeSwitchWithKey:(NSString *)key {
    UISwitch *sw = [[UISwitch alloc] init];
    sw.on = [[TetConfig prefs] boolForKey:key];
    objc_setAssociatedObject(sw, "prefKey", key, OBJC_ASSOCIATION_COPY_NONATOMIC);
    [sw addTarget:self action:@selector(boolSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    return sw;
}

- (void)boolSwitchChanged:(UISwitch *)sw {
    NSString *key = objc_getAssociatedObject(sw, "prefKey");
    if (key) {
        [[TetConfig prefs] setBool:sw.isOn forKey:key];
        [[TetModManager shared] refreshAllThemes];
    }
}

- (void)tabVisibilityChanged:(UISwitch *)sw {
    NSInteger tabIdx = sw.tag - 500;
    NSMutableSet *hidden = [TetConfig hiddenTabIndices];
    if (sw.isOn) [hidden removeObject:@(tabIdx)];
    else [hidden addObject:@(tabIdx)];
    [[TetConfig prefs] setObject:hidden.allObjects forKey:@"hiddenTabIndices"];
    [[TetModManager shared] refreshAllThemes];
}

- (void)promptText:(NSString *)title current:(NSString *)curr placeholder:(NSString *)ph onSave:(void(^)(NSString *val))onSave {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = curr;
        tf.placeholder = ph;
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Hủy" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Lưu" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        if (onSave) onSave(ac.textFields.firstObject.text ?: @"");
        [self.tableView reloadData];
        [[TetModManager shared] refreshAllThemes];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            [self promptText:@"Màu đỏ nhấn (Hex)" current:[[TetConfig prefs] stringForKey:@"tetRedHex"] placeholder:@"#D32F2F" onSave:^(NSString *v) {
                [[TetConfig prefs] setObject:v forKey:@"tetRedHex"];
            }];
        } else if (indexPath.row == 1) {
            [self promptText:@"Màu hoa đào (Hex)" current:[[TetConfig prefs] stringForKey:@"peachPinkHex"] placeholder:@"#F48FB1" onSave:^(NSString *v) {
                [[TetConfig prefs] setObject:v forKey:@"peachPinkHex"];
            }];
        } else if (indexPath.row == 2) {
            [self promptText:@"Màu Liquid Glass (Hex)" current:[[TetConfig prefs] stringForKey:@"glassTintHex"] placeholder:@"#FFCDD2" onSave:^(NSString *v) {
                [[TetConfig prefs] setObject:v forKey:@"glassTintHex"];
            }];
        } else if (indexPath.row == 3) {
            [self promptText:@"Độ mờ Liquid Glass (0.1 - 0.9)" current:[NSString stringWithFormat:@"%.2f", [TetConfig glassAlpha]] placeholder:@"0.38" onSave:^(NSString *v) {
                CGFloat f = MAX(0.05, MIN(0.95, [v floatValue]));
                [[TetConfig prefs] setFloat:f forKey:@"glassAlpha"];
            }];
        }
    } else if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            [self promptText:@"Tên hiển thị thay chữ Facebook" current:[TetConfig customTitle] placeholder:@"Tết Đinh Mùi" onSave:^(NSString *v) {
                [[TetConfig prefs] setObject:(v.length ? v : @"facebook") forKey:@"customTitle"];
            }];
        } else if (indexPath.row == 3) {
            [self dismissViewControllerAnimated:YES completion:^{
                [[TetModManager shared] triggerGoatRunAnimation];
            }];
        }
    } else if (indexPath.section == 3) {
        if (indexPath.row == 0) {
            UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Chọn Font (Mở lại app để áp toàn bộ)" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
            NSArray *names = @[@"Mặc định Facebook", @"Avenir Next (Kiểu Android)", @"Helvetica Light (Kiểu JB)", @"Chalkboard (Bo tròn)"];
            for (NSInteger i = 0; i < names.count; i++) {
                [sheet addAction:[UIAlertAction actionWithTitle:names[i] style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
                    [[TetConfig prefs] setInteger:i forKey:@"fontPreset"];
                    [self.tableView reloadData];
                }]];
            }
            [sheet addAction:[UIAlertAction actionWithTitle:@"Hủy" style:UIAlertActionStyleCancel handler:nil]];
            [self presentViewController:sheet animated:YES completion:nil];
        } else if (indexPath.row == 1) {
            [self promptText:@"Nhập link trực tiếp .ttf / .otf" current:[TetConfig customFontURL] placeholder:@"https://.../font.ttf" onSave:^(NSString *v) {
                [TetFontManager downloadAndRegisterFontFromURL:v completion:^(BOOL ok, NSString *msg) {
                    UIAlertController *info = [UIAlertController alertControllerWithTitle:(ok ? @"Thành công" : @"Lỗi") message:msg preferredStyle:UIAlertControllerStyleAlert];
                    [info addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
                    [self presentViewController:info animated:YES completion:nil];
                    [self.tableView reloadData];
                }];
            }];
        }
    } else if (indexPath.section == 4 && indexPath.row == 1) {
        [self promptText:@"Nhập chính xác tên tài khoản Facebook" current:[TetConfig verifiedTargetName] placeholder:@"Nguyễn Văn A" onSave:^(NSString *v) {
            [[TetConfig prefs] setObject:v forKey:@"verifiedTargetName"];
        }];
    } else if (indexPath.section == 5) {
        if (indexPath.row == 1) {
            [self promptText:@"Nhập link video .mp4 trực tiếp" current:[TetConfig introVideoURL] placeholder:@"https://.../intro.mp4" onSave:^(NSString *v) {
                NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
                [[NSFileManager defaultManager] removeItemAtPath:[docs stringByAppendingPathComponent:@"TetIntroVideo.mp4"] error:nil];
                [[TetConfig prefs] setObject:v forKey:@"introVideoURL"];
            }];
        } else if (indexPath.row == 2) {
            [self promptText:@"Số giây chạy Video mở đầu (1 - 15)" current:[NSString stringWithFormat:@"%.1f", [TetConfig introVideoDuration]] placeholder:@"4.0" onSave:^(NSString *v) {
                CGFloat sec = MAX(1.0, MIN(15.0, [v floatValue]));
                [[TetConfig prefs] setFloat:sec forKey:@"introVideoDuration"];
            }];
        }
    }
}

@end

#pragma mark - Runtime Swizzling (Pull-to-Refresh, Custom Font, Blue Badge)

static void SwizzleInstance(Class cls, SEL origSel, SEL newSel) {
    Method orig = class_getInstanceMethod(cls, origSel);
    Method alt = class_getInstanceMethod(cls, newSel);
    if (orig && alt) method_exchangeImplementations(orig, alt);
}

static void SwizzleClass(Class cls, SEL origSel, SEL newSel) {
    Method orig = class_getClassMethod(cls, origSel);
    Method alt = class_getClassMethod(cls, newSel);
    if (orig && alt) method_exchangeImplementations(orig, alt);
}

@implementation UIScrollView (TetPullToRefresh)
- (void)tet_setContentOffset:(CGPoint)contentOffset {
    [self tet_setContentOffset:contentOffset];
    if (self.isDragging && contentOffset.y < -85.0 && self.bounds.size.height > 400.0) {
        [[TetModManager shared] triggerGoatRunAnimation];
    }
}
@end

@implementation UILabel (TetVerifiedBadge)
- (void)tet_setText:(NSString *)text {
    if ([TetConfig enableVerifiedBadge] && text.length > 0) {
        NSString *target = [TetConfig verifiedTargetName];
        if (target.length > 0 && [[text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] isEqualToString:target]) {
            NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:[text stringByAppendingString:@" "]];
            NSTextAttachment *att = [[NSTextAttachment alloc] init];
            att.image = [TetArtwork verifiedBadgeImage];
            att.bounds = CGRectMake(0, -2.5, 15, 15);
            [attr appendAttributedString:[NSAttributedString attributedStringWithAttachment:att]];
            [self setAttributedText:attr];
            return;
        }
    }
    [self tet_setText:text];
}
@end

@implementation UIFont (TetCustomFont)
+ (UIFont *)tet_systemFontOfSize:(CGFloat)fontSize {
    NSMutableDictionary *td = [NSThread currentThread].threadDictionary;
    if ([td[@"tet_font_guard"] boolValue]) return [self tet_systemFontOfSize:fontSize];
    NSString *fname = [TetFontManager activeFontNameForBold:NO];
    if (fname.length > 0) {
        td[@"tet_font_guard"] = @(YES);
        UIFont *f = [UIFont fontWithName:fname size:fontSize];
        td[@"tet_font_guard"] = @(NO);
        if (f) return f;
    }
    return [self tet_systemFontOfSize:fontSize];
}

+ (UIFont *)tet_boldSystemFontOfSize:(CGFloat)fontSize {
    NSMutableDictionary *td = [NSThread currentThread].threadDictionary;
    if ([td[@"tet_font_guard"] boolValue]) return [self tet_boldSystemFontOfSize:fontSize];
    NSString *fname = [TetFontManager activeFontNameForBold:YES];
    if (fname.length > 0) {
        td[@"tet_font_guard"] = @(YES);
        UIFont *f = [UIFont fontWithName:fname size:fontSize];
        td[@"tet_font_guard"] = @(NO);
        if (f) return f;
    }
    return [self tet_boldSystemFontOfSize:fontSize];
}
@end

#pragma mark - Dylib Entry Point

__attribute__((constructor))
static void Tet2027FBEntry(void) {
    [TetConfig registerDefaults];
    [TetFontManager loadSavedCustomFont];

    SwizzleInstance([UIScrollView class], @selector(setContentOffset:), @selector(tet_setContentOffset:));
    SwizzleInstance([UILabel class], @selector(setText:), @selector(tet_setText:));
    SwizzleClass([UIFont class], @selector(systemFontOfSize:), @selector(tet_systemFontOfSize:));
    SwizzleClass([UIFont class], @selector(boldSystemFontOfSize:), @selector(tet_boldSystemFontOfSize:));

    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        [[TetModManager shared] playIntroVideoIfNeeded];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [[TetModManager shared] refreshAllThemes];
        });
    }];
}