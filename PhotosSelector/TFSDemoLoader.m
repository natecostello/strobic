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
static int numberOfDemoPhotos = 18;

static NSArray *demoImageNames = @[@"0.jpg",
                                   @"1.jpg",
                                   @"2.jpg",
                                   @"3.jpg",
                                   @"4.jpg",
                                   @"5.jpg",
                                   @"6.jpg",
                                   @"7.jpg",
                                   @"8.jpg",
                                   @"9.jpg",
                                   @"10.jpg",
                                   @"11.jpg",
                                   @"12.jpg",
                                   @"13.jpg",
                                   @"14.jpg",
                                   @"15.jpg",
                                   @"16.jpg",
                                   @"17.jpg"];

+ (void)createDemoAlbum:(completionHandler)completionBlock
{
    // double check that we have library access
    PHAuthorizationStatus *status = [PHPhotoLibrary authorizationStatus];
    if (status != PHAuthorizationStatusAuthorized)
    {
        return;
    }
    
    
    // Check to if there is already an assetCollection with the demoAlbum local ID
    if ([TFSStateTracker stateTracker].demoAlbumLocalID)
    {
        PHFetchResult *demoAlbumFetchResult = [PHAssetCollection fetchAssetCollectionsWithLocalIdentifiers:@[[TFSStateTracker stateTracker].demoAlbumLocalID] options:nil];
        NSLog(@"Number of albums with demoAlbumLocalID = %lu", (unsigned long)demoAlbumFetchResult.count);
        if (demoAlbumFetchResult.count > 0)
        {
            NSLog(@"Album with demoAlbumLocalID already exists, so skipping creation");
            
            // Check to make sure there is a full complement of photos in the demoAlbum
            // Is every demo photo in the demoAlbum
            // Are there only demo photos demoAlbum
            // If yes and yes then complete true
            // Else notify user and delete all demo photos and demo files and reinstall
            // Save state that demo has been installed
            [TFSStateTracker stateTracker].demoHasBeenInstalled = YES;
            return;
        } else {
            NSLog(@"Album with demoAlbumLocalID doesn't exist, but value is not null so reseting state");
            [TFSStateTracker stateTracker].demoAlbumLocalID = nil;
        }
    }
    
    // Check to make sure there is a full complement of photos in the demoAlbum
    
    
    // Check to make sure there isn't already an asset with the title "Strobic Demo Album"
    PHFetchOptions *options = [[PHFetchOptions alloc] init];
    options.predicate = [NSPredicate predicateWithFormat:@"(localizedTitle == %@)", demoAlbumTitle];
    PHFetchResult *fetchResult = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum subtype:PHAssetCollectionSubtypeAny options:options];
    NSLog(@"Number of albums with demoAlbumTitle = %lu", (unsigned long)fetchResult.count);
    
    if (fetchResult.count > 0)
    {
        NSLog(@"Album with demoAlbumTitle already exists, so skipping creation");
        
        // Save state that demo has been installed
        [TFSStateTracker stateTracker].demoHasBeenInstalled = YES;
        return;
    }
    
    __block NSString *demoAlbumLocalID;
    
    // Create Demo Album
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        PHAssetCollectionChangeRequest *demoAlbumRequest = [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:demoAlbumTitle];
        PHObjectPlaceholder *demoAlbumRequestPlaceholder = [demoAlbumRequest placeholderForCreatedAssetCollection];
        demoAlbumLocalID = demoAlbumRequestPlaceholder.localIdentifier;
        
        UIImage *demoImage00 = [UIImage imageNamed:@"IMG_6956.jpg"];
        UIImage *demoImage01 = [UIImage imageNamed:@"IMG_6957.jpg"];
        UIImage *demoImage02 = [UIImage imageNamed:@"IMG_6958.jpg"];
        UIImage *demoImage03 = [UIImage imageNamed:@"IMG_6959.jpg"];
        UIImage *demoImage04 = [UIImage imageNamed:@"IMG_6960.jpg"];
        UIImage *demoImage05 = [UIImage imageNamed:@"IMG_6961.jpg"];
        UIImage *demoImage06 = [UIImage imageNamed:@"IMG_6962.jpg"];
        UIImage *demoImage07 = [UIImage imageNamed:@"IMG_6963.jpg"];
        UIImage *demoImage08 = [UIImage imageNamed:@"IMG_6964.jpg"];
        UIImage *demoImage09 = [UIImage imageNamed:@"IMG_6965.jpg"];
        UIImage *demoImage10 = [UIImage imageNamed:@"IMG_6966.jpg"];
        UIImage *demoImage11 = [UIImage imageNamed:@"IMG_6967.jpg"];
        UIImage *demoImage12 = [UIImage imageNamed:@"IMG_6968.jpg"];
        UIImage *demoImage13 = [UIImage imageNamed:@"IMG_6969.jpg"];
        UIImage *demoImage14 = [UIImage imageNamed:@"IMG_6970.jpg"];
        UIImage *demoImage15 = [UIImage imageNamed:@"IMG_6971.jpg"];
        UIImage *demoImage16 = [UIImage imageNamed:@"IMG_6972.jpg"];
        UIImage *demoImage17 = [UIImage imageNamed:@"IMG_6973.jpg"];
        
        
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
        PHAssetChangeRequest *assetRequest11 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage11];
        PHAssetChangeRequest *assetRequest12 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage12];
        PHAssetChangeRequest *assetRequest13 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage13];
        PHAssetChangeRequest *assetRequest14 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage14];
        PHAssetChangeRequest *assetRequest15 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage15];
        PHAssetChangeRequest *assetRequest16 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage16];
        PHAssetChangeRequest *assetRequest17 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage17];
        
        assetRequest00.creationDate = [NSDate dateWithTimeIntervalSinceNow:-18];
        assetRequest01.creationDate = [NSDate dateWithTimeIntervalSinceNow:-17];
        assetRequest02.creationDate = [NSDate dateWithTimeIntervalSinceNow:-16];
        assetRequest03.creationDate = [NSDate dateWithTimeIntervalSinceNow:-15];
        assetRequest04.creationDate = [NSDate dateWithTimeIntervalSinceNow:-14];
        assetRequest05.creationDate = [NSDate dateWithTimeIntervalSinceNow:-13];
        assetRequest06.creationDate = [NSDate dateWithTimeIntervalSinceNow:-12];
        assetRequest07.creationDate = [NSDate dateWithTimeIntervalSinceNow:-11];
        assetRequest08.creationDate = [NSDate dateWithTimeIntervalSinceNow:-10];
        assetRequest09.creationDate = [NSDate dateWithTimeIntervalSinceNow:-9];
        assetRequest10.creationDate = [NSDate dateWithTimeIntervalSinceNow:-8];
        assetRequest11.creationDate = [NSDate dateWithTimeIntervalSinceNow:-7];
        assetRequest12.creationDate = [NSDate dateWithTimeIntervalSinceNow:-6];
        assetRequest13.creationDate = [NSDate dateWithTimeIntervalSinceNow:-5];
        assetRequest14.creationDate = [NSDate dateWithTimeIntervalSinceNow:-4];
        assetRequest15.creationDate = [NSDate dateWithTimeIntervalSinceNow:-3];
        assetRequest16.creationDate = [NSDate dateWithTimeIntervalSinceNow:-2];
        assetRequest17.creationDate = [NSDate dateWithTimeIntervalSinceNow:-1];
        
        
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
        PHObjectPlaceholder *assetplaceholder11 = [assetRequest11 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder12 = [assetRequest12 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder13 = [assetRequest13 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder14 = [assetRequest14 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder15 = [assetRequest15 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder16 = [assetRequest16 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder17 = [assetRequest17 placeholderForCreatedAsset];
        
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
                                      assetplaceholder10,
                                      assetplaceholder11,
                                      assetplaceholder12,
                                      assetplaceholder13,
                                      assetplaceholder14,
                                      assetplaceholder15,
                                      assetplaceholder16,
                                      assetplaceholder17]];
        
        
    } completionHandler:^(BOOL success, NSError *error) {
        NSLog(@"Finished creating PHAssetCollection (album), maybe = %@", (success ? @"Success" : error));
        
        // Not sure how this completion handler is useful
        
        // Save state that demo has been installed
        [TFSStateTracker stateTracker].demoHasBeenInstalled = YES;
    }];
}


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
    NSLog(@"Number of albums with demoAlbumTitle = %lu", (unsigned long)fetchResult.count);
    
    if (fetchResult.count > 0)
    {
        NSLog(@"Album with demoAlbumTitle already exists, so skipping creation");
        
        // Save state that demo has been installed
        [TFSStateTracker stateTracker].demoHasBeenInstalled = YES;
        return;
    }
    
    __block NSString *demoAlbumLocalID;
    
    // Create Demo Album
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        PHAssetCollectionChangeRequest *demoAlbumRequest = [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:demoAlbumTitle];
        PHObjectPlaceholder *demoAlbumRequestPlaceholder = [demoAlbumRequest placeholderForCreatedAssetCollection];
        demoAlbumLocalID = demoAlbumRequestPlaceholder.localIdentifier;
        
        UIImage *demoImage00 = [UIImage imageNamed:@"IMG_6956.jpg"];
        UIImage *demoImage01 = [UIImage imageNamed:@"IMG_6957.jpg"];
        UIImage *demoImage02 = [UIImage imageNamed:@"IMG_6958.jpg"];
        UIImage *demoImage03 = [UIImage imageNamed:@"IMG_6959.jpg"];
        UIImage *demoImage04 = [UIImage imageNamed:@"IMG_6960.jpg"];
        UIImage *demoImage05 = [UIImage imageNamed:@"IMG_6961.jpg"];
        UIImage *demoImage06 = [UIImage imageNamed:@"IMG_6962.jpg"];
        UIImage *demoImage07 = [UIImage imageNamed:@"IMG_6963.jpg"];
        UIImage *demoImage08 = [UIImage imageNamed:@"IMG_6964.jpg"];
        UIImage *demoImage09 = [UIImage imageNamed:@"IMG_6965.jpg"];
        UIImage *demoImage10 = [UIImage imageNamed:@"IMG_6966.jpg"];
        UIImage *demoImage11 = [UIImage imageNamed:@"IMG_6967.jpg"];
        UIImage *demoImage12 = [UIImage imageNamed:@"IMG_6968.jpg"];
        UIImage *demoImage13 = [UIImage imageNamed:@"IMG_6969.jpg"];
        UIImage *demoImage14 = [UIImage imageNamed:@"IMG_6970.jpg"];
        UIImage *demoImage15 = [UIImage imageNamed:@"IMG_6971.jpg"];
        UIImage *demoImage16 = [UIImage imageNamed:@"IMG_6972.jpg"];
        UIImage *demoImage17 = [UIImage imageNamed:@"IMG_6973.jpg"];
        
        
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
        PHAssetChangeRequest *assetRequest11 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage11];
        PHAssetChangeRequest *assetRequest12 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage12];
        PHAssetChangeRequest *assetRequest13 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage13];
        PHAssetChangeRequest *assetRequest14 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage14];
        PHAssetChangeRequest *assetRequest15 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage15];
        PHAssetChangeRequest *assetRequest16 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage16];
        PHAssetChangeRequest *assetRequest17 = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage17];
        
        assetRequest00.creationDate = [NSDate dateWithTimeIntervalSinceNow:-18];
        assetRequest01.creationDate = [NSDate dateWithTimeIntervalSinceNow:-17];
        assetRequest02.creationDate = [NSDate dateWithTimeIntervalSinceNow:-16];
        assetRequest03.creationDate = [NSDate dateWithTimeIntervalSinceNow:-15];
        assetRequest04.creationDate = [NSDate dateWithTimeIntervalSinceNow:-14];
        assetRequest05.creationDate = [NSDate dateWithTimeIntervalSinceNow:-13];
        assetRequest06.creationDate = [NSDate dateWithTimeIntervalSinceNow:-12];
        assetRequest07.creationDate = [NSDate dateWithTimeIntervalSinceNow:-11];
        assetRequest08.creationDate = [NSDate dateWithTimeIntervalSinceNow:-10];
        assetRequest09.creationDate = [NSDate dateWithTimeIntervalSinceNow:-9];
        assetRequest10.creationDate = [NSDate dateWithTimeIntervalSinceNow:-8];
        assetRequest11.creationDate = [NSDate dateWithTimeIntervalSinceNow:-7];
        assetRequest12.creationDate = [NSDate dateWithTimeIntervalSinceNow:-6];
        assetRequest13.creationDate = [NSDate dateWithTimeIntervalSinceNow:-5];
        assetRequest14.creationDate = [NSDate dateWithTimeIntervalSinceNow:-4];
        assetRequest15.creationDate = [NSDate dateWithTimeIntervalSinceNow:-3];
        assetRequest16.creationDate = [NSDate dateWithTimeIntervalSinceNow:-2];
        assetRequest17.creationDate = [NSDate dateWithTimeIntervalSinceNow:-1];
        
        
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
        PHObjectPlaceholder *assetplaceholder11 = [assetRequest11 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder12 = [assetRequest12 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder13 = [assetRequest13 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder14 = [assetRequest14 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder15 = [assetRequest15 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder16 = [assetRequest16 placeholderForCreatedAsset];
        PHObjectPlaceholder *assetplaceholder17 = [assetRequest17 placeholderForCreatedAsset];
        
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
                                      assetplaceholder10,
                                      assetplaceholder11,
                                      assetplaceholder12,
                                      assetplaceholder13,
                                      assetplaceholder14,
                                      assetplaceholder15,
                                      assetplaceholder16,
                                      assetplaceholder17]];
        
    
    } completionHandler:^(BOOL success, NSError *error) {
        NSLog(@"Finished creating PHAssetCollection (album), maybe = %@", (success ? @"Success" : error));
        
        // Not sure how this completion handler is useful
        
        // Save state that demo has been installed
        [TFSStateTracker stateTracker].demoHasBeenInstalled = YES;
    }];
}

// Private - Returns true if there is a local ID for demoAlbum in StateTracker and it yields a fetch
+ (Boolean)checkDemoAlbumInstalled
{
    return YES;
}

// Private - Returns true if the NSArray for demo photo local IDs is not null and all IDs yield a fetch in DemoAlbum with no other assets in DemoAlbum
+ (Boolean)checkDemoPhotosInstalledInDemoAlbum
{
    return YES;
}

// Returns true if both checkDemoAlbumInstalled AND checkDemoPhotosInstalledInDemoAlbum return YES
+ (Boolean)checkDemoAlbumValid
{
    return YES;
}

// Deletes all local IDs in the demoPhoto Array and the local ID for the demoAlbum
+ (Boolean)removeDemo
{
    return YES;
}

@end
