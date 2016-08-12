//
//  TSUtilityNP.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/10/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TSUtilityNP.h"
#import "UIImage+OpenCV.h"
#import "UIImage+Rotate.h"
#import <opencv2/opencv.hpp>
#import "stamping.hpp"
#import "TSHomography.h"
#import "TSSize.h"
#import "TSTranslationMatrix.h"
#import "CIImage+OpenCV.h"
#import "TSCountNonBlackFilter.h"
#import "TSMultiplyImagesFilter.h"
#import "TSAddImagesFilter.h"
#import "TSImageCorners.h"
#import "TFSPhotoStore.h"

@interface TSUtilityNP ()

@property (nonatomic) NSArray *imageIndexes; // array of NSUIntegers
@property (nonatomic) NSUInteger keyImageIndex;
@property (nonatomic) NSArray *selectedImageIndexes; // array of NSUIntegers
@property (nonatomic) CIImage *averageImage;
@property (nonatomic) CIImage *diffImage;
@property (nonatomic) NSMutableArray *warpedCorners;  // array of TSImageCorners (unscaled)

@property (nonatomic) NSNumber *scaleFactor; //TODO: Rename to workingScaleFactor
@property (nonatomic) NSNumber *finalScaleFactor;

@end

@implementation TSUtilityNP

// OpenCV parameters
static double lowe_ratio = 0.5;
static int norm_type = cv::NORM_HAMMING;
static double repro_threshold = 0.9;

// Image parameters
static int workingResolution = 600000; // images res for feature extraction
static int finalResolution; // images res for final processing

+ (TSImageCorners *)rect2Corners:(CGRect)rect
{
    TSImageCorners *corners = [[TSImageCorners alloc] init];
    corners.bottomLeft = [CIVector vectorWithCGPoint:rect.origin];
    corners.bottomRight = [CIVector vectorWithX:rect.origin.x + rect.size.width Y:rect.origin.y];
    corners.topLeft = [CIVector vectorWithX:rect.origin.x Y:rect.origin.y + rect.size.height];
    corners.topRight = [CIVector vectorWithX:rect.origin.x + rect.size.width
                                           Y:rect.origin.y + rect.size.height];
    
    return corners;
}

+ (TSImageCorners *)struct2Corners:(CVQuad)corners
{
    TSImageCorners *cs = [[TSImageCorners alloc] init];
    cs.bottomLeft = [CIVector vectorWithX:corners.bottomLeft.x Y:corners.bottomLeft.y];
    cs.bottomRight = [CIVector vectorWithX:corners.bottomRight.x Y:corners.bottomRight.y];
    cs.topLeft = [CIVector vectorWithX:corners.topLeft.x Y:corners.topLeft.y];
    cs.topRight = [CIVector vectorWithX:corners.topRight.x Y:corners.topRight.y];
    return cs;
}

+ (CVQuad)corners2Struct:(TSImageCorners *)corners
{
    CVQuad cs;
    cs.bottomLeft = cv::Point2d(corners.bottomLeft.X, corners.bottomLeft.Y);
    cs.bottomRight = cv::Point2d(corners.bottomRight.X, corners.bottomRight.Y);
    cs.topLeft = cv::Point2d(corners.topLeft.X, corners.topLeft.Y);
    cs.topRight = cv::Point2d(corners.topRight.X, corners.topRight.Y);
    return cs;
}


//TODO: Conider migrating to init (and initing with photostore)
- (void)computeScaleFactor
{
    @autoreleasepool {
        CIImage *image = [[TFSPhotoStore photoStore] imageAtIndex:self.keyImageIndex];
        int fullResolution = image.extent.size.width * image.extent.size.height;
        self.scaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, workingResolution)];
        NSLog(@"The resize factor is %@", self.scaleFactor);
    }
}

//TODO: Consider migrating to init (and initing with photostore as designated)
- (void)allocateWarpedCorners
{
    self.warpedCorners = [[NSMutableArray alloc] init];
    
    for (int i = 0; i < [TFSPhotoStore photoStore].count; i++)
    {
        [self.warpedCorners addObject:[NSNull null]];
    }
}

//TODO: need to initialize/populate self.imageIndexes and whatnot

- (void)computeWarpedCornersNoPersistence
{
    
    @autoreleasepool {
        // Allocate semi-persistant/reused structures
        CIImage *workingCIImage;
        cv::Mat key_image_descriptors;
        std::vector<cv::KeyPoint> key_image_keypoints;
        
        // Process keyImage
        @autoreleasepool {
            workingCIImage = [[TFSPhotoStore photoStore] scaledImageAtIndex:self.keyImageIndex
                                                                scaleFactor:self.scaleFactor];
            TSImageCorners *keyImageCorners = [TSUtilityNP rect2Corners:workingCIImage.extent];
            
            self.warpedCorners[self.keyImageIndex] = [TSImageCorners unscaleCorners:keyImageCorners
                                                                        scaleFactor:self.scaleFactor];
            
            cv::Mat ppKeyImageMat;
            ppKeyImageMat = [workingCIImage CVMat3];
            ppKeyImageMat = preprocessImage(ppKeyImageMat);
            
            computeKeyPointsAndDescriptors_AKAZE(ppKeyImageMat, key_image_keypoints, key_image_descriptors);
            
            //test to remove memory usage
            workingCIImage = nil;
            ppKeyImageMat.release();
            
        }
        
        // Iterate through the (non-key) images:
        for (NSNumber *index in self.imageIndexes)
        {
            int i = (int)[index integerValue];
            if (i == self.keyImageIndex)
            {
                continue;
            }
            @autoreleasepool {
                
                workingCIImage = [[TFSPhotoStore photoStore] scaledImageAtIndex:i
                                                                    scaleFactor:self.scaleFactor];
                // get corners (and unscale)
                TSImageCorners *corners = [TSUtilityNP rect2Corners:workingCIImage.extent];
                corners = [TSImageCorners unscaleCorners:corners
                                             scaleFactor:self.scaleFactor];
                
                //  convert to Mat
                //  preprocess
                cv::Mat ppImageMat;
                ppImageMat = [workingCIImage CVMat3];
                
                ppImageMat = preprocessImage(ppImageMat);
                
                //  compute key points and descriptors
                std::vector<cv::KeyPoint> img_scaled_keypoints;
                cv::Mat img_scaled_descriptors;
                computeKeyPointsAndDescriptors_AKAZE(ppImageMat, img_scaled_keypoints, img_scaled_descriptors);
                
                //  match features
                std::vector<cv::DMatch> matches;
                matchFeatures(key_image_descriptors, img_scaled_descriptors, matches, lowe_ratio, norm_type);
                
                //  correspond points
                std::vector<cv::Point2f> corr_points_key_image;
                std::vector<cv::Point2f> corr_points_image;
                correspondPoints(key_image_keypoints, img_scaled_keypoints, matches, corr_points_key_image, corr_points_image);
                
                //  get Homography
                cv::Mat img_homography;
                img_homography = findHomography(corr_points_image, corr_points_key_image, cv::RANSAC, repro_threshold);
                
                // compute homographies for full size images to full size key image
                
                cv::Mat up_matrix;
                cv::Mat down_matrix;
                
                computeScalingUpMatrix([self.scaleFactor doubleValue], up_matrix);
                computeScalingDownMatrix([self.scaleFactor doubleValue], down_matrix);
                
                cv::Mat full_homography;
                computeFullSizeHomography(up_matrix, down_matrix, img_homography, full_homography);
                
                //  get WarpedCorners
                CVQuad cvCorners = [TSUtilityNP corners2Struct:corners];
                cvCorners = warpCorners(cvCorners, full_homography);
                corners = [TSUtilityNP struct2Corners:cvCorners];
                
                if (!self.warpedCorners){
                    self.warpedCorners = [[NSMutableArray alloc] init];
                }
                
                [self.warpedCorners addObject:corners];
                
                //TODO: Look into purging and releasing some stuff
            }
        }
    }
}
@end
