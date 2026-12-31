#import <Photos/Photos.h>
#import "Match.h"

// Called only with an explicit Photos grant. No image data leaves the device.
typedef void (^SSStatus)(NSString *message);
static void SSFile(NSString *name, NSTimeInterval timestamp, SSStatus report) {
    static dispatch_queue_t queue;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ queue = dispatch_queue_create("com.8dcool.shotsort.photos", DISPATCH_QUEUE_SERIAL); });
    if (!name.length || name.length > 128 || !isfinite(timestamp) ||
        fabs(NSDate.date.timeIntervalSince1970 - timestamp) > 60) {
        report(@"无效或过期的截图事件 / Invalid or expired capture");
        return;
    }
    NSString *title = [name stringByAppendingString:@"-Screenshot"];
    dispatch_async(queue, ^{
        static NSMutableDictionary<NSString *, NSDate *> *handled;
        if (!handled) handled = [NSMutableDictionary dictionary];
        for (NSString *key in handled.allKeys)
            if (handled[key].timeIntervalSinceNow < -120) [handled removeObjectForKey:key];
        PHFetchOptions *options = [PHFetchOptions new];
        options.predicate = [NSPredicate predicateWithFormat:@"creationDate >= %@ AND creationDate <= %@",
            [NSDate dateWithTimeIntervalSince1970:timestamp-1.5], [NSDate dateWithTimeIntervalSince1970:timestamp+1.5]];
        PHAsset *shot = nil;
        // Allow time for the screenshot sheet to finish saving. Never block the main thread.
        for (int i=0; i<16 && !shot; i++) {
            @autoreleasepool {
                if (i) [NSThread sleepForTimeInterval:0.8];
                if ([PHPhotoLibrary authorizationStatusForAccessLevel:PHAccessLevelReadWrite] != PHAuthorizationStatusAuthorized) {
                    report(@"需要照片完整访问权限 / Full Photos access required");
                    return;
                }
                PHFetchResult<PHAsset *> *assets = [PHAsset fetchAssetsWithMediaType:PHAssetMediaTypeImage options:options];
                SSMatch match = SSStart();
                for (NSUInteger j=0; j<assets.count; j++) {
                    PHAsset *a = assets[j];
                    if ((a.mediaSubtypes & PHAssetMediaSubtypePhotoScreenshot) && a.creationDate)
                        SSConsider(&match, a.creationDate.timeIntervalSince1970-timestamp, j);
                }
                if (match.index >= 0 && SSResult(match) < 0) {
                    report(@"截图时间接近，已跳过 / Ambiguous screenshots");
                    return;
                }
                if (SSResult(match) >= 0) shot = assets[match.index];
            }
        }
        if (!shot) { report(@"未找到匹配截图 / No matching screenshot"); return; }
        if (handled[shot.localIdentifier]) { report(@"已处理 / Already filed"); return; }
        PHFetchOptions *albums = [PHFetchOptions new];
        albums.predicate = [NSPredicate predicateWithFormat:@"title == %@", title];
        PHAssetCollection *album = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum
            subtype:PHAssetCollectionSubtypeAlbumRegular options:albums].firstObject;
        NSError *error = nil;
        __block BOOL requested = NO;
        BOOL success = [PHPhotoLibrary.sharedPhotoLibrary performChangesAndWait:^{
            PHAssetCollectionChangeRequest *request = album ?
                [PHAssetCollectionChangeRequest changeRequestForAssetCollection:album] :
                [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:title];
            if (request) { [request addAssets:@[shot]]; requested = YES; }
        } error:&error];
        if (success && requested) {
            handled[shot.localIdentifier] = NSDate.date;
            report(@"已加入相簿 / Screenshot filed");
        } else report(error.localizedDescription ?: @"写入失败 / Album write failed");
    });
}
