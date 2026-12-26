#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^StokeCampActionHandler)(NSString *action);

@interface UnityBridge : NSObject

+ (instancetype)shared;
+ (BOOL)isUnityAvailable;

- (void)showCamp;
- (void)hideCamp;

/// Load Unity quietly in the background (no window) so Camp opens without a splash flash.
- (void)warmUp;

/// Unity's UIWindow after showCamp (for SwiftUI chrome).
- (nullable UIWindow *)unityWindow;

/// Push live settlement into Unity (v2 payload).
- (void)syncHostState:(NSString *)payload;

/// Send a message to CampBootstrap (e.g. HostClearFocus).
- (void)sendCampMessage:(NSString *)functionName message:(NSString *)message;

/// Called from Unity (StokeNativeCampAction) — upgrade|kind or build.
@property (nonatomic, copy, nullable) StokeCampActionHandler actionHandler;

@end

NS_ASSUME_NONNULL_END
