//
//  TFSUtility.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/28/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSUtility.h"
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


@interface TFSUtility ()

@property (nonatomic) NSArray *imageIndexes; // array of NSNumbers
@property (nonatomic) NSUInteger keyImageIndex;
@property (nonatomic) CIImage *averageImage;
@property (nonatomic) CIImage *diffImage; //TODO: Get rid of this
@property (nonatomic) NSMutableArray *warpedCorners;  // array of TSImageCorners (unscaled)

@property (nonatomic) NSNumber *scaleFactor; //TODO: Rename to workingScaleFactor
@property (nonatomic) NSNumber *displayScaleFactor;
@property (nonatomic) NSNumber *finalScaleFactor;

// repeated from h to create setter for use within this class
@property (nonatomic) Boolean warpedCornersComplete;
@property (nonatomic) CIImage *displayResolutionImage;
@property (nonatomic) CIImage *fullResolutionImage;


@end

@implementation TFSUtility

@synthesize displayResolution = _displayResolution;

// Setter for displayResolution
- (void)setDisplayResolution:(NSNumber *)displayResolution
{
    _displayResolution = displayResolution;
    @autoreleasepool {
        CIImage *image = [[TFSPhotoStore photoStore] imageAtIndex:self.keyImageIndex];
        int fullResolution = image.extent.size.width * image.extent.size.height;
        _displayScaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, (int)[self.displayResolution integerValue])];
        image = nil;
    }
}

// OpenCV parameters
static double lowe_ratio = 0.5;
static int norm_type = cv::NORM_HAMMING;
static double repro_threshold = 0.9;

// Image parameters
static int workingResolution = 600000; // images res for feature extraction
static int defaultDisplayResolution = 600000; // images res for display
static int finalResolution; // images res for final processing

// Filter parameters
static float defaultThreshold = 5.0; //TODO: Make threshold a 0 to 1 float

//TODO: Clean these out not used once vestigial functions are deleted
static float diffThreshold = 5.0;
static float opacity = 0.85;



+ (instancetype)utility
{
    static TFSUtility *utility;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        utility = [[self alloc] initPrivate];
    });
    
    return utility;
}

- (instancetype)init
{
    [NSException raise:@"Singleton" format:@"Use +[TFSUtility utility"];
    return nil;
}

- (instancetype)initPrivate
{
    self = [super init];
    
    if (self)
    {
        [self update];
    }
    
    return self;
}

- (void)update
{
    @autoreleasepool {
        
        // Reset the warped corners boolean
        _warpedCornersComplete = NO;
        
        TFSPhotoStore *photoStore = [TFSPhotoStore photoStore];
        
        // Set the key image index
        _keyImageIndex = photoStore.count/2;
        
        // Allocate and populate image indexes and selected image indexes
        NSMutableArray *mutableIndexes = [[NSMutableArray alloc] init];
        for (int i = 0; i < photoStore.count; i++)
        {
            NSNumber *index = [NSNumber numberWithUnsignedInteger:i];
            [mutableIndexes addObject:index];
        }
        _imageIndexes = [mutableIndexes copy];
        _selectedImageIndexes = [mutableIndexes copy];
        
        // Allocate and populate (with nulls) warped corners
        _warpedCorners = [[NSMutableArray alloc] init];
        for (int i = 0; i < photoStore.count; i++)
        {
            [_warpedCorners addObject:[NSNull null]];
        }
        
        // Calculate the scaleFactor (for alignment)
        // TODO: Calculate the scale factor for display
        CIImage *image = [photoStore imageAtIndex:self.keyImageIndex];
        int fullResolution = image.extent.size.width * image.extent.size.height;
        _scaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, workingResolution)];
        
        // Set displyResolution to default and calculate the displayScaleFactor
        // TODO: this has to change because we don't want to reset the default display
        // TODO: instead check for nils when processing and then use default accordingly
        _displayResolution = [NSNumber numberWithInteger:defaultDisplayResolution];
        _displayScaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, defaultDisplayResolution)];
        image = nil;
        
        // Set threshold to default
        _threshold = [NSNumber numberWithFloat:defaultThreshold];
    }
}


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
            TSImageCorners *keyImageCorners = [TSImageCorners rect2Corners:workingCIImage.extent];
            
            self.warpedCorners[self.keyImageIndex] = [TSImageCorners unscaleCorners:keyImageCorners
                                                                        scaleFactor:self.scaleFactor];
            
            cv::Mat ppKeyImageMat;
            ppKeyImageMat = [workingCIImage CVMat3];
            ppKeyImageMat = preprocessImageGrayScale(ppKeyImageMat);
            ppKeyImageMat = preprocessImageCLAHE(ppKeyImageMat);
            
            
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
                TSImageCorners *corners = [TSImageCorners rect2Corners:workingCIImage.extent];
                corners = [TSImageCorners unscaleCorners:corners
                                             scaleFactor:self.scaleFactor];
                
                //  convert to Mat
                //  preprocess
                cv::Mat ppImageMat;
                ppImageMat = [workingCIImage CVMat3];
                
                ppImageMat = preprocessImageGrayScale(ppImageMat);
                ppImageMat = preprocessImageCLAHE(ppImageMat);
                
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
                CVQuad cvCorners = [TSImageCorners corners2Struct:corners];
                cvCorners = warpCorners(cvCorners, full_homography); //TODO: Fix this to use the new warpedCorners function
                corners = [TSImageCorners struct2Corners:cvCorners];
                
                if (!self.warpedCorners){
                    self.warpedCorners = [[NSMutableArray alloc] init];
                }
                
                self.warpedCorners[i] = corners;
                
                //TODO: Look into purging and releasing some stuff
                workingCIImage = nil;
                ppImageMat.release();
            }
        }
    }
}

- (void)computeWarpedCornersTwoStageNoPersistence
{
    @autoreleasepool {
        // Allocate semi-persistant/reused structures
        CIImage *workingCIImage;
        cv::Mat key_image_descriptors;
        std::vector<cv::KeyPoint> key_image_keypoints;
        
        cv::Mat key_image_descriptorsHC; // High Contrast
        std::vector<cv::KeyPoint> key_image_keypointsHC; // High Contrast
        
        cv::Size key_image_size;
        
        // Process keyImage
        @autoreleasepool {
            workingCIImage = [[TFSPhotoStore photoStore] scaledImageAtIndex:self.keyImageIndex
                                                                scaleFactor:self.scaleFactor];
            TSImageCorners *keyImageCorners = [TSImageCorners rect2Corners:workingCIImage.extent];
            
            self.warpedCorners[self.keyImageIndex] = [TSImageCorners unscaleCorners:keyImageCorners
                                                                        scaleFactor:self.scaleFactor];
            
            cv::Mat ppKeyImageMat;
            ppKeyImageMat = [workingCIImage CVMat3];
            ppKeyImageMat = preprocessImageGrayScale(ppKeyImageMat);
            
            key_image_size = ppKeyImageMat.size();  //TODO: Check this is correct
            
            cv::Mat ppKeyImageMatHC; // High Contrast
            ppKeyImageMatHC = preprocessImageCLAHE(ppKeyImageMat);
            
            computeKeyPointsAndDescriptors_AKAZE(ppKeyImageMat, key_image_keypoints, key_image_descriptors);
            computeKeyPointsAndDescriptors_AKAZE(ppKeyImageMatHC, key_image_keypointsHC, key_image_descriptorsHC);
            
            std::cout << "KI_keypoints count : " << key_image_keypoints.size() << "\n";
            std::cout << "KI_HC keypoints count : " << key_image_keypointsHC.size() << "\n";
            
            //test to remove memory usage
            workingCIImage = nil;
            ppKeyImageMat.release();
            ppKeyImageMatHC.release();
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
                TSImageCorners *corners = [TSImageCorners rect2Corners:workingCIImage.extent];
                corners = [TSImageCorners unscaleCorners:corners
                                             scaleFactor:self.scaleFactor];
                
                //  convert to Mat
                //  preprocess
                cv::Mat ppImageMat;
                cv::Mat ppImageMatHC;
                ppImageMat = [workingCIImage CVMat3];
                
                ppImageMat = preprocessImageGrayScale(ppImageMat);
                
                ppImageMatHC = preprocessImageCLAHE(ppImageMat);
                
                //  compute key points and descriptors HC Stage
                std::vector<cv::KeyPoint> img_scaled_keypointsHC;
                cv::Mat img_scaled_descriptorsHC;
                computeKeyPointsAndDescriptors_AKAZE(ppImageMatHC, img_scaled_keypointsHC, img_scaled_descriptorsHC);
                
                std::cout << "img_keypoints_HC count : " << img_scaled_keypointsHC.size() << "\n";
                
                //  match features HC Stage
                std::vector<cv::DMatch> matchesHC;
                matchFeatures(key_image_descriptorsHC, img_scaled_descriptorsHC, matchesHC, lowe_ratio, norm_type);
                
                //  correspond points HC Stage
                std::vector<cv::Point2f> corr_points_key_imageHC;
                std::vector<cv::Point2f> corr_points_imageHC;
                correspondPoints(key_image_keypointsHC, img_scaled_keypointsHC, matchesHC, corr_points_key_imageHC, corr_points_imageHC);
                
                //  get Homography HC Stage
                cv::Mat img_homographyHC;
                img_homographyHC = findHomography(corr_points_imageHC, corr_points_key_imageHC, cv::RANSAC, repro_threshold);
                
                std::cout << "Stage 1 Homo " << i << " :\n" << img_homographyHC << "\n";
                
                // begin stage 2 (LC stage)
                
                // warp image with HC homography
                cv::warpPerspective(ppImageMat, ppImageMat, img_homographyHC, key_image_size);
                
                // compute key points and descripters 2nd stage
                std::vector<cv::KeyPoint> img_scaled_keypoints;
                cv::Mat img_scaled_descriptors;
                computeKeyPointsAndDescriptors_AKAZE(ppImageMat, img_scaled_keypoints, img_scaled_descriptors);
                
                std::cout << "img_keypoints count : " << img_scaled_keypoints.size() << "\n";
                
                
                // match features 2nd stage
                std::vector<cv::DMatch> matches;
                matchFeatures(key_image_descriptors, img_scaled_descriptors, matches, lowe_ratio /* * 0.75*/, norm_type);
                
                // correspond points 2nd stage
                std::vector<cv::Point2f> corr_points_key_image;
                std::vector<cv::Point2f> corr_points_image;
                correspondPoints(key_image_keypoints, img_scaled_keypoints, matches, corr_points_key_image, corr_points_image);
                
                // get Homography 2nd stage
                cv::Mat img_homography;
                img_homography = findHomography(corr_points_image, corr_points_key_image, cv::RANSAC, repro_threshold * 0.5);
                
                std::cout << "Stage 2 Homo " << i << " :\n" << img_homography << "\n";
                
                // combine homographies (H = H_2nd * H_HC)
                img_homography = img_homography * img_homographyHC;
                
                std::cout << "Final Homo " << i << " :\n" << img_homography << "\n";
                std::cout << "\n\n\n";
                
                // compute homographies for full size images to full size key image
                
                cv::Mat up_matrix;
                cv::Mat down_matrix;
                
                computeScalingUpMatrix([self.scaleFactor doubleValue], up_matrix);
                computeScalingDownMatrix([self.scaleFactor doubleValue], down_matrix);
                
                cv::Mat full_homography;
                computeFullSizeHomography(up_matrix, down_matrix, img_homography, full_homography);
                
                //  get WarpedCorners
                CVQuad cvCorners = [TSImageCorners corners2Struct:corners];
                cvCorners = warpCorners(cvCorners, full_homography); //TODO: Fix this to use the new warpedCorners function
                corners = [TSImageCorners struct2Corners:cvCorners];
                
                if (!self.warpedCorners){
                    self.warpedCorners = [[NSMutableArray alloc] init];
                }
                
                self.warpedCorners[i] = corners;
                
                //TODO: Look into purging and releasing some stuff
                workingCIImage = nil;
                ppImageMat.release();
                ppImageMatHC.release();
                // The is more that could be released also
            }
        }
    }
}


// figured out that two stage will not work with this method because
// in converting back to the cvMat it will screw up the coordinates (not allowing
// negatives therefore the shift will never be correct).  If I am going to use
// two stage, then I'm going to have to do the whole pipeline in open cv
- (void)computeWarpedCornersTwoStageOneNoPersistence
{
    // Stage 1
    @autoreleasepool {
        // Allocate semi-persistant/reused structures
        CIImage *workingCIImage;
        cv::Mat key_image_descriptors;
        std::vector<cv::KeyPoint> key_image_keypoints;
        
        // Process keyImage
        @autoreleasepool {
            workingCIImage = [[TFSPhotoStore photoStore] scaledImageAtIndex:self.keyImageIndex
                                                                scaleFactor:self.scaleFactor];
            TSImageCorners *keyImageCorners = [TSImageCorners rect2Corners:workingCIImage.extent];
            
            self.warpedCorners[self.keyImageIndex] = [TSImageCorners unscaleCorners:keyImageCorners
                                                                        scaleFactor:self.scaleFactor];
            
            cv::Mat ppKeyImageMat;
            ppKeyImageMat = [workingCIImage CVMat3];
            ppKeyImageMat = preprocessImageCLAHE(ppKeyImageMat);
            
            computeKeyPointsAndDescriptors_AKAZE(ppKeyImageMat, key_image_keypoints, key_image_descriptors);
            
            //test to remove memory usage
            workingCIImage = nil;
            ppKeyImageMat.release();
            
        }
        
        // Iterate through the (non-key) images (stage 1):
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
                TSImageCorners *corners = [TSImageCorners rect2Corners:workingCIImage.extent];
                corners = [TSImageCorners unscaleCorners:corners
                                             scaleFactor:self.scaleFactor];
                
                //  convert to Mat
                //  preprocess
                cv::Mat ppImageMat;
                ppImageMat = [workingCIImage CVMat3];
                
                ppImageMat = preprocessImageCLAHE(ppImageMat);
                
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
                std::cout << "smallSizeHomo" << i << ":\n" << img_homography << "\n";
                
                // compute homographies for full size images to full size key image
                
                cv::Mat up_matrix;
                cv::Mat down_matrix;
                
                computeScalingUpMatrix([self.scaleFactor doubleValue], up_matrix);
                computeScalingDownMatrix([self.scaleFactor doubleValue], down_matrix);
                
                cv::Mat full_homography;
                computeFullSizeHomography(up_matrix, down_matrix, img_homography, full_homography);
                std::cout << "FullSizeHomo" << i << ":\n" << full_homography << "\n";
                
                //  get WarpedCorners
                CVQuad cvCorners = [TSImageCorners corners2Struct:corners];
                CVQuad cvKeyImageCorners = [TSImageCorners corners2Struct:self.warpedCorners[self.keyImageIndex]];
                
                cvCorners = warpCorners(cvCorners, cvKeyImageCorners, full_homography);
                
                corners = [TSImageCorners struct2Corners:cvCorners];
                
                if (!self.warpedCorners){
                    self.warpedCorners = [[NSMutableArray alloc] init];
                }
                
                self.warpedCorners[i] = corners;
                
                //TODO: Look into purging and releasing some stuff
                workingCIImage = nil;
                ppImageMat.release();
            }
        }
    }
}

// figured out that two stage will not work with this method because
// in converting back to the cvMat it will screw up the coordinates (not allowing
// negatives therefore the shift will never be correct).  If I am going to use
// two stage, then I'm going to have to do the whole pipeline in open cv
- (void)computeWarpedCornersTwoStageTwoNoPersistence
{
    // Stage 2
    @autoreleasepool {
        // Allocate semi-persistant/reused structures
        CIImage *workingCIImage;
        cv::Mat key_image_descriptors;
        std::vector<cv::KeyPoint> key_image_keypoints;
        
        // The warp filter will be used to warp each image prior to second stage feature detection
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        
        // Process keyImage
        @autoreleasepool {
            workingCIImage = [[TFSPhotoStore photoStore] scaledImageAtIndex:self.keyImageIndex
                                                                scaleFactor:self.scaleFactor];
            //TSImageCorners *keyImageCorners = [TFSUtility rect2Corners:workingCIImage.extent];
            
            //self.warpedCorners[self.keyImageIndex] = [TSImageCorners unscaleCorners:keyImageCorners
            //                                                            scaleFactor:self.scaleFactor];
            
            cv::Mat ppKeyImageMat;
            ppKeyImageMat = [workingCIImage CVMat3];
            ppKeyImageMat = preprocessImage(ppKeyImageMat);
            
            computeKeyPointsAndDescriptors_AKAZE(ppKeyImageMat, key_image_keypoints, key_image_descriptors);
            
            //test to remove memory usage
            workingCIImage = nil;
            ppKeyImageMat.release();
            
        }
        
        // Iterate through the (non-key) images (stage 1):
        for (NSNumber *index in self.imageIndexes)
        {
            int i = (int)[index integerValue];
            if (i == self.keyImageIndex)
            {
                continue;
            }
            @autoreleasepool {
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.scaleFactor] forKey:kCIInputImageKey];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.scaleFactor];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                workingCIImage = [warpFilter valueForKey:kCIOutputImageKey];
                
                // Get full size corners for later manipulation
                corners = self.warpedCorners[i];
                
                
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
                std::cout << "smallSizeHomo" << i << ":\n" << img_homography << "\n";
                
                // compute homographies for full size images to full size key image
                
                cv::Mat up_matrix;
                cv::Mat down_matrix;
                
                computeScalingUpMatrix([self.scaleFactor doubleValue], up_matrix);
                computeScalingDownMatrix([self.scaleFactor doubleValue], down_matrix);
                
                cv::Mat full_homography;
                computeFullSizeHomography(up_matrix, down_matrix, img_homography, full_homography);
                std::cout << "FullSizeHomo" << i << ":\n" << full_homography << "\n";
                
                //  get WarpedCorners
                NSLog(@"WarpedCorners  prewarp: %@", corners);
                CVQuad cvCorners = [TSImageCorners corners2Struct:corners];
                CVQuad cvKeyImageCorners = [TSImageCorners corners2Struct:self.warpedCorners[self.keyImageIndex]];
                
                cvCorners = warpCorners(cvCorners, cvKeyImageCorners, full_homography);
                corners = [TSImageCorners struct2Corners:cvCorners];
                NSLog(@"WarpedCorners postwarp: %@", corners);
                
                if (!self.warpedCorners){
                    self.warpedCorners = [[NSMutableArray alloc] init];
                }
                
                self.warpedCorners[i] = corners;
                
                //TODO: Look into purging and releasing some stuff
                workingCIImage = nil;
                ppImageMat.release();
            }
        }
    }
}

- (void)averageAllImagesNoPersistence
{
    @autoreleasepool {
        
        //TODO: Implement bounding extent behavior
        //TODO: Implement arbitrary scaling behavior
        //TODO: Sprinkle some autoreleases
        
        
        // Set up filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The countNonBlackFilter produces an image with a scaling factor related to the number
        // of non black pixels across all post-registered images at each post-registered pixel location
        CIFilter *countNonBlackFilter = [CIFilter filterWithName:@"TSCountNonBlackFilter"];
        
        // The multFilter takes in an ith image, a non_black_count image,
        // and produces an image that reflects the input image pixes scaled by the number
        // of non_black images for each pixel location within the input filter
        CIFilter *multFilter = [CIFilter filterWithName:@"TSMultiplyImagesFilter"];
        
        // The addFilter is a running sum of the multFilter outputs which will ultimately form the
        // average image
        CIFilter *addFilter = [CIFilter filterWithName:@"TSAddImagesFilter"];
        
        
        // Create a black core image
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        CGRect keyImageExtent = [TSImageCorners boundingRect:self.warpedCorners[self.keyImageIndex]];
        
        // Allocate a pointer to the multiplier CI
        CIImage *averageImageMuliplierCI;
        
        @autoreleasepool {
            // Create an imageAccumulator
            CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                           format:kCIFormatRGBAh
                                                                                       colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
            
            [imageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
            
            for (NSNumber *index in self.imageIndexes){
                int i = (int)[index integerValue];
                
                // See if this helps memory: (it did)
                @autoreleasepool {
                    // Warp the images to start with
                    [warpFilter setValue:[[TFSPhotoStore photoStore] imageAtIndex:i] forKey:kCIInputImageKey];
                    TSImageCorners *corners = self.warpedCorners[i];
                    [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                    [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                    [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                    [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                    
                    // Feed warp output into the count non black filter
                    [countNonBlackFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                    [countNonBlackFilter setValue:[imageAccumulator image]
                                           forKey:@"inputAccumulatedMultipliers"];
                    
                    // Accumulate the non black black count using the image accumulator
                    //[imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey]]; //not sure why needed
                    [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey] dirtyRect:keyImageExtent];
                    
                    // Repeat
                }
                
            }
            
            // Save a pointer to the final image accumulator output
            averageImageMuliplierCI = [imageAccumulator image];
            
            // See if this helps memory (with an autorelease pool bracketing) (did not appear to)
            imageAccumulator = nil;
        }
        
        
        
        // create a new image accumulator
        CIImageAccumulator *imageAccumulatorDos = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                          format:kCIFormatRGBAh
                                                                                      colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // give an all zeros image to image accumulator to start with (the add filter depends on this in the iteration loop)
        [imageAccumulatorDos setImage:blackImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.imageIndexes){
            int i = (int)[index integerValue];
            
            // See if this helps (it helped in the previous loop)
            @autoreleasepool {
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] imageAtIndex:i] forKey:kCIInputImageKey];
                TSImageCorners *corners = self.warpedCorners[i];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the mult filter
                [multFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Feed the multiplier image into the mult filter
                [multFilter setValue:averageImageMuliplierCI forKey:@"inputMultiplierImage"];
                
                // Feed the mult output into the add filter
                [addFilter setValue:[multFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Feed the running average image into the add filter
                [addFilter setValue:[imageAccumulatorDos image] forKey:@"inputAdditiveImage"];
                
                // Feed the output of the add filter back into the image accumulator
                [imageAccumulatorDos setImage:[addFilter valueForKey:kCIOutputImageKey] dirtyRect:keyImageExtent];
                
                //repeat
            }
        }
        
        // save a pointer to the average image
        self.averageImage = [imageAccumulatorDos image];
        imageAccumulatorDos = nil;
        
    }
}

- (void)computeMaxDifferenceImageNoPersistance
{
    
    @autoreleasepool {
        
        //TODO: Implement bounding extent behavior
        //TODO: Implement arbitrary scaling behavior
        //TODO: Sprinkle some autoreleases
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The diff filter will be used to extract the diff from the series of images
        CIFilter *maxDiffFilter = [CIFilter filterWithName:@"TSMaxDifferenceFilter"];
        
        // Create an image accumulator
        CGRect keyImageExtent = [TSImageCorners boundingRect:self.warpedCorners[self.keyImageIndex]];
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the average image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:self.averageImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.imageIndexes){
            int i = (int)[index integerValue];
            
            //Lets see if autoreleasepool can tamp down some peaks
            //profile is showing all CGBitmaps as active through out the maxdiff function (it did work)
            @autoreleasepool {
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] imageAtIndex:i] forKey:kCIInputImageKey];
                TSImageCorners *corners = self.warpedCorners[i];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the diff filter
                [maxDiffFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Set average image in diff filter
                [maxDiffFilter setValue:self.averageImage forKey:@"inputAverageImage"];
                
                // set diff image in diff filter
                [maxDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
                
                // Set threshold in diff filter
                [maxDiffFilter setValue:[NSNumber numberWithFloat:diffThreshold] forKey:@"inputThreshold"];
                
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[maxDiffFilter valueForKey:kCIOutputImageKey]];
                
                // Repeat
            }
        }
        
        self.diffImage = [imageAccumulator image];
        
        //messing around with a blur filter
        //        CIFilter *gaussianBlurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        //        [gaussianBlurFilter setValue:self.diffImage forKey:kCIInputImageKey];
        //        [gaussianBlurFilter setValue:@1 forKey:@"inputRadius"];
        //
        //        self.diffImage = [gaussianBlurFilter valueForKey:kCIOutputImageKey];
        
        // not sure about all this mess below
        NSDictionary *options = @{ };
        CIContext *myContext = [CIContext contextWithOptions:options];
        //CGRect extent = self.maxDifferenceCI.extent;
        CGRect extent = self.diffImage.extent;
        //CGImageRef cgImage = [myContext createCGImage:self.maxDifferenceCI fromRect:extent];
        CGImageRef cgImage = [myContext createCGImage:self.diffImage fromRect:extent];
        
        
        //UIImage *finalUIImage = [[UIImage alloc] initWithCIImage:self.maxDifferenceCI];
        UIImage *finalUIImage = [[UIImage alloc] initWithCGImage:cgImage];
        self.testImage = finalUIImage;
    }
    
}

//TODO: Allow scaling of the images for faster rendering and smaller memory footprint
//TODO: Implement multistage warped corner determination
//TODO: Implement detection of bad homographies
//TODO: Implement handling of bad homographies
//TODO: Implement blur filtering pre averaging and post diffing
//TODO: Implement progressing
//TODO: Figure out that mess at the end of maxDif

- (void)computeMaxDifferenceTranImageNoPersistance
{
    @autoreleasepool {
        
        //TODO: Implement bounding extent behavior
        //TODO: Implement arbitrary scaling behavior
        //TODO: Sprinkle some autoreleases
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The diff filter will be used to extract the diff from the series of images
        CIFilter *maxDiffFilter = [CIFilter filterWithName:@"TSMaxDifferenceTranFilter"];
        
        // Create an image accumulator
        CGRect keyImageExtent = [TSImageCorners boundingRect:self.warpedCorners[self.keyImageIndex]];
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the average image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:self.averageImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.imageIndexes){
            int i = (int)[index integerValue];
            
            //Lets see if autoreleasepool can tamp down some peaks
            //profile is showing all CGBitmaps as active through out the maxdiff function (it did work)
            @autoreleasepool {
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] imageAtIndex:i] forKey:kCIInputImageKey];
                TSImageCorners *corners = self.warpedCorners[i];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the diff filter
                [maxDiffFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Set average image in diff filter
                [maxDiffFilter setValue:self.averageImage forKey:@"inputAverageImage"];
                
                // set diff image in diff filter
                [maxDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
                
                // Set threshold in diff filter
                [maxDiffFilter setValue:[NSNumber numberWithFloat:diffThreshold] forKey:@"inputThreshold"];
                
                // Set opacity in diff filter
                [maxDiffFilter setValue:[NSNumber numberWithFloat:opacity] forKey:@"inputOpacity"];
                
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[maxDiffFilter valueForKey:kCIOutputImageKey]];
                
                // Repeat
            }
        }
        
        self.diffImage = [imageAccumulator image];
        
        //messing around with a blur filter
        //        CIFilter *gaussianBlurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        //        [gaussianBlurFilter setValue:self.diffImage forKey:kCIInputImageKey];
        //        [gaussianBlurFilter setValue:@1 forKey:@"inputRadius"];
        //
        //        self.diffImage = [gaussianBlurFilter valueForKey:kCIOutputImageKey];
        
        // not sure about all this mess below
        NSDictionary *options = @{ };
        CIContext *myContext = [CIContext contextWithOptions:options];
        //CGRect extent = self.maxDifferenceCI.extent;
        CGRect extent = self.diffImage.extent;
        //CGImageRef cgImage = [myContext createCGImage:self.maxDifferenceCI fromRect:extent];
        CGImageRef cgImage = [myContext createCGImage:self.diffImage fromRect:extent];
        
        
        //UIImage *finalUIImage = [[UIImage alloc] initWithCIImage:self.maxDifferenceCI];
        UIImage *finalUIImage = [[UIImage alloc] initWithCGImage:cgImage];
        self.testImage = finalUIImage;
    }
}

- (void)computeMaxDifferenceVariableTranImageNoPersistance
{
    @autoreleasepool {
        
        //TODO: Implement bounding extent behavior
        //TODO: Implement arbitrary scaling behavior
        //TODO: Sprinkle some autoreleases
        
        // Set up opacity parameters (consider moving to static)
        float minOpacity = 0.45;
        float maxOpacity = 1.0;
        float incOpacity = (maxOpacity - minOpacity)/(float)self.imageIndexes.count;
        float opacity = minOpacity;
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The diff filter will be used to extract the diff from the series of images
        CIFilter *maxDiffFilter = [CIFilter filterWithName:@"TSMaxDifferenceTranFilter"];
        
        // Create an image accumulator
        CGRect keyImageExtent = [TSImageCorners boundingRect:self.warpedCorners[self.keyImageIndex]];
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the average image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:self.averageImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.imageIndexes){
            int i = (int)[index integerValue];
            
            //Lets see if autoreleasepool can tamp down some peaks
            //profile is showing all CGBitmaps as active through out the maxdiff function (it did work)
            @autoreleasepool {
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] imageAtIndex:i] forKey:kCIInputImageKey];
                TSImageCorners *corners = self.warpedCorners[i];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the diff filter
                [maxDiffFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Set average image in diff filter
                [maxDiffFilter setValue:self.averageImage forKey:@"inputAverageImage"];
                
                // set diff image in diff filter
                [maxDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
                
                // Set threshold in diff filter
                [maxDiffFilter setValue:[NSNumber numberWithFloat:diffThreshold] forKey:@"inputThreshold"];
                
                // Update opacity
                NSLog(@"Opacity for this iteration is %f", opacity);
                opacity += incOpacity;
                
                // Set opacity in diff filter
                [maxDiffFilter setValue:[NSNumber numberWithFloat:opacity] forKey:@"inputOpacity"];
                
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[maxDiffFilter valueForKey:kCIOutputImageKey]];
                
                // Repeat
            }
        }
        
        self.diffImage = [imageAccumulator image];
        
        //messing around with a blur filter
        //        CIFilter *gaussianBlurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        //        [gaussianBlurFilter setValue:self.diffImage forKey:kCIInputImageKey];
        //        [gaussianBlurFilter setValue:@1 forKey:@"inputRadius"];
        //
        //        self.diffImage = [gaussianBlurFilter valueForKey:kCIOutputImageKey];
        
        // not sure about all this mess below
        NSDictionary *options = @{ };
        CIContext *myContext = [CIContext contextWithOptions:options];
        //CGRect extent = self.maxDifferenceCI.extent;
        CGRect extent = self.diffImage.extent;
        //CGImageRef cgImage = [myContext createCGImage:self.maxDifferenceCI fromRect:extent];
        CGImageRef cgImage = [myContext createCGImage:self.diffImage fromRect:extent];
        
        
        //UIImage *finalUIImage = [[UIImage alloc] initWithCIImage:self.maxDifferenceCI];
        UIImage *finalUIImage = [[UIImage alloc] initWithCGImage:cgImage];
        self.testImage = finalUIImage;
    }
}

- (void)computeWarpedCorners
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
            TSImageCorners *keyImageCorners = [TSImageCorners rect2Corners:workingCIImage.extent];
            
            self.warpedCorners[self.keyImageIndex] = [TSImageCorners unscaleCorners:keyImageCorners
                                                                        scaleFactor:self.scaleFactor];
            
            cv::Mat ppKeyImageMat;
            ppKeyImageMat = [workingCIImage CVMat3];
            ppKeyImageMat = preprocessImageGrayScale(ppKeyImageMat);
            
            if (self.highContrastRegistration)
            {
                ppKeyImageMat = preprocessImageCLAHE(ppKeyImageMat);
            }
            
            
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
                TSImageCorners *corners = [TSImageCorners rect2Corners:workingCIImage.extent];
                corners = [TSImageCorners unscaleCorners:corners
                                             scaleFactor:self.scaleFactor];
                
                //  convert to Mat
                //  preprocess
                cv::Mat ppImageMat;
                ppImageMat = [workingCIImage CVMat3];
                
                ppImageMat = preprocessImageGrayScale(ppImageMat);
                
                if (self.highContrastRegistration)
                {
                    ppImageMat = preprocessImageCLAHE(ppImageMat);
                }
                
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
                CVQuad cvCorners = [TSImageCorners corners2Struct:corners];
                cvCorners = warpCorners(cvCorners, full_homography); //TODO: Fix this to use the new warpedCorners function
                corners = [TSImageCorners struct2Corners:cvCorners];
                
                if (!self.warpedCorners){
                    self.warpedCorners = [[NSMutableArray alloc] init];
                }
                
                self.warpedCorners[i] = corners;
                
                //TODO: Look into purging and releasing some stuff
                workingCIImage = nil;
                ppImageMat.release();
            }
        }
    }
    
    self.warpedCornersComplete = YES;
}

- (void)averageAllImagesForDisplayResolution
{
    @autoreleasepool {
        
        //TODO: Implement bounding extent behavior
        //TODO: Implement arbitrary scaling behavior
        //TODO: Sprinkle some autoreleases
        
        
        // Set up filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The countNonBlackFilter produces an image with a scaling factor related to the number
        // of non black pixels across all post-registered images at each post-registered pixel location
        CIFilter *countNonBlackFilter = [CIFilter filterWithName:@"TSCountNonBlackFilter"];
        
        // The multFilter takes in an ith image, a non_black_count image,
        // and produces an image that reflects the input image pixes scaled by the number
        // of non_black images for each pixel location within the input filter
        CIFilter *multFilter = [CIFilter filterWithName:@"TSMultiplyImagesFilter"];
        
        // The addFilter is a running sum of the multFilter outputs which will ultimately form the
        // average image
        CIFilter *addFilter = [CIFilter filterWithName:@"TSAddImagesFilter"];
        
        
        // Create a black core image
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.displayScaleFactor]];
        
        // Allocate a pointer to the multiplier CI
        CIImage *averageImageMuliplierCI;
        
        @autoreleasepool {
            // Create an imageAccumulator
            CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                           format:kCIFormatRGBAh
                                                                                       colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
            
            [imageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
            
            for (NSNumber *index in self.selectedImageIndexes){
                int i = (int)[index integerValue];
                
                // See if this helps memory: (it did)
                @autoreleasepool {
                    // Warp the images to start with
                    [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.displayScaleFactor] forKey:kCIInputImageKey];
                    TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.displayScaleFactor];
                    [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                    [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                    [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                    [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                    
                    // Feed warp output into the count non black filter
                    [countNonBlackFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                    [countNonBlackFilter setValue:[imageAccumulator image]
                                           forKey:@"inputAccumulatedMultipliers"];
                    
                    // Accumulate the non black black count using the image accumulator
                    //[imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey]]; //not sure why needed
                    [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey] dirtyRect:keyImageExtent];
                    
                    // Repeat
                }
                
            }
            
            // Save a pointer to the final image accumulator output
            averageImageMuliplierCI = [imageAccumulator image];
            
            // See if this helps memory (with an autorelease pool bracketing) (did not appear to)
            imageAccumulator = nil;
        }
        
        
        
        // create a new image accumulator
        CIImageAccumulator *imageAccumulatorDos = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                          format:kCIFormatRGBAh
                                                                                      colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // give an all zeros image to image accumulator to start with (the add filter depends on this in the iteration loop)
        [imageAccumulatorDos setImage:blackImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            // See if this helps (it helped in the previous loop)
            @autoreleasepool {
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.displayScaleFactor] forKey:kCIInputImageKey];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.displayScaleFactor];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the mult filter
                [multFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Feed the multiplier image into the mult filter
                [multFilter setValue:averageImageMuliplierCI forKey:@"inputMultiplierImage"];
                
                // Feed the mult output into the add filter
                [addFilter setValue:[multFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Feed the running average image into the add filter
                [addFilter setValue:[imageAccumulatorDos image] forKey:@"inputAdditiveImage"];
                
                // Feed the output of the add filter back into the image accumulator
                [imageAccumulatorDos setImage:[addFilter valueForKey:kCIOutputImageKey] dirtyRect:keyImageExtent];
                
                //repeat
            }
        }
        
        // save a pointer to the average image
        self.averageImage = [imageAccumulatorDos image];
        imageAccumulatorDos = nil;
        
    }
}

- (void)averageAllImagesForFullResolution
{
    
    @autoreleasepool {
        
        //TODO: Implement bounding extent behavior
        //TODO: Implement arbitrary scaling behavior
        //TODO: Sprinkle some autoreleases
        
        
        // Set up filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The countNonBlackFilter produces an image with a scaling factor related to the number
        // of non black pixels across all post-registered images at each post-registered pixel location
        CIFilter *countNonBlackFilter = [CIFilter filterWithName:@"TSCountNonBlackFilter"];
        
        // The multFilter takes in an ith image, a non_black_count image,
        // and produces an image that reflects the input image pixes scaled by the number
        // of non_black images for each pixel location within the input filter
        CIFilter *multFilter = [CIFilter filterWithName:@"TSMultiplyImagesFilter"];
        
        // The addFilter is a running sum of the multFilter outputs which will ultimately form the
        // average image
        CIFilter *addFilter = [CIFilter filterWithName:@"TSAddImagesFilter"];
        
        
        // Create a black core image
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        CGRect keyImageExtent = [TSImageCorners boundingRect:self.warpedCorners[self.keyImageIndex]];
        
        // Allocate a pointer to the multiplier CI
        CIImage *averageImageMuliplierCI;
        
        @autoreleasepool {
            // Create an imageAccumulator
            CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                           format:kCIFormatRGBAh
                                                                                       colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
            
            [imageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
            
            for (NSNumber *index in self.selectedImageIndexes){
                int i = (int)[index integerValue];
                
                // See if this helps memory: (it did)
                @autoreleasepool {
                    // Warp the images to start with
                    [warpFilter setValue:[[TFSPhotoStore photoStore] imageAtIndex:i] forKey:kCIInputImageKey];
                    TSImageCorners *corners = self.warpedCorners[i];
                    [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                    [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                    [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                    [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                    
                    // Feed warp output into the count non black filter
                    [countNonBlackFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                    [countNonBlackFilter setValue:[imageAccumulator image]
                                           forKey:@"inputAccumulatedMultipliers"];
                    
                    // Accumulate the non black black count using the image accumulator
                    //[imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey]]; //not sure why needed
                    [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey] dirtyRect:keyImageExtent];
                    
                    // Repeat
                }
                
            }
            
            // Save a pointer to the final image accumulator output
            averageImageMuliplierCI = [imageAccumulator image];
            
            // See if this helps memory (with an autorelease pool bracketing) (did not appear to)
            imageAccumulator = nil;
        }
        
        
        
        // create a new image accumulator
        CIImageAccumulator *imageAccumulatorDos = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                          format:kCIFormatRGBAh
                                                                                      colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // give an all zeros image to image accumulator to start with (the add filter depends on this in the iteration loop)
        [imageAccumulatorDos setImage:blackImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            // See if this helps (it helped in the previous loop)
            @autoreleasepool {
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] imageAtIndex:i] forKey:kCIInputImageKey];
                TSImageCorners *corners = self.warpedCorners[i];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the mult filter
                [multFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Feed the multiplier image into the mult filter
                [multFilter setValue:averageImageMuliplierCI forKey:@"inputMultiplierImage"];
                
                // Feed the mult output into the add filter
                [addFilter setValue:[multFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Feed the running average image into the add filter
                [addFilter setValue:[imageAccumulatorDos image] forKey:@"inputAdditiveImage"];
                
                // Feed the output of the add filter back into the image accumulator
                [imageAccumulatorDos setImage:[addFilter valueForKey:kCIOutputImageKey] dirtyRect:keyImageExtent];
                
                //repeat
            }
        }
        
        // save a pointer to the average image
        self.averageImage = [imageAccumulatorDos image];
        imageAccumulatorDos = nil;
        
    }
}

- (void)computeMaxDifferenceForDisplayResolution
{
    float t;
    t = (double)cv::getTickCount();
    
    @autoreleasepool {
        
        //TODO: Implement bounding extent behavior
        //TODO: Implement arbitrary scaling behavior
        //TODO: Sprinkle some autoreleases
        
        // Set up opacity parameters (consider moving to static)
        
        float startingOpacity = [self.startOpacity floatValue];
        float endingOpacity = [self.endOpacity floatValue];
        float incrementForOpacity = (endingOpacity - startingOpacity)/((float)self.selectedImageIndexes.count - 1.0);
        float opacity = startingOpacity;
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The diff filter will be used to extract the diff from the series of images
        CIFilter *maxDiffFilter = [CIFilter filterWithName:@"TSMaxDifferenceTranFilter"];
        
        // Create an image accumulator
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.displayScaleFactor]];
        
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the average image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:self.averageImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            //Lets see if autoreleasepool can tamp down some peaks
            //profile is showing all CGBitmaps as active through out the maxdiff function (it did work)
            @autoreleasepool {
                
                float t0;
                t0 = (double)cv::getTickCount();
                
                float t1;
                t1 = (double)cv::getTickCount();
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.displayScaleFactor] forKey:kCIInputImageKey];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to retrieve image from photoStore: " << t1 << " milliseconds." << '\n';

                //TSImageCorners *corners = self.warpedCorners[i];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.displayScaleFactor];
                
                t1 = (double)cv::getTickCount();
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to load corner into warpFilter: " << t1 << " milliseconds." << '\n';

                t1 = (double)cv::getTickCount();
                // Feed warp output into the diff filter
                [maxDiffFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed warpFilter into maxDiffFilter: " << t1 << " milliseconds." << '\n';

                t1 = (double)cv::getTickCount();
                // Set average image in diff filter
                [maxDiffFilter setValue:self.averageImage forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into maxDiffFilter: " << t1 << " milliseconds." << '\n';

                t1 = (double)cv::getTickCount();
                // set diff image in diff filter
                [maxDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed imageAccumulator image into maxDiffFilter: " << t1 << " milliseconds." << '\n';

                t1 = (double)cv::getTickCount();
                // Set threshold in diff filter
                [maxDiffFilter setValue:self.threshold forKey:@"inputThreshold"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set threshold into maxDiffFilter: " << t1 << " milliseconds." << '\n';

                t1 = (double)cv::getTickCount();
                // Set opacity in diff filter
                [maxDiffFilter setValue:[NSNumber numberWithFloat:opacity] forKey:@"inputOpacity"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set opacity into maxDiffFilter: " << t1 << " milliseconds." << '\n';

                // Update opacity
                //NSLog(@"Opacity for this iteration is %f", opacity);
                opacity += incrementForOpacity;
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[maxDiffFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed maxDiffFilter into imageAccumulator: " << t1 << " milliseconds." << '\n';

                // Repeat
                t0 = 1000*((double)cv::getTickCount() - t0)/cv::getTickFrequency();
                std::cout << "Time to complete max diff iteration: " << t0 << " milliseconds." << '\n';
            }
        }
        
        self.displayResolutionImage = [imageAccumulator image];
        //self.diffImage = [imageAccumulator image];
        
        //messing around with a blur filter
        //        CIFilter *gaussianBlurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        //        [gaussianBlurFilter setValue:self.diffImage forKey:kCIInputImageKey];
        //        [gaussianBlurFilter setValue:@1 forKey:@"inputRadius"];
        //
        //        self.diffImage = [gaussianBlurFilter valueForKey:kCIOutputImageKey];
        
        // not sure about all this mess below
//        NSDictionary *options = @{ };
//        CIContext *myContext = [CIContext contextWithOptions:options];
//        //CGRect extent = self.maxDifferenceCI.extent;
//        CGRect extent = self.diffImage.extent;
//        //CGImageRef cgImage = [myContext createCGImage:self.maxDifferenceCI fromRect:extent];
//        CGImageRef cgImage = [myContext createCGImage:self.diffImage fromRect:extent];
//        
//        
//        //UIImage *finalUIImage = [[UIImage alloc] initWithCIImage:self.maxDifferenceCI];
//        UIImage *finalUIImage = [[UIImage alloc] initWithCGImage:cgImage];
//        self.testImage = finalUIImage;
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Max Difference: " << t << " milliseconds." << '\n';

}

- (void)computeMaxDifferenceForFullResolution
{
    @autoreleasepool {
        
        //TODO: Implement bounding extent behavior
        //TODO: Implement arbitrary scaling behavior
        //TODO: Sprinkle some autoreleases
        
        // Set up opacity parameters (consider moving to static)
        
        float startingOpacity = [self.startOpacity floatValue];
        float endingOpacity = [self.endOpacity floatValue];
        float incrementForOpacity = (endingOpacity - startingOpacity)/((float)self.selectedImageIndexes.count - 1.0);
        float opacity = startingOpacity;
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The diff filter will be used to extract the diff from the series of images
        CIFilter *maxDiffFilter = [CIFilter filterWithName:@"TSMaxDifferenceTranFilter"];
        
        // Create an image accumulator
        CGRect keyImageExtent = [TSImageCorners boundingRect:self.warpedCorners[self.keyImageIndex]];
        
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the average image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:self.averageImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            //Lets see if autoreleasepool can tamp down some peaks
            //profile is showing all CGBitmaps as active through out the maxdiff function (it did work)
            @autoreleasepool {
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] imageAtIndex:i] forKey:kCIInputImageKey];
                TSImageCorners *corners = self.warpedCorners[i];
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the diff filter
                [maxDiffFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                // Set average image in diff filter
                [maxDiffFilter setValue:self.averageImage forKey:@"inputAverageImage"];
                
                // set diff image in diff filter
                [maxDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
                
                // Set threshold in diff filter
                [maxDiffFilter setValue:self.threshold forKey:@"inputThreshold"];
                
                // Set opacity in diff filter
                [maxDiffFilter setValue:[NSNumber numberWithFloat:opacity] forKey:@"inputOpacity"];
                
                // Update opacity
                NSLog(@"Opacity for this iteration is %f", opacity);
                opacity += incrementForOpacity;
                
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[maxDiffFilter valueForKey:kCIOutputImageKey]];
                
                // Repeat
            }
        }
        
        self.fullResolutionImage = [imageAccumulator image];
        //self.diffImage = [imageAccumulator image];
        
        //messing around with a blur filter
        //        CIFilter *gaussianBlurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        //        [gaussianBlurFilter setValue:self.diffImage forKey:kCIInputImageKey];
        //        [gaussianBlurFilter setValue:@1 forKey:@"inputRadius"];
        //
        //        self.diffImage = [gaussianBlurFilter valueForKey:kCIOutputImageKey];
        
        // not sure about all this mess below
        //        NSDictionary *options = @{ };
        //        CIContext *myContext = [CIContext contextWithOptions:options];
        //        //CGRect extent = self.maxDifferenceCI.extent;
        //        CGRect extent = self.diffImage.extent;
        //        //CGImageRef cgImage = [myContext createCGImage:self.maxDifferenceCI fromRect:extent];
        //        CGImageRef cgImage = [myContext createCGImage:self.diffImage fromRect:extent];
        //
        //
        //        //UIImage *finalUIImage = [[UIImage alloc] initWithCIImage:self.maxDifferenceCI];
        //        UIImage *finalUIImage = [[UIImage alloc] initWithCGImage:cgImage];
        //        self.testImage = finalUIImage;
    }
}

@end