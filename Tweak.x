#import <UIKit/UIKit.h>
#import <Photos/Photos.h>

extern CFStringRef SBSCopyFrontmostApplicationDisplayIdentifier(void) CF_RETURNS_RETAINED;

@interface LSApplicationProxy : NSObject
+ (instancetype)applicationProxyForIdentifier:(NSString *)identifier;
- (NSString *)localizedName;
@end

@interface UIApplication (ShotSort)
- (id)_accessibilityFrontMostApplication;
@end

@interface SSEnvironmentElement : NSObject
@property(nonatomic, readonly) NSString *bundleIdentifier;
@property(nonatomic, readonly) BOOL hasKeyboardFocus;
- (BOOL)isAppLauncher;
@end

@interface SSEnvironmentDescription : NSObject
@property(nonatomic, readonly) NSArray<SSEnvironmentElement *> *elements;
@property(nonatomic, readonly) NSDate *date;
@end

@interface SSScreenshotAssetManagerPhotoLibraryBackend : NSObject
@property(nonatomic, readonly) PHPhotoLibrary *photoLibrary;
@end

@interface PHFetchOptions (ShotSort)
- (void)setPhotoLibrary:(PHPhotoLibrary *)library;
@end

typedef void (^RegistrationHandler)(NSString *, NSError *);
static dispatch_queue_t albumQueue;
static BOOL inSpringBoard;
static NSString *captureBundle;
static NSDate *captureDate;

// Prefer the focused app in the display layout captured with the screenshot.
static void rememberLayout(SSEnvironmentDescription *environment) {
    NSString *selected = nil;
    for (SSEnvironmentElement *element in environment.elements) {
        if (![element isKindOfClass:NSClassFromString(@"SSEnvironmentElement")]) continue;
        NSString *bundle = element.bundleIdentifier;
        if (!bundle.length || element.isAppLauncher || [bundle isEqualToString:@"com.apple.springboard"]) continue;
        if (!selected || element.hasKeyboardFocus) selected = bundle;
        if (element.hasKeyboardFocus) break;
    }
    @synchronized (albumQueue) {
        captureBundle = [selected copy];
        captureDate = environment.date ?: [NSDate date];
    }
}

%hook SSEnvironmentDescription
- (void)takeElementsFromDisplayLayout:(id)layout {
    %orig;
    rememberLayout(self);
}
- (instancetype)initWithXPCDictionary:(id)dictionary {
    SSEnvironmentDescription *result = %orig;
    if (result) rememberLayout(result);
    return result;
}
%end

static NSString *currentBundle(void) {
    @synchronized (albumQueue) {
        if (captureBundle && fabs(captureDate.timeIntervalSinceNow) < 2.0) return captureBundle;
    }
    if (!inSpringBoard) return CFBridgingRelease(SBSCopyFrontmostApplicationDisplayIdentifier());
    if (![NSThread isMainThread]) return nil;
    UIApplication *app = UIApplication.sharedApplication;
    if (![app respondsToSelector:@selector(_accessibilityFrontMostApplication)]) return nil;
    id front = [app _accessibilityFrontMostApplication];
    return [front respondsToSelector:@selector(bundleIdentifier)] ? [front bundleIdentifier] : nil;
}

static PHFetchOptions *fetchOptions(PHPhotoLibrary *library) {
    PHFetchOptions *options = [PHFetchOptions new];
    if ([options respondsToSelector:@selector(setPhotoLibrary:)]) [options setPhotoLibrary:library];
    return options;
}

// Serialize both the lookup and the commit so bursts reuse the first album.
static void fileScreenshot(PHPhotoLibrary *library, NSString *identifier, NSString *title, int attempt) {
    PHAsset *asset = [PHAsset fetchAssetsWithLocalIdentifiers:@[identifier]
                                                     options:fetchOptions(library)].firstObject;
    if (!asset) {
        if (attempt < 3) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (1 << attempt) * NSEC_PER_SEC), albumQueue, ^{
                fileScreenshot(library, identifier, title, attempt + 1);
            });
        } else {
            NSLog(@"[ShotSort] Saved asset unavailable");
        }
        return;
    }
    PHFetchOptions *options = fetchOptions(library);
    options.predicate = [NSPredicate predicateWithFormat:@"title == %@", title];
    PHAssetCollection *album = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum
        subtype:PHAssetCollectionSubtypeAlbumRegular options:options].firstObject;
    NSError *error = nil;
    BOOL ok = [library performChangesAndWait:^{
        PHAssetCollectionChangeRequest *request = album
            ? [PHAssetCollectionChangeRequest changeRequestForAssetCollection:album]
            : [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:title];
        [request addAssets:@[asset]];
    } error:&error];
    if (!ok) NSLog(@"[ShotSort] Album write failed: %@", error);
}

%hook SSScreenshotAssetManagerPhotoLibraryBackend
- (void)registerEntryWithImage:(UIImage *)image options:(id)options identifierHandler:(RegistrationHandler)handler {
    NSString *bundle = currentBundle();
    PHPhotoLibrary *library = self.photoLibrary;
    RegistrationHandler wrapped = ^(NSString *identifier, NSError *error) {
        if (handler) handler(identifier, error);
        if (error || !identifier.length || !library) return;
        dispatch_async(albumQueue, ^{
            NSString *name = @"主屏幕";
            if (bundle.length && ![bundle isEqualToString:@"com.apple.springboard"]) {
                name = [[NSClassFromString(@"LSApplicationProxy") applicationProxyForIdentifier:bundle] localizedName];
                if (!name.length) name = bundle;
            }
            NSString *title = [name stringByAppendingString:@"-Screenshot"];
            fileScreenshot(library, identifier, title, 0);
        });
    };
    %orig(image, options, wrapped);
}
%end

%ctor {
    @autoreleasepool {
        inSpringBoard = [NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"];
        albumQueue = dispatch_queue_create("com.8dcool.shotsort", DISPATCH_QUEUE_SERIAL);
        %init;
    }
}
