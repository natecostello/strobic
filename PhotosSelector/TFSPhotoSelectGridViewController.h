//
//  TFSPhotoSelectGridViewController.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/18/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <UIKit/UIKit.h>
@import Photos;

@interface TFSPhotoSelectGridViewController : UICollectionViewController <UIViewControllerRestoration>

@property (nonatomic, strong) PHFetchResult *assetsFetchResults;
@property (nonatomic, strong) PHAssetCollection *assetCollection;
@property (nonatomic, strong) PHAsset *burstAsset;

@end
