//
//  TFSBurstSelectGridViewController.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/18/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <UIKit/UIKit.h>
@import Photos;

@interface TFSBurstSelectGridViewController : UICollectionViewController <UIViewControllerRestoration>

@property (nonatomic, strong) PHFetchResult *burstFetchResult;
//@property (nonatomic, strong) PHAssetCollection *burstCollection;

@end
