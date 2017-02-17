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

//TODO: Make singleton TFSDemoLoader
+ (void)createDemo
{
    
}

+ (void)createAlbum
{
    // Check to make sure there isn't already an asset with the title "Strobic Demo Album"
    
    __block NSString *demoAlbumLocalID;
    
    // Create Demo Album
    // TODO: Test if neame is already taken
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        PHAssetCollectionChangeRequest *demoAlbumRequest = [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:@"Strobic Demo Album"];
        PHObjectPlaceholder *demoAlbumRequestPlaceholder = [demoAlbumRequest placeholderForCreatedAssetCollection];
        demoAlbumLocalID = demoAlbumRequestPlaceholder.localIdentifier;
    
    } completionHandler:^(BOOL success, NSError *error) {
        NSLog(@"Finished creating PHAssetCollection (album), maybe = %@", (success ? @"Success" : error));
        
        // Not sure how this completion handler is useful
        
        // Save the localID for later checking and set that it has been installed
        [TFSStateTracker stateTracker].demoAlbumLocalIdentifier = demoAlbumLocalID;
        [TFSStateTracker stateTracker].demoHasBeenInstalled = YES;
    }];
    
    // Add image
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        
        //TODO: Swap these for the real photos
        UIImage *demoImage = [UIImage imageNamed:@"f15.png"];
        
        PHAssetChangeRequest *assetRequest = [PHAssetChangeRequest creationRequestForAssetFromImage:demoImage];
        PHObjectPlaceholder *assetplaceholder = [assetRequest placeholderForCreatedAsset];
        
        PHAssetCollection *demoAlbum = [[PHAssetCollection fetchAssetCollectionsWithLocalIdentifiers:@[demoAlbumLocalID] options:nil] firstObject];
        
        PHAssetCollectionChangeRequest *demoAlbumChangeRequest = [PHAssetCollectionChangeRequest changeRequestForAssetCollection:demoAlbum];
        
        [demoAlbumChangeRequest addAssets:@[assetplaceholder]];
        
    } completionHandler:^(BOOL success, NSError *error) {
        NSLog(@"Finished adding PHAsset (f15), maybe = %@", (success ? @"Success" : error));
    }];
}

- (void)loadPhotos
{

}

@end
