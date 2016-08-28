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
#import "TSSize.h"
#import "TSTranslationMatrix.h"
#import "TSImageCorners.h"

@interface TFSUtility : NSObject

//Temporary figure out how to get rid of
@property (nonatomic) UIImage *testImage;

- (void)callFirstForSetup;
- (void)computeWarpedCornersNoPersistence;
- (void)computeWarpedCornersTwoStageNoPersistence;
- (void)computeWarpedCornersTwoStageOneNoPersistence;
- (void)computeWarpedCornersTwoStageTwoNoPersistence;
- (void)averageAllImagesNoPersistence;
- (void)computeMaxDifferenceImageNoPersistance;
- (void)computeMaxDifferenceTranImageNoPersistance;
- (void)computeMaxDifferenceVariableTranImageNoPersistance;

@end
