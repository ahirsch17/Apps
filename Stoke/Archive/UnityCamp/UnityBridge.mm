#import "UnityBridge.h"
#import <objc/message.h>
#import <dlfcn.h>

static void StokeHostCampAction(const char *action) {
    if (!action) return;
    NSString *s = [NSString stringWithUTF8String:action];
    dispatch_async(dispatch_get_main_queue(), ^{
        StokeCampActionHandler handler = [UnityBridge shared].actionHandler;
        if (handler) handler(s);
        else NSLog(@"[Stoke] Camp action with no handler: %@", s);
    });
}

static void StokeRegisterHostActionCallback(void) {
    void *sym = dlsym(RTLD_DEFAULT, "StokeRegisterCampAction");
    if (!sym) {
        NSLog(@"[Stoke] StokeRegisterCampAction not found in UnityFramework");
        return;
    }
    typedef void (*RegFn)(void (*)(const char *));
    ((RegFn)sym)(StokeHostCampAction);
}

@interface UnityBridge ()
@property (nonatomic, strong) id ufw;
@property (nonatomic, weak) UIWindow *hostWindow;
@property (nonatomic, assign) BOOL startFailed;
@end

@implementation UnityBridge

+ (instancetype)shared {
    static UnityBridge *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [UnityBridge new]; });
    return s;
}

+ (BOOL)isUnityAvailable {
    NSString *fw = [[[NSBundle mainBundle] bundlePath]
                    stringByAppendingPathComponent:@"Frameworks/UnityFramework.framework"];
    NSString *data = [fw stringByAppendingPathComponent:@"Data"];
    NSFileManager *fm = NSFileManager.defaultManager;
    return [fm fileExistsAtPath:fw] && [fm fileExistsAtPath:data];
}

- (nullable UIWindow *)currentKeyWindow {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState != UISceneActivationStateForegroundActive) continue;
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) {
            if (w.isKeyWindow) return w;
        }
        UIWindow *first = ((UIWindowScene *)scene).windows.firstObject;
        if (first) return first;
    }
    return nil;
}

- (nullable id)ensureUnity {
    if (self.startFailed) return nil;
    if (self.ufw && ((id (*)(id, SEL))objc_msgSend)(self.ufw, NSSelectorFromString(@"appController"))) {
        return self.ufw;
    }

    NSString *path = [[[NSBundle mainBundle] bundlePath]
                      stringByAppendingPathComponent:@"Frameworks/UnityFramework.framework"];
    NSBundle *bundle = [NSBundle bundleWithPath:path];
    if (!bundle) { self.startFailed = YES; return nil; }
    if (![bundle isLoaded]) {
        NSError *err = nil;
        if (![bundle loadAndReturnError:&err]) { self.startFailed = YES; return nil; }
    }
    Class cls = bundle.principalClass;
    if (!cls) { self.startFailed = YES; return nil; }

    id ufw = ((id (*)(id, SEL))objc_msgSend)(cls, NSSelectorFromString(@"getInstance"));
    if (!ufw) { self.startFailed = YES; return nil; }

    id controller = ((id (*)(id, SEL))objc_msgSend)(ufw, NSSelectorFromString(@"appController"));
    if (!controller) {
        SEL setData = NSSelectorFromString(@"setDataBundleId:");
        if ([ufw respondsToSelector:setData]) {
            ((void (*)(id, SEL, const char *))objc_msgSend)(ufw, setData, "com.unity3d.framework");
        }
        static char arg0[] = "Stoke";
        static char *argv[] = { arg0, NULL };
        SEL runEmb = NSSelectorFromString(@"runEmbeddedWithArgc:argv:appLaunchOpts:");
        if (![ufw respondsToSelector:runEmb]) { self.startFailed = YES; return nil; }
        @try {
            ((void (*)(id, SEL, int, char * _Nullable *, NSDictionary * _Nullable))objc_msgSend)(
                ufw, runEmb, 1, argv, nil);
        } @catch (NSException *ex) {
            NSLog(@"[Stoke] Unity runEmbedded exception: %@", ex);
            self.startFailed = YES;
            return nil;
        }
        controller = ((id (*)(id, SEL))objc_msgSend)(ufw, NSSelectorFromString(@"appController"));
        if (!controller) { self.startFailed = YES; return nil; }
    }

    self.ufw = ufw;
    StokeRegisterHostActionCallback();
    return ufw;
}

- (void)warmUp {
    NSAssert([NSThread isMainThread], @"warmUp on main");
    if (![UnityBridge isUnityAvailable]) return;
    if (!self.hostWindow) self.hostWindow = [self currentKeyWindow];
    id ufw = [self ensureUnity];
    if (!ufw) return;
    // Pause + keep Stoke as key window so warm-up never flashes over Home
    SEL pause = NSSelectorFromString(@"pause:");
    if ([ufw respondsToSelector:pause]) ((void (*)(id, SEL, bool))objc_msgSend)(ufw, pause, true);
    UIWindow *host = self.hostWindow ?: [self currentKeyWindow];
    [host makeKeyAndVisible];
}

- (void)showCamp {
    NSAssert([NSThread isMainThread], @"showCamp on main");
    if (!self.hostWindow) self.hostWindow = [self currentKeyWindow];

    id ufw = [self ensureUnity];
    if (!ufw) {
        NSLog(@"[Stoke] Cannot show Unity camp");
        return;
    }

    SEL show = NSSelectorFromString(@"showUnityWindow");
    if ([ufw respondsToSelector:show]) ((void (*)(id, SEL))objc_msgSend)(ufw, show);

    UIWindow *uw = [self unityWindow];
    if (uw) {
        uw.hidden = NO;
        uw.alpha = 1;
    }

    SEL pause = NSSelectorFromString(@"pause:");
    if ([ufw respondsToSelector:pause]) ((void (*)(id, SEL, bool))objc_msgSend)(ufw, pause, false);
}

- (void)hideCamp {
    NSAssert([NSThread isMainThread], @"hideCamp on main");
    if (self.ufw) {
        SEL pause = NSSelectorFromString(@"pause:");
        if ([self.ufw respondsToSelector:pause]) {
            ((void (*)(id, SEL, bool))objc_msgSend)(self.ufw, pause, true);
        }
    }
    // Leave Camp for real — hide Unity window and restore Stoke as key.
    UIWindow *uw = [self unityWindow];
    if (uw) {
        uw.hidden = YES;
        uw.alpha = 0;
        [uw resignKeyWindow];
    }
    UIWindow *host = self.hostWindow ?: [self currentKeyWindow];
    host.hidden = NO;
    host.alpha = 1;
    [host makeKeyAndVisible];
    // Nudge the run loop so the host window actually appears above Unity's.
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *h = self.hostWindow ?: [self currentKeyWindow];
        [h makeKeyAndVisible];
    });
}

- (nullable UIWindow *)unityWindow {
    if (!self.ufw) return nil;
    id controller = ((id (*)(id, SEL))objc_msgSend)(self.ufw, NSSelectorFromString(@"appController"));
    if (!controller) return nil;
    return ((id (*)(id, SEL))objc_msgSend)(controller, NSSelectorFromString(@"window"));
}

- (void)syncHostState:(NSString *)payload {
    if (!self.ufw || payload.length == 0) return;
    SEL send = NSSelectorFromString(@"sendMessageToGOWithName:functionName:message:");
    if (![self.ufw respondsToSelector:send]) return;
    const char *msg = payload.UTF8String;
    ((void (*)(id, SEL, const char *, const char *, const char *))objc_msgSend)(
        self.ufw, send, "CampBootstrap", "SyncFromHost", msg);
    ((void (*)(id, SEL, const char *, const char *, const char *))objc_msgSend)(
        self.ufw, send, "Camp", "SyncFromHost", msg);
}

- (void)sendCampMessage:(NSString *)functionName message:(NSString *)message {
    if (!self.ufw || functionName.length == 0) return;
    SEL send = NSSelectorFromString(@"sendMessageToGOWithName:functionName:message:");
    if (![self.ufw respondsToSelector:send]) return;
    const char *fn = functionName.UTF8String;
    const char *msg = (message ?: @"").UTF8String;
    ((void (*)(id, SEL, const char *, const char *, const char *))objc_msgSend)(
        self.ufw, send, "CampBootstrap", fn, msg);
}

@end
