//
//  TFSPhotoStore.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/6/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <Photos/Photos.h>

@interface TFSPhotoStore : NSObject

@property (nonatomic) NSUInteger count;
//@property (atomic) Boolean downloadComplete; // Only used by TFSUtility
//@property (atomic) double downloadProgress; // Only used by TFSUtility

+ (instancetype)photoStore;

- (void)setPHAssets:(NSArray *)assets;
- (CIImage *)scaledImageAtIndex:(NSUInteger)index scaleFactor:(NSNumber *)scaleFactor;
- (CIImage *)imageAtIndex:(NSUInteger)index;
- (UIImage *)thumbnailAtIndex:(NSUInteger)index thumbnailSize:(CGSize)size;
- (void)cacheImages;

- (BOOL)saveAssets; //archiving function

@end
