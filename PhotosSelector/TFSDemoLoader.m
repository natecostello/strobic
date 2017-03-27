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

@interface TFSDemoLoader ()

@end

@implementation TFSDemoLoader


+ (void)createDemoAssets:(completionHandler)completionBlock
{
    // double check that we have library access
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status != PHAuthorizationStatusAuthorized)
    {
        return;
    }
    
    NSArray *demoImageFileNames = [TFSStateTracker stateTracker].demoImageFileNames;
    NSMutableDictionary *demoImageLocalIDsByFileName = [TFSStateTracker stateTracker].demoImageLocalIDsByFileName;
    NSMutableArray *fileNamesToCreateAssets = [[NSMutableArray alloc] init];
    
    // identify what fileNames need to be added to library
    for (NSString *demoImageFileName in demoImageFileNames)
    {
        // check if that key is in demoImageLocalIDsByFileName
        if ([demoImageLocalIDsByFileName objectForKey:demoImageFileName])
        {
            //if yes check if that localID is NOT fetchable (has not been deleted manually by user)
            NSString *demoImageLocalID = [[TFSStateTracker stateTracker].demoImageLocalIDsByFileName objectForKey:demoImageFileName];
            PHFetchResult *checkFetch = [PHAsset fetchAssetsWithLocalIdentifiers:@[demoImageLocalID] options:nil];
            if (checkFetch.count < 1)
            {
                //if yes remove add key to filenames to create
                [[TFSStateTracker stateTracker].demoImageLocalIDsByFileName removeObjectForKey:demoImageFileName];
                [fileNamesToCreateAssets addObject:demoImageFileName];
            }
        } else {
            // add key to filenames to create
            [fileNamesToCreateAssets addObject:demoImageFileName];
        }
    }
    
    // create PHAssets
    // set timing
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        for (NSString *demoImageFileName in fileNamesToCreateAssets)
        {
            UIImage *demoImage = [UIImage imageNamed:demoImageFileName];
            PHAssetChangeRequest *assetChangeRequest = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage];
            assetChangeRequest.creationDate = [NSDate dateWithTimeIntervalSinceReferenceDate:[[[TFSStateTracker stateTracker].timeByFileName objectForKey:demoImageFileName] integerValue]];
            PHObjectPlaceholder *assetPlaceHolder = [assetChangeRequest placeholderForCreatedAsset];
            [[TFSStateTracker stateTracker].demoImageLocalIDsByFileName setObject:assetPlaceHolder.localIdentifier forKey:demoImageFileName];
            [[TFSStateTracker stateTracker].demoAssetLocalIDs addObject:assetPlaceHolder.localIdentifier];
        }
        
    } completionHandler:^(BOOL success, NSError *error) {
       //NSLog(@"Finished adding demo assets, maybe = %@", (success ? @"Success" : error));
        completionBlock(success);
    }];
}

+ (PHAssetCollection *)retrieveDemoCollection
{
   //NSLog(@"%s", __PRETTY_FUNCTION__);
   //NSLog(@"[TFSStateTracker stateTracker].demoAssetLocalIDs = %@", [TFSStateTracker stateTracker].demoAssetLocalIDs);
    
    NSMutableArray *demoPHAssetArray = [[NSMutableArray alloc] init];
    
    PHFetchResult *demoAssetFetch = [PHAsset fetchAssetsWithLocalIdentifiers:[TFSStateTracker stateTracker].demoAssetLocalIDs options:nil];
    for (PHAsset *asset in demoAssetFetch)
    {
        [demoPHAssetArray addObject:asset];
    }
    
    PHAssetCollection *demoCollection = [PHAssetCollection transientAssetCollectionWithAssets:demoPHAssetArray title:@"Strobic Demo"];
    return demoCollection;
}



@end
