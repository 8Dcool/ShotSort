#import <UIKit/UIKit.h>
#import "../AlbumWriter.h"

@interface ShotSortDelegate : UIResponder <UIApplicationDelegate>
@end
@implementation ShotSortDelegate
@end

@interface ShotSortScene : UIResponder <UIWindowSceneDelegate>
@property(nonatomic,strong) UIWindow *window;
@property(nonatomic,strong) UILabel *status;
@end

@implementation ShotSortScene
- (void)show:(NSString *)message {
    dispatch_async(dispatch_get_main_queue(), ^{ self.status.text = message; });
}
- (void)authorize {
    if ([PHPhotoLibrary authorizationStatusForAccessLevel:PHAccessLevelReadWrite] == PHAuthorizationStatusNotDetermined) {
        [PHPhotoLibrary requestAuthorizationForAccessLevel:PHAccessLevelReadWrite handler:^(PHAuthorizationStatus s) {
            [self show:s == PHAuthorizationStatusAuthorized ? @"已就绪 / Ready" : @"需要完整访问 / Full access required"];
        }];
    } else {
        [UIApplication.sharedApplication openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
    }
}
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)options {
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    UIViewController *vc = [UIViewController new];
    vc.view.backgroundColor = UIColor.systemGroupedBackgroundColor;
    self.window.rootViewController = vc;
    UILabel *title = [UILabel new];
    title.text = @"ShotSort";
    title.font = [UIFont boldSystemFontOfSize:36];
    UILabel *intro = [UILabel new];
    intro.numberOfLines = 0;
    intro.text = @"在 JinSB 中启用 ShotSort 和「截图后打开助手」。助手用照片完整访问权限查找刚保存的截图，并将原图加入应用相簿。仅在本机处理。\n\nEnable ShotSort and Open helper after capture in JinSB. Photos access lets this app find the matching screenshot and add it to an album on this device.";
    intro.textColor = UIColor.secondaryLabelColor;
    self.status = [UILabel new];
    self.status.numberOfLines = 0;
    self.status.text = [PHPhotoLibrary authorizationStatusForAccessLevel:PHAccessLevelReadWrite] == PHAuthorizationStatusAuthorized ? @"已就绪 / Ready" : @"请先授权 / Grant Photos access first";
    UIButton *button = [UIButton buttonWithConfiguration:UIButtonConfiguration.filledButtonConfiguration primaryAction:nil];
    [button setTitle:@"照片权限 / Photos access" forState:UIControlStateNormal];
    [button addTarget:self action:@selector(authorize) forControlEvents:UIControlEventTouchUpInside];
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[title,intro,self.status,button]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 22;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [vc.view addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:vc.view.readableContentGuide.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:vc.view.readableContentGuide.trailingAnchor],
        [stack.centerYAnchor constraintEqualToAnchor:vc.view.centerYAnchor]]];
    [self.window makeKeyAndVisible];
    [self scene:scene openURLContexts:options.URLContexts];
}
- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)contexts {
    for (UIOpenURLContext *context in contexts) [self handleURL:context.URL source:context.options.sourceApplication];
}
- (BOOL)handleURL:(NSURL *)url source:(NSString *)source {
    if (![url.scheme isEqual:@"shotsort8dcool"] || ![url.host isEqual:@"capture"]) return NO;
    if (source.length && ![source isEqual:@"com.apple.springboard"]) return NO;
    NSString *name = nil;
    double ms = 0;
    for (NSURLQueryItem *item in [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:NO].queryItems) {
        if ([item.name isEqual:@"name"]) name = item.value;
        if ([item.name isEqual:@"time"]) ms = item.value.doubleValue;
    }
    if (!name.length || name.length > 128 || !isfinite(ms) ||
        fabs(NSDate.date.timeIntervalSince1970 - ms/1000) > 20 ||
        [name rangeOfCharacterFromSet:NSCharacterSet.controlCharacterSet].location != NSNotFound) return NO;
    [self show:@"正在查找截图… / Finding screenshot…"];
    SSFile(name, ms/1000, ^(NSString *message) { [self show:message]; });
    return YES;
}
@end
int main(int argc, char **argv) {
    @autoreleasepool { return UIApplicationMain(argc, argv, nil, NSStringFromClass(ShotSortDelegate.class)); }
}
