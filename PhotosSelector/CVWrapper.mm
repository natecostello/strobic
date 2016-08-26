//
//  CVWrapper.m
//  CVOpenTemplate
//
//  Created by Washe on 02/01/2013.
//  Copyright (c) 2013 foundry. All rights reserved.
//

#import "CVWrapper.h"
#import "UIImage+OpenCV.h"
#import "stitching.h"
#import "UIImage+Rotate.h"
#import "stamping.hpp"
#import "TSUtility.h"
#import "TFSPhotoStore.h"
#import "TSUtilityNP.h"


@implementation CVWrapper



//+ (UIImage*) processWithArrayTS:(NSArray*)imageArray
//{
//    TSUtility *util = [[TSUtility alloc] init];
//    
//    int i = 0;
//    for (UIImage *image in imageArray){
//        if (i == 1){
//            [util addKeyUIImage:image];
//        } else {
//            [util addUIImage:image];
//        }
//        i++;
//    }
//    
//    i = 0;
//    for (UIImage *image in imageArray){
//        if (i == 1){
//            [util addKeyCIImage:[[CIImage alloc] initWithCGImage:image.CGImage]];
//        } else {
//            [util addCIImage:[[CIImage alloc] initWithCGImage:image.CGImage]];
//        }
//        i++;
//    }
//
//    [util computeWarpedCorners];
//    [util warpImages];
//    [util averageAllImages];
//    [util computeMaxDifferenceImage];
//    
//    NSLog(@"TSUtility portion complete");
//    return util.testImage;
//}

+ (UIImage *) processWithPhotoStoreTS
{
    TSUtility *util = [[TSUtility alloc] init];
    
    TFSPhotoStore *photoStore = [TFSPhotoStore photoStore];
    int numImages = (int)photoStore.count;
    int keyIndex = numImages/2;
    for (int i = 0; i < numImages; i++)
    {
        CIImage *image;
        if (i == keyIndex){
            image = [photoStore imageAtIndex:i];
            [util addKeyCIImage:image];
        } else {
            image = [photoStore imageAtIndex:i];
            [util addCIImage:image];
        }
    }
    [util computeWarpedCorners];
    [util warpImages];
    [util averageAllImages];
    [util computeMaxDifferenceImage];
    
    NSLog(@"TSUtility portion complete");
    return util.testImage;
}

+ (UIImage *) processWithPhotoStoreTSNoPersistence
{
    TSUtilityNP *util = [[TSUtilityNP alloc] init];
    [util callFirstForSetup]; //VERY IMPORTANT
    [util computeWarpedCornersNoPersistence];
//    [util computeWarpedCornersTwoStageOneNoPersistence];
//    [util computeWarpedCornersTwoStageTwoNoPersistence];
//    [util computeWarpedCornersTwoStageNoPersistence];
    
    [util averageAllImagesNoPersistence];
//    [util computeMaxDifferenceImageNoPersistance];
//    [util computeMaxDifferenceTranImageNoPersistance];
    [util computeMaxDifferenceVariableTranImageNoPersistance];
    
    NSLog(@"TSUtility portion complete");
    return util.testImage;
}


@end
