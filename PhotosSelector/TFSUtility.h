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
@property (nonatomic) NSArray *selectedImageIndexes;
@property (nonatomic) Boolean highContrastRegistration;

//@property (nonatomic, readonly) UIImage *displayResolutionImage;
//@property (nonatomic, readonly) UIImage *fullResolutionImage;
@property (nonatomic, readonly) CIImage *displayResolutionImage;
@property (nonatomic, readonly) CIImage *fullResolutionImage;

@property (nonatomic, readonly) Boolean validDisplayResolutionImage;
@property (nonatomic, readonly) Boolean validFullResolutionImage;

@property (weak) id <TFSUtilityProgressUser> progressUser;

@property (nonatomic, readonly) NSNumber *minimumPhotoNumber;

+ (instancetype)utility;
- (void)update;

- (void)createDisplayResolutionImage;
- (void)createFullResolutionImage;

@end
