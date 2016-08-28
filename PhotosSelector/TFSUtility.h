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
//#import "TSSize.h"
//#import "TSTranslationMatrix.h"
//#import "TSImageCorners.h"

@interface TFSUtility : NSObject

//TODO:Temporary figure out how to get rid of
@property (nonatomic) UIImage *testImage;
@property (nonatomic, readonly) Boolean warpedCornersComplete;

@property (nonatomic) NSNumber *startOpacity;
@property (nonatomic) NSNumber *endOpacity;
@property (nonatomic) NSNumber *threshold;
@property (nonatomic) NSNumber *displayResolution;
@property (nonatomic) NSArray *selectedImageIndexes;
@property (nonatomic) Boolean highContrastRegistration;

@property (nonatomic, readonly) CIImage *displayResolutionImage;
@property (nonatomic, readonly) CIImage *fullResolutionImage;


+ (instancetype)utility;
- (void)update;


//TODO: Make these all go away
- (void)computeWarpedCornersNoPersistence;
- (void)computeWarpedCornersTwoStageNoPersistence;
- (void)computeWarpedCornersTwoStageOneNoPersistence;
- (void)computeWarpedCornersTwoStageTwoNoPersistence;
- (void)averageAllImagesNoPersistence;
- (void)computeMaxDifferenceImageNoPersistance;
- (void)computeMaxDifferenceTranImageNoPersistance;
- (void)computeMaxDifferenceVariableTranImageNoPersistance;

//TODO: Replace above with these
- (void)computeWarpedCorners;
- (void)averageAllImagesForDisplayResolution;
- (void)averageAllImagesForFullResolution;
- (void)computeMaxDifferenceForDisplayResolution;
- (void)computeMaxDifferenceForFullResolution;

@end
