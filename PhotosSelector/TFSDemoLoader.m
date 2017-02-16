//
//  TFSDemoLoader.m
//  cqwnc
//
//  Created by Nathaniel Costello on 2/12/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSDemoLoader.h"
@import Photos;

@implementation TFSDemoLoader

//TODO: Make singleton TFSDemoLoader
+ (void)createDemo
{
    
}

+ (void)createAlbum
{
    __block NSString *demoAlbumLocalID;
    
    // Create Demo Album
    // TODO: Test if neame is already taken
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        PHAssetCollectionChangeRequest *demoAlbumRequest = [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:@"Strobic Demo Album"];
        PHObjectPlaceholder *demoAlbumRequestPlaceholder = [demoAlbumRequest placeholderForCreatedAssetCollection];
        demoAlbumLocalID = demoAlbumRequestPlaceholder.localIdentifier;
    
    } completionHandler:^(BOOL success, NSError *error) {
        NSLog(@"Finished creating PHAssetCollection (album), maybe = %@", (success ? @"Success" : error));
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
