//
//  TFSUtility.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/28/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <CoreImage/CoreImage.h>
#import "TFSUtilityProgressUser.h"

//#import "TSSize.h"
//#import "TSTranslationMatrix.h"
//#import "TSImageCorners.h"

@interface TFSUtility : NSObject

@property (nonatomic, readonly) Boolean warpedCornersComplete;

@property (nonatomic) NSNumber *startOpacity;
@property (nonatomic) NSNumber *endOpacity;
@property (nonatomic) NSNumber *threshold;
@property (nonatomic) NSNumber *displayResolution;
@property (nonatomic) NSNumber *outputResolution;

@property (nonatomic, readonly) NSArray *imageIndexes;  // array of NSNumbers
@property (nonatomic, readonly) NSArray *selectedImageIndexes;    // make readonly?
@property (nonatomic) Boolean highContrastRegistration;

@property (nonatomic, readonly) CIImage *displayResolutionImage;
@property (nonatomic, readonly) CIImage *displayResolutionImageInverted;
@property (nonatomic, readonly) CIImage *fullResolutionImage;
@property (nonatomic, readonly) CIImage *outputResolutionImage;

@property (nonatomic, readonly) Boolean validDisplayResolutionImage;
@property (nonatomic, readonly) Boolean validFullResolutionImage;
@property (nonatomic, readonly) Boolean validOutputResolutionImage;

@property (weak) id <TFSUtilityProgressUser> progressUser;

@property (nonatomic, readonly) NSNumber *minimumPhotoNumber;

+ (instancetype)utility;
- (void)update;
- (void)downloadProgress:(double)progress;
- (void)downloadError:(NSError *)error;

- (void)createDisplayResolutionImage;
- (void)createFullResolutionImage;
- (void)createOutputResolutionImage;

- (BOOL)saveUtilityParameters;

- (void)selectImageIndex:(NSInteger)index;
- (void)deselectImageIndex:(NSInteger)index;


@end
