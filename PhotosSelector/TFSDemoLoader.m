//
//  TFSDemoLoader.m
//  cqwnc
//
//  Created by Nathaniel Costello on 2/12/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSDemoLoader.h"
#import "TFSStateTracker.h"

@import Photos;

@implementation TFSDemoLoader

static NSString *demoAlbumTitle = @"Strobic Demo Album";

+ (void)createAlbum
{
    // double check that we have library access
    PHAuthorizationStatus *status = [PHPhotoLibrary authorizationStatus];
    if (status != PHAuthorizationStatusAuthorized)
    {
        return;
    }
    
    // double check that we haven't already done this
    if ([TFSStateTracker stateTracker].demoHasBeenInstalled)
    {
        return;
    }
    
    // Check to make sure there isn't already an asset with the title "Strobic Demo Album"
    PHFetchOptions *options = [[PHFetchOptions alloc] init];
    options.predicate = [NSPredicate predicateWithFormat:@"(localizedTitle == %@)", demoAlbumTitle];
    PHFetchResult *fetchResult = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum subtype:PHAssetCollectionSubtypeAny options:options];
    //NSLog(@"Number of albums with demoAlbumTitle = %lu", (unsigned long)fetchResult.count);
    
    if (fetchResult.count > 0)
    {
        //NSLog(@"Album with demoAlbumTitle already exists, so skipping creation");
        
        // Save state that demo has been installed
        [TFSStateTracker stateTracker].demoHasBeenInstalled = YES;
        return;
    }
    
    __block NSString *demoAlbumLocalID;
    
    // Create Demo Album
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        PHAssetCollectionChangeRequest *demoAlbumRequest = [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:@"Strobic Demo Album"];
        PHObjectPlaceholder *demoAlbumRequestPlaceholder = [demoAlbumRequest placeholderForCreatedAssetCollection];
        demoAlbumLocalID = demoAlbumRequestPlaceholder.localIdentifier;
        
        //TODO: Swap these for the real photos
        UIImage *demoImage00 = [UIImage imageNamed:@"IMG_6884.jpg"];
        UIImage *demoImage01 = [UIImage imageNamed:@"IMG_6886.jpg"];
        UIImage *demoImage02 = [UIImage imageNamed:@"IMG_6888.jpg"];
        UIImage *demoImage03 = [UIImage imageNamed:@"IMG_6890.jpg"];
        UIImage *demoImage04 = [UIImage imageNamed:@"IMG_6892.jpg"];
        UIImage *demoImage05 = [UIImage imageNamed:@"IMG_6894.jpg"];
        UIImage *demoImage06 = [UIImage imageNamed:@"IMG_6896.jpg"];
        UIImage *demoImage07 = [UIImage imageNamed:@"IMG_6898.jpg"];
        UIImage *demoImage08 = [UIImage imageNamed:@"IMG_6900.jpg"];
        UIImage *demoImage09 = [UIImage imageNamed:@"IMG_6902.jpg"];
        UIImage *demoImage10 = [UIImage imageNamed:@"IMG_6904.jpg"];
        
        
        PHAssetChangeRequest *assetRequest00 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage00];
        PHAssetChangeRequest *assetRequest01 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage01];
        PHAssetChangeRequest *assetRequest02 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage02];
        PHAssetChangeRequest *assetRequest03 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage03];
        PHAssetChangeRequest *assetRequest04 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage04];
        PHAssetChangeRequest *assetRequest05 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage05];
        PHAssetChangeRequest *assetRequest06 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage06];
        PHAssetChangeRequest *assetRequest07 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage07];
        PHAssetChangeRequest *assetRequest08 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage08];
        PHAssetChangeRequest *assetRequest09 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage09];
        PHAssetChangeRequest *assetRequest10 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage10];
        
        assetRequest00.creationDate = [NSDate dateWithTimeIntervalSinceNow:-10];
        assetRequest01.creationDate = [NSDate dateWithTimeIntervalSinceNow:-9];
        assetRequest02.creationDate = [NSDate dateWithTimeIntervalSinceNow:-8];
        assetRequest03.creationDate = [NSDate dateWithTimeIntervalSinceNow:-7];
        assetRequest04.creationDate = [NSDate dateWithTimeIntervalSinceNow:-6];
        assetRequest05.creationDate = [NSDate dateWithTimeIntervalSinceNow:-5];
        assetRequest06.creationDate = [NSDate dateWithTimeIntervalSinceNow:-4];
        assetRequest07.creationDate = [NSDate dateWithTimeIntervalSinceNow:-3];
        assetRequest08.creationDate = [NSDate dateWithTimeIntervalSinceNow:-2];
        assetRequest09.creationDate = [NSDate dateWithTimeIntervalSinceNow:-1];
        assetRequest10.creationDate = [NSDate dateWithTimeIntervalSinceNow:0];
        
        
        PHObjectPlaceholder *assetplaceholder00 = [assetRequest00 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder01 = [assetRequest01 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder02 = [assetRequest02 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder03 = [assetRequest03 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder04 = [assetRequest04 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder05 = [assetRequest05 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder06 = [assetRequest06 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder07 = [assetRequest07 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder08 = [assetRequest08 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder09 = [assetRequest09 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder10 = [assetRequest10 placeholderForCreatedAsset];
        
        [demoAlbumRequest addAssets:@[assetplaceholder00,
                                      assetplaceholder01,
                                      assetplaceholder02,
                                      assetplaceholder03,
                                      assetplaceholder04,
                                      assetplaceholder05,
                                      assetplaceholder06,
                                      assetplaceholder07,
                                      assetplaceholder08,
                                      assetplaceholder09,
                                      assetplaceholder10]];
        
    
    } completionHandler:^(BOOL success, NSError *error) {
        //NSLog(@"Finished creating PHAssetCollection (album), maybe = %@", (success ? @"Success" : error));
        
        // Not sure how this completion handler is useful
        
        // Save state that demo has been installed
        [TFSStateTracker stateTracker].demoHasBeenInstalled = YES;
    }];
    
    // Add image
//    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
//        
//        //TODO: Swap these for the real photos
//        UIImage *demoImage = [UIImage imageNamed:@"f15.png"];
//        
//        PHAssetChangeRequest *assetRequest = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage];
//        PHObjectPlaceholder *assetplaceholder = [assetRequest placeholderForCreatedAsset];
//        
//        PHAssetCollection *demoAlbum = [[PHAssetCollection fetchAssetCollectionsWithLocalIdentifiers:@[demoAlbumLocalID] options:nil] firstObject];
//        
//        PHAssetCollectionChangeRequest *demoAlbumChangeRequest = [PHAssetCollectionChangeRequest changeRequestForAssetCollection:demoAlbum];
//        
//        [demoAlbumChangeRequest addAssets:@[assetplaceholder]];
//        
//    } completionHandler:^(BOOL success, NSError *error) {
//        //NSLog(@"Finished adding PHAsset (f15), maybe = %@", (success ? @"Success" : error));
//    }];
}


@end
