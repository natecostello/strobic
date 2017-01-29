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
#import "CIImage+OpenCV.h"
#import "TSCountNonBlackFilter.h"
#import "TSMultiplyImagesFilter.h"
#import "TSAddImagesFilter.h"
#import "TSImageCorners.h"
#import "TFSPhotoStore.h"

// New Filters for new backend
#import "TSDiffMaskFilter.h"
#import "TSCompositeBackgroundFilter.h"
#import "TSCompositeForegroundFilter.h"
#import "TSCompositeImageFilter.h"
#import "TSSRGBToLinearFilter.h"
#import "TSLinearToSRGBFilter.h"
#import "TSMinDiffFilter.h"
#import "TSNormalizedMinDiffFilter.h"
#import "TSNormalizedDiffMaskFilter.h"
#import "TSFilteredMinDiffFilter.h"
#import "TSFilteredNormalizedMinDiffFilter.h"

@interface TFSUtility ()

//@property (nonatomic) NSArray *imageIndexes; // array of NSNumbers (not needed since declared in h)
@property (nonatomic) NSUInteger keyImageIndex;
@property (nonatomic) CIImage *fullResolutionAverageImage;
@property (nonatomic) CIImage *displayResolutionAverageImage;
@property (nonatomic) CIImage *outputResolutionAverageImage;

@property (nonatomic) NSMutableArray *warpedCorners;  // array of TSImageCorners (unscaled)

@property (nonatomic) NSNumber *alignmentScaleFactor;
@property (nonatomic) NSNumber *displayScaleFactor;
@property (nonatomic) NSNumber *outputScaleFactor;

// repeated from h to create setter for use within this class
@property (nonatomic) NSArray *selectedImageIndexes;

@property (nonatomic) CIImage *displayResolutionImage;
@property (nonatomic) CIImage *displayResolutionImageInverted;
@property (nonatomic) CIImage *fullResolutionImage;
@property (nonatomic) CIImage *outputResolutionImage;

@property (nonatomic) Boolean validWarpedCorners;
@property (nonatomic) Boolean validDisplayResolutionAverageImage;
@property (nonatomic) Boolean validFullResolutionAverageImage;
@property (nonatomic) Boolean validOutputResolutionAverageImage;

@property (nonatomic) Boolean validDisplayResolutionImage;
@property (nonatomic) Boolean validFullResolutionImage;
@property (nonatomic) Boolean validOutputResolutionImage;

// Progress related properties (will be set by defaults)
@property (nonatomic) float warpedCornerProgressWeight;
@property (nonatomic) float averageImageProgressWeight;
@property (nonatomic) float maxDiffImageProgressWeight;
@property (nonatomic) float progress;

// TODO: Expriemental properties.  Delete or include in archiving/restoration
@property (nonatomic) CIImage *outputResolutionMinDiffImage;
@property (nonatomic) CIImage *outputResolutionMinDiffImageSRGBProcessed;

@end

@interface __TFSUtilityArchive : NSObject <NSCoding>

//Public properties
@property (nonatomic) Boolean warpedCornersComplete;

@property (nonatomic) NSNumber *startOpacity;
@property (nonatomic) NSNumber *endOpacity;
@property (nonatomic) NSNumber *threshold;
@property (nonatomic) NSNumber *displayResolution;
@property (nonatomic) NSNumber *outputResolution;

@property (nonatomic) NSArray *imageIndexes; // array of NSNumbers
@property (nonatomic) NSArray *selectedImageIndexes;
@property (nonatomic) Boolean highContrastRegistration;

@property (nonatomic) CIImage *displayResolutionImage;
@property (nonatomic) CIImage *displayResolutionImageInverted;
@property (nonatomic) CIImage *fullResolutionImage;
@property (nonatomic) CIImage *outputResolutionImage;

@property (nonatomic) Boolean validDisplayResolutionImage;
@property (nonatomic) Boolean validFullResolutionImage;
@property (nonatomic) Boolean validOutputResolutionImage;

@property (nonatomic) NSNumber *minimumPhotoNumber;

//Private properties
@property (nonatomic) NSUInteger keyImageIndex;
@property (nonatomic) CIImage *fullResolutionAverageImage;
@property (nonatomic) CIImage *displayResolutionAverageImage;
@property (nonatomic) CIImage *outputResolutionAverageImage;

@property (nonatomic) NSMutableArray *warpedCorners;  // array of TSImageCorners (unscaled)

@property (nonatomic) NSNumber *alignmentScaleFactor;
@property (nonatomic) NSNumber *displayScaleFactor;
@property (nonatomic) NSNumber *outputScaleFactor;

@property (nonatomic) Boolean validWarpedCorners;
@property (nonatomic) Boolean validDisplayResolutionAverageImage;
@property (nonatomic) Boolean validFullResolutionAverageImage;
@property (nonatomic) Boolean validOutputResolutionAverageImage;

@property (nonatomic) float warpedCornerProgressWeight;
@property (nonatomic) float averageImageProgressWeight;
@property (nonatomic) float maxDiffImageProgressWeight;
@property (nonatomic) float progress;

@end

@implementation TFSUtility

// Setter for displayResolution
@synthesize displayResolution = _displayResolution;
- (void)setDisplayResolution:(NSNumber *)displayResolution
{
    _displayResolution = displayResolution;
    @autoreleasepool {
        CIImage *image = [[TFSPhotoStore photoStore] imageAtIndex:self.keyImageIndex];
        int fullResolution = image.extent.size.width * image.extent.size.height;
        _displayScaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, [self.displayResolution intValue])];
        image = nil;
    }
}

// Setter for outputResolution
@synthesize outputResolution = _outputResolution;
- (void)setOutputResolution:(NSNumber *)outputResolution
{
    _outputResolution = outputResolution;
    @autoreleasepool {
        CIImage *image = [[TFSPhotoStore photoStore] imageAtIndex:self.keyImageIndex];
        int fullResolution = image.extent.size.width * image.extent.size.height;
        _outputScaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, [self.outputResolution intValue])];
        image = nil;
    }
}

//TODO: Not sure if this is ever used (shouldn't be by outside functions)
//TODO: Test
@synthesize selectedImageIndexes = _selectedImageIndexes;

- (void)setSelectedImageIndexes:(NSArray *)selectedImageIndexes
{
    NSLog(@"TFSUtility setSelectedImageIndexes (synthesized setter) called");
    _validDisplayResolutionAverageImage = NO;
    _validFullResolutionAverageImage = NO;
    _validOutputResolutionAverageImage = NO;
    _validDisplayResolutionImage = NO;
    _validFullResolutionImage = NO;
    _validOutputResolutionImage = NO;
    _selectedImageIndexes = selectedImageIndexes;
    //TODO: Nullify display and full average Image
    //TODO: Nullify display and full image
    //TODO: Report invalid display full and output resolution images via progressUser
}

@synthesize startOpacity = _startOpacity;
- (void)setStartOpacity:(NSNumber *)startOpacity
{
    _validDisplayResolutionImage = NO;
    _validFullResolutionImage = NO;
    _validOutputResolutionImage = NO;
    _startOpacity = startOpacity;
    //TODO: Nullify display and full image
    //TODO: Report invalid display full and output resolution images via progressUser
}

@synthesize endOpacity = _endOpacity;
- (void)setEndOpacity:(NSNumber *)endOpacity
{
    _validDisplayResolutionImage = NO;
    _validFullResolutionImage = NO;
    _validOutputResolutionImage = NO;
    _endOpacity = endOpacity;
    //TODO: Nullify display and full image
    //TODO: Report invalid display full and output resolution images via progressUser
}

@synthesize threshold = _threshold;
- (void)setThreshold:(NSNumber *)threshold
{
    _validDisplayResolutionImage = NO;
    _validFullResolutionImage = NO;
    _validOutputResolutionImage = NO;
    _threshold = threshold;
    //TODO: Nullify display and full image
    //TODO: Report invalid display full and output resolution images via progressUser
}

- (void)selectImageIndex:(NSInteger)index
{
    NSLog(@"TFSUtility selectImageIndex called");
    
    NSNumber *indexNSNum = [NSNumber numberWithInteger:index];
    
    // Test for membership
    if (![self.imageIndexes containsObject:indexNSNum])
    {
        NSLog(@"Index was not found in imageIndexes");
        return;
    }
    if ([self.selectedImageIndexes containsObject:indexNSNum])
    {
        NSLog(@"Index was already found in selectedImageIndexes");
        return;
    }
    
    NSMutableArray *mutableSelectedIndexes = [self.selectedImageIndexes mutableCopy];
    [mutableSelectedIndexes addObject:indexNSNum];
    NSSortDescriptor *lowestToHighest = [NSSortDescriptor sortDescriptorWithKey:@"self" ascending:YES];
    [mutableSelectedIndexes sortUsingDescriptors:@[lowestToHighest]];
    self.selectedImageIndexes = [mutableSelectedIndexes copy];
}

- (void)deselectImageIndex:(NSInteger)index
{
    NSLog(@"TFSUtility deselectImageIndex called");
    
    NSNumber *indexNSNum = [NSNumber numberWithInteger:index];
    
    // Test for membership
    if (![self.imageIndexes containsObject:indexNSNum])
    {
        NSLog(@"Index was not found in imageIndexes");
        return;
    }
    if (![self.selectedImageIndexes containsObject:indexNSNum])
    {
        NSLog(@"Index was already not found in selectedImageIndexes");
        return;
    }
    
    NSMutableArray *mutableSelectedIndexes = [self.selectedImageIndexes mutableCopy];
    [mutableSelectedIndexes removeObject:indexNSNum];
    self.selectedImageIndexes = [mutableSelectedIndexes copy];
}

// OpenCV parameters
static double lowe_ratio = 0.5;
static int norm_type = cv::NORM_HAMMING;
static double repro_threshold = 0.9;

// Image parameters
static int workingResolution = 600000; // images res for feature extraction
static int defaultDisplayResolution = 600000; // images res for display
static int defaultOutputResolution = 2000000; // images res for final processing

// Filter parameters
//static float defaultThreshold = 0.025;
static float defaultThreshold = 0.225;

static float defaultStartOpacity = 0.5;
static float defaultEndOpacity = 1.0;

// Processing parameters
static Boolean defaultHighContrast = YES;

// Progress paramenters
static float defaultWarpedCornerProgressWeight = 1.0;
static float defaultAverageImageProgressWeight = 1.0;
static float defaultMaxDiffImageProgressWeight = 1.0;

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
    NSLog(@"TFSUtility initPrivate called");
    self = [super init];
    
    if (self)
    {
        
        __TFSUtilityArchive *archive = [self restoreUtilityParameters];
        
        if (archive)
        {
            NSLog(@"initializing TFSUtility from archive");
            _warpedCornersComplete = archive.warpedCornersComplete;
            _startOpacity = archive.startOpacity;
            _endOpacity = archive.endOpacity;
            _threshold = archive.threshold;
            _displayResolution = archive.displayResolution;
            _outputResolution = archive.outputResolution;
            
            _selectedImageIndexes = archive.selectedImageIndexes;
            _highContrastRegistration = archive.highContrastRegistration;
            
            _displayResolutionImage = archive.displayResolutionImage;
            _displayResolutionImageInverted = archive.displayResolutionImageInverted;
            _fullResolutionImage = archive.fullResolutionImage;
            _outputResolutionImage = archive.outputResolutionImage;
            
            _validDisplayResolutionImage = archive.validDisplayResolutionImage;
            _validFullResolutionImage = archive.validFullResolutionImage;
            _validOutputResolutionImage = archive.validOutputResolutionImage;
            
            _minimumPhotoNumber = archive.minimumPhotoNumber;
            
            _imageIndexes = archive.imageIndexes;
            _keyImageIndex = archive.keyImageIndex;
            _fullResolutionAverageImage = archive.fullResolutionAverageImage;
            _displayResolutionAverageImage = archive.displayResolutionAverageImage;
            _outputResolutionAverageImage = archive.outputResolutionAverageImage;
            
            _warpedCorners = archive.warpedCorners;
            
            _alignmentScaleFactor = archive.alignmentScaleFactor;
            _displayScaleFactor = archive.displayScaleFactor;
            _outputScaleFactor = archive.outputScaleFactor;
            
            _validWarpedCorners = archive.validWarpedCorners;
            _validDisplayResolutionAverageImage = archive.validDisplayResolutionAverageImage;
            _validFullResolutionAverageImage = archive.validFullResolutionAverageImage;
            _validOutputResolutionAverageImage = archive.validOutputResolutionAverageImage;
            
            _warpedCornerProgressWeight = archive.warpedCornerProgressWeight;
            _averageImageProgressWeight = archive.averageImageProgressWeight;
            _maxDiffImageProgressWeight = archive.maxDiffImageProgressWeight;
            _progress = archive.progress;
        }
        else
        {
            NSLog(@"initializing TFSUtility fresh");
            
            // Set minimum number of photos that can be stamped
            _minimumPhotoNumber = [NSNumber numberWithInt:4];
            
            // Set threshold to default
            _threshold = [NSNumber numberWithFloat:defaultThreshold];
            
            // Set opacities to default
            _startOpacity = [NSNumber numberWithFloat:defaultStartOpacity];
            _endOpacity = [NSNumber numberWithFloat:defaultEndOpacity];
            
            // Set displyResolution to default
            _displayResolution = [NSNumber numberWithInteger:defaultDisplayResolution];
            
            // Set outputResolution to default
            // NOTE: This must call the sythesized setter.  Hmm.  Now thinking nope.
            // TODO: I think there must be a latent bug here and with displayResolution, since we set the resultion here
            // but have not set a keyImageIndex.
            // TODO: This is cleaned up with the call to update below, however, not sure it would work if archive happened
            // in the middle of processing images
            // TODO: Test archiving if stopped in the middle of processing images
            _outputResolution = [NSNumber numberWithInteger:defaultOutputResolution];
            
            // Set highContrast to default
            _highContrastRegistration = defaultHighContrast;
            
            // Set progress weights and progress
            _warpedCornerProgressWeight = defaultWarpedCornerProgressWeight;
            _averageImageProgressWeight = defaultAverageImageProgressWeight;
            _maxDiffImageProgressWeight = defaultMaxDiffImageProgressWeight;
            _progress = 0.0;
            
            [self update];
        }
    }
    return self;
}

- (void)update
{
    @autoreleasepool {
        
        // Reset the warped corners boolean
        _validWarpedCorners = NO;
        
        // Reset the valid images booleans
        _validDisplayResolutionAverageImage = NO;
        _validFullResolutionAverageImage = NO;
        _validOutputResolutionAverageImage = NO;
        _validDisplayResolutionImage = NO;
        _validFullResolutionImage = NO;
        _validOutputResolutionImage = NO;
        
        //TODO: Nullify any images stored as properties
        
        TFSPhotoStore *photoStore = [TFSPhotoStore photoStore];
        
        if (photoStore.count > 0) //verify that photoStore actually has photos
        {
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
            
            // Calculate the alignmentScaleFactor (for alignment)
            CIImage *image = [photoStore imageAtIndex:self.keyImageIndex];
            int fullResolution = image.extent.size.width * image.extent.size.height;
            _alignmentScaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, workingResolution)];
            
            // Calculate the displayScaleFactor
            _displayScaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, [_displayResolution intValue])];
            
            // Calculate the outputScaleFactor
            _outputScaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, [_outputResolution intValue])];
            
            image = nil;
        }
    }
}

- (void)computeWarpedCorners
{
    
    @autoreleasepool {
        // Allocate semi-persistant/reused structures
        CIImage *workingCIImage;
        cv::Mat key_image_descriptors;
        std::vector<cv::KeyPoint> key_image_keypoints;
        
        float progressIncrement = self.warpedCornerProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        // Process keyImage
        @autoreleasepool {
            workingCIImage = [[TFSPhotoStore photoStore] scaledImageAtIndex:self.keyImageIndex
                                                                scaleFactor:self.alignmentScaleFactor];
            TSImageCorners *keyImageCorners = [TSImageCorners rect2Corners:workingCIImage.extent];
            
            self.warpedCorners[self.keyImageIndex] = [TSImageCorners unscaleCorners:keyImageCorners
                                                                        scaleFactor:self.alignmentScaleFactor];
            
            cv::Mat ppKeyImageMat;
            ppKeyImageMat = [workingCIImage CVMat3];
            ppKeyImageMat = preprocessImageGrayScale(ppKeyImageMat);
            
            if (self.highContrastRegistration)
            {
                ppKeyImageMat = preprocessImageCLAHE(ppKeyImageMat);
            }
            
            
            computeKeyPointsAndDescriptors_AKAZE(ppKeyImageMat, key_image_keypoints, key_image_descriptors);
            
            self.progress += progressIncrement;
            if (self.progressUser)
            {
                [self.progressUser progressAt:self.progress];
            }
            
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
                                                                    scaleFactor:self.alignmentScaleFactor];
                // get corners (and unscale)
                TSImageCorners *corners = [TSImageCorners rect2Corners:workingCIImage.extent];
                corners = [TSImageCorners unscaleCorners:corners
                                             scaleFactor:self.alignmentScaleFactor];
                
                // no need to scale keyImageCorners since already full scale
                TSImageCorners *keyImageCorners = self.warpedCorners[self.keyImageIndex];
                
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
                
                // check to see if number of matches is valid (4 or [much] more)
                if (matches.size() < 4)
                {
                    [self.progressUser unrelatedImages];
                    return;
                }
                
                //  correspond points
                std::vector<cv::Point2f> corr_points_key_image;
                std::vector<cv::Point2f> corr_points_image;
                correspondPoints(key_image_keypoints, img_scaled_keypoints, matches, corr_points_key_image, corr_points_image);
                
                //  get Homography
                cv::Mat img_homography;
                img_homography = findHomography(corr_points_image, corr_points_key_image, cv::RANSAC, repro_threshold);
                
                //  check to see if Homography is valid
                if (img_homography.empty())
                {
                    [self.progressUser unrelatedImages];
                    return;
                }
                // compute homographies for full size images to full size key image
                
                cv::Mat up_matrix;
                cv::Mat down_matrix;
                
                computeScalingUpMatrix([self.alignmentScaleFactor doubleValue], up_matrix);
                computeScalingDownMatrix([self.alignmentScaleFactor doubleValue], down_matrix);
                
                cv::Mat full_homography;
                computeFullSizeHomography(up_matrix, down_matrix, img_homography, full_homography);
                
                //  get WarpedCorners
                CVQuad cvCorners = [TSImageCorners corners2Struct:corners];
                CVQuad cvKeyImageCorners = [TSImageCorners corners2Struct:keyImageCorners];
                
                //NOTE: Fixed this to use the new warpedCorners function
                //cvCorners = warpCorners(cvCorners, full_homography);
                cvCorners = warpCorners(cvCorners, cvKeyImageCorners, full_homography);
                
                corners = [TSImageCorners struct2Corners:cvCorners];
                
                if (!self.warpedCorners){
                    self.warpedCorners = [[NSMutableArray alloc] init];
                }
                
                self.warpedCorners[i] = corners;
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
                
                workingCIImage = nil;
                ppImageMat.release();
            }
        }
    }
    
    self.validWarpedCorners = YES;
}


- (void)averageAllImagesForOutputResolution
{
    @autoreleasepool {
        
        // Set up progress
        float progressIncrement = self.averageImageProgressWeight/((float)[TFSPhotoStore photoStore].count * 2.0);
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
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
        
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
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
                
                @autoreleasepool {
                    // Warp the images to start with
                    [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                    TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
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
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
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
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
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
            self.progress += progressIncrement;
            if (self.progressUser)
            {
                [self.progressUser progressAt:self.progress];
            }
        }
        
        // save a pointer to the average image
        self.outputResolutionAverageImage = [imageAccumulatorDos image];
        imageAccumulatorDos = nil;
    }
    self.validOutputResolutionAverageImage = YES;
}

- (void)computeMaxDifferenceForOutputResolution
{
    
    
    float t;
    t = (double)cv::getTickCount();
    
    //TODO: See if this helps memory
    @autoreleasepool {
        self.outputResolutionImage = nil;
        // TODO:invalidate images?
    }
    
    @autoreleasepool {
        
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        //TODO: Implement bounding extent behavior
        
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
        
        // Create an image extent of the proper scale
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
        
        // Create an image accumulator with that extent
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the average image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:self.outputResolutionAverageImage dirtyRect:keyImageExtent];
        
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            @autoreleasepool {
                
                float t0;
                t0 = (double)cv::getTickCount();
                
                float t1;
                t1 = (double)cv::getTickCount();
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to retrieve image from photoStore: " << t1 << " milliseconds." << '\n';
                
                //TSImageCorners *corners = self.warpedCorners[i];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                
                t1 = (double)cv::getTickCount();
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to load corner into warpFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                
                // Feed warp filter into the diff filter
                [maxDiffFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed warpFilter-cropFilter into maxDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set average image in diff filter
                [maxDiffFilter setValue:self.outputResolutionAverageImage forKey:@"inputAverageImage"];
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
                NSLog(@"Opacity for this iteration is %f", opacity);
                opacity += incrementForOpacity;
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[maxDiffFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed maxDiffFilter into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                
                // Repeat
                t0 = 1000*((double)cv::getTickCount() - t0)/cv::getTickFrequency();
                std::cout << "Time to complete max diff iteration: " << t0 << " milliseconds." << '\n';
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        self.outputResolutionImage = [imageAccumulator image];
        
        // Create scaled display image
        CIFilter *scaleFilter = [CIFilter filterWithName:@"CILanczosScaleTransform"];
        [scaleFilter setValue:self.outputResolutionImage forKey:kCIInputImageKey];
        NSNumber *outputToDisplayScaleFactor = [NSNumber numberWithFloat:[self.displayScaleFactor floatValue]/[self.outputScaleFactor floatValue]];
        
        [scaleFilter setValue:outputToDisplayScaleFactor forKey:kCIInputScaleKey];
        self.displayResolutionImage = [scaleFilter valueForKey:kCIOutputImageKey];
        
        // TODO: use ci to invert displayResolutionImage
        //CIFilter *monoFilter = [CIFilter filterWithName:@"CIPhotoEffectMono"];
        //[monoFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        
        CIFilter *lineScreenFilter = [CIFilter filterWithName:@"CILineScreen"];
        //[lineScreenFilter setValue:[monoFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
        [lineScreenFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        [lineScreenFilter setValue:[CIVector vectorWithX:150.0 Y:150.0] forKey:@"inputCenter"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:0.0] forKey:@"inputAngle"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:6.0] forKey:@"inputWidth"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:0.5] forKey:@"inputSharpness"];
        
        //CIFilter *invertFilter = [CIFilter filterWithName:@"CIColorInvert"];
        //[invertFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        //self.displayResolutionImageInverted = [invertFilter valueForKey:kCIOutputImageKey];
        self.displayResolutionImageInverted = [lineScreenFilter valueForKey:kCIOutputImageKey];
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Max Difference: " << t << " milliseconds." << '\n';
    
    self.validOutputResolutionImage = YES;
    self.validDisplayResolutionImage = YES;
    [self.progressUser displayResolutionImageComplete];
    [self.progressUser outputResolutionImageComplete];
}


- (void)createOutputResolutionImage
{
    //TODO: Delete as this is testing related
    [self calibrationTestsNormalized:YES processInSRGB:NO threshold:(5.0/255)];
    
    float t;
    t = (double)cv::getTickCount();
    
    self.progress = 0.0;
    
    if (!self.validWarpedCorners)
    {
        self.warpedCornerProgressWeight = 0.66;
        self.averageImageProgressWeight = 0.33 * 0.66;
        self.maxDiffImageProgressWeight = 0.33 * 0.33;
        [self computeWarpedCorners];
        if (!self.validWarpedCorners)
        {
            return;
        }
        
        [self runParametricTestWithMinDiffFiltered:YES
                                   maxDiffFiltered:YES
                                     minDiffInSRGB:YES
                                     maxDiffInSRGB:YES
                                 minDiffNormalized:YES
                                 maxDiffNormalized:NO
                              useAverageNotMinDiff:NO
                                     averageInSRGB:YES
                                   noiseReduceMask:NO
                                  maxDiffThreshold:0.1
                                  filterRadiusSize:1.5
                                noiseReductionSize:1];
        
        //[self averageAllImagesForOutputResolution];
        [self averageAllImagesForOutputResolutionLinear];
        //[self computeMinDifferenceForOutputResolutionExpiremental];
        [self computeMinDifferenceForOutputResolutionExpirementalSRGB];
        //[self computeMaxDifferenceForOutputResolution];
        //[self computeMaxDifferenceForOutputResolutionExpiremental];
        [self computeMaxDifferenceForOutputResolutionExpirementalSRGB];
        
    }
    
    if (!self.validOutputResolutionAverageImage)
    {
        self.averageImageProgressWeight = 0.66;
        self.maxDiffImageProgressWeight = 0.33;
        //[self averageAllImagesForOutputResolution];
        [self averageAllImagesForOutputResolutionLinear];
        [self computeMinDifferenceForOutputResolutionExpirementalSRGB];
        //[self computeMaxDifferenceForOutputResolution];
        //[self computeMaxDifferenceForOutputResolutionExpiremental];
        [self computeMaxDifferenceForOutputResolutionExpirementalSRGB];
        
    }
    
    if (!self.validOutputResolutionImage)
    {
        //[self computeMinDifferenceForOutputResolutionExpiremental];
        [self computeMinDifferenceForOutputResolutionExpirementalSRGB];
        
        self.maxDiffImageProgressWeight = 1.0;
        //[self computeMaxDifferenceForOutputResolution];
        //[self computeMaxDifferenceForOutputResolutionExpiremental];
        [self computeMaxDifferenceForOutputResolutionExpirementalSRGB];
        
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete output resolution image: " << t << " milliseconds." << '\n';
}

#pragma mark - Archiving functions
- (NSString *)utilityParametersArchivePath
{
    NSArray *documentDirectories = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    
    NSString *documentDirectory = [documentDirectories firstObject];
    
    return [documentDirectory stringByAppendingPathComponent:@"utilityParameters.archive"];
}

- (BOOL)saveUtilityParameters
{
    __TFSUtilityArchive *archive = [[__TFSUtilityArchive alloc] init];
    
    archive.warpedCornersComplete = self.warpedCornersComplete;
    archive.startOpacity = self.startOpacity;
    archive.endOpacity = self.endOpacity;
    archive.threshold = self.threshold;
    archive.displayResolution = self.displayResolution;
    archive.outputResolution = self.outputResolution;
    
    archive.selectedImageIndexes = self.selectedImageIndexes;
    archive.highContrastRegistration = self.highContrastRegistration;
    
    archive.displayResolutionImage = self.displayResolutionImage;
    archive.displayResolutionImageInverted = self.displayResolutionImageInverted;
    archive.fullResolutionImage = self.fullResolutionImage;
    archive.outputResolutionImage = self.outputResolutionImage;
    
    archive.validDisplayResolutionImage = self.validDisplayResolutionImage;
    archive.validFullResolutionImage = self.validFullResolutionImage;
    archive.validOutputResolutionImage = self.validOutputResolutionImage;
    
    archive.minimumPhotoNumber = self.minimumPhotoNumber;
    
    
    archive.imageIndexes = self.imageIndexes;
    archive.keyImageIndex = self.keyImageIndex;
    archive.fullResolutionAverageImage = self.fullResolutionAverageImage;
    archive.displayResolutionAverageImage = self.displayResolutionAverageImage;
    archive.outputResolutionAverageImage = self.outputResolutionAverageImage;
    
    archive.warpedCorners = self.warpedCorners;
    
    archive.alignmentScaleFactor = self.alignmentScaleFactor;
    archive.displayScaleFactor = self.displayScaleFactor;
    archive.outputScaleFactor = self.outputScaleFactor;
    
    archive.validWarpedCorners = self.validWarpedCorners;
    archive.validDisplayResolutionAverageImage = self.validDisplayResolutionAverageImage;
    archive.validFullResolutionAverageImage = self.validFullResolutionAverageImage;
    archive.validOutputResolutionAverageImage = self.validOutputResolutionAverageImage;
    
    archive.warpedCornerProgressWeight = self.warpedCornerProgressWeight;
    archive.averageImageProgressWeight = self.averageImageProgressWeight;
    archive.maxDiffImageProgressWeight = self.maxDiffImageProgressWeight;
    archive.progress = self.progress;
    
    NSString *path = [self utilityParametersArchivePath];
    
    //Returns YES on success
    return [NSKeyedArchiver archiveRootObject:archive toFile:path];
}

- (__TFSUtilityArchive *)restoreUtilityParameters
{
    NSString *path = [self utilityParametersArchivePath];
    
    __TFSUtilityArchive *archive = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
    
    return archive;
}

#pragma mark - Expiremental Functions

- (void)calibrationTestsNormalized:(Boolean)normalized processInSRGB:(Boolean)inSRGB threshold:(float)threshold
{
    NSNumber *testThreshold = [NSNumber numberWithFloat:threshold];
    
    UIImage *grayBarUIImage = [UIImage imageNamed:@"GrayBar.png"];
    UIImage *grayGradientUIImage = [UIImage imageNamed:@"GrayGradient.png"];
    UIImage *redGreenBarUIImage = [UIImage imageNamed:@"RedGreenBar.png"];
    UIImage *redGradientUIImage = [UIImage imageNamed:@"RedGradient.png"];
    
    CIImage *grayBar = [[CIImage alloc] initWithCGImage:grayBarUIImage.CGImage];
    CIImage *grayGradient = [[CIImage alloc] initWithCGImage:grayGradientUIImage.CGImage];
    CIImage *redGreenBar = [[CIImage alloc] initWithCGImage:redGreenBarUIImage.CGImage];
    CIImage *redGradient = [[CIImage alloc] initWithCGImage:redGradientUIImage.CGImage];

    CIImage *colorOne = [CIImage imageWithColor:[CIColor colorWithRed:0.1 green:0.1 blue:0.1 alpha:1.0]];
    CIImage *colorTwo = [CIImage imageWithColor:[CIColor colorWithRed:0.2 green:0.2 blue:0.2 alpha:1.0]];
    CIImage *colorFive = [CIImage imageWithColor:[CIColor colorWithRed:0.5 green:0.5 blue:0.5 alpha:1.0]];
    
    // the makeColor filter will be used to make an image of the specified color
    CIFilter *makeColorFilter = [CIFilter filterWithName:@"TSMakeColorFilter"];
    
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.1] forKey:@"inputRed"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.1] forKey:@"inputGreen"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.1] forKey:@"inputBlue"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:1.0] forKey:@"inputAlpha"];
    CIImage *colorOneFromFilter = [makeColorFilter valueForKey:kCIOutputImageKey];
    
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.2] forKey:@"inputRed"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.2] forKey:@"inputGreen"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.2] forKey:@"inputBlue"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:1.0] forKey:@"inputAlpha"];
    CIImage *colorTwoFromFilter = [makeColorFilter valueForKey:kCIOutputImageKey];
    
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.5] forKey:@"inputRed"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.5] forKey:@"inputGreen"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:0.5] forKey:@"inputBlue"];
    [makeColorFilter setValue:[NSNumber numberWithFloat:1.0] forKey:@"inputAlpha"];
    CIImage *colorFiveFromFilter = [makeColorFilter valueForKey:kCIOutputImageKey];
    
    // See what normalizing does
    CIFilter *normalizeFilter = [CIFilter filterWithName:@"TSNormalizedColorFilter"];
    
    // The diff mask filter will be used to produce an image mask based on diff of image vs average image
    // The diff color filter is used for troubleshooting
    
    CIFilter *diffMaskFilter;
    CIFilter *diffColorFilter;
    if (normalized)
    {
        diffMaskFilter = [CIFilter filterWithName:@"TSNormalizedDiffMaskFilter"];
        diffColorFilter = [CIFilter filterWithName:@"TSNormalizedDiffColorFilter"];
        
    } else {
        diffMaskFilter = [CIFilter filterWithName:@"TSDiffMaskFilter"];
        diffColorFilter = [CIFilter filterWithName:@"TSDiffColorFilter"];
    }
    
    // The linear and sRGB conversion filters
    CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
    CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
    
    // Test Conversion Filters
    [sRGBToLinearFilter setValue:redGreenBar forKey:@"inputImage"];
    CIImage *conversionTestLin = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
    
    [linearToSRGBFilter setValue:conversionTestLin forKey:@"inputImage"];
    CIImage *conversionTestSRGB = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
    
    // Gray Images
    if (inSRGB)
    {
        [linearToSRGBFilter setValue:grayBar forKey:@"inputImage"];
        grayBar = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
        [linearToSRGBFilter setValue:grayGradient forKey:@"inputImage"];
        grayGradient = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
    }
    
    [diffMaskFilter setValue:grayBar forKey:@"inputImage"];
    [diffMaskFilter setValue:grayGradient forKey:@"inputAverageImage"];
    [diffMaskFilter setValue:testThreshold forKey:@"inputThreshold"];
    
    [diffColorFilter setValue:grayBar forKey:@"inputImage"];
    [diffColorFilter setValue:grayGradient forKey:@"inputAverageImage"];
    
    CIImage *grayBarNorm;
    CIImage *grayGradientNorm;
    [normalizeFilter setValue:grayBar forKey:@"inputImage"];
    grayBarNorm = [normalizeFilter valueForKey:kCIOutputImageKey];
    [normalizeFilter setValue:grayGradient forKey:@"inputImage"];
    grayGradientNorm = [normalizeFilter valueForKey:kCIOutputImageKey];
    
    CIImage *diffMaskGray;
    CIImage *diffColorGray;
    if (inSRGB)
    {
        [sRGBToLinearFilter setValue:[diffMaskFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
        diffMaskGray = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        
        [sRGBToLinearFilter setValue:[diffColorFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
        diffColorGray = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        
        [sRGBToLinearFilter setValue:grayBarNorm forKey:@"inputImage"];
        grayBarNorm = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        [sRGBToLinearFilter setValue:grayGradientNorm forKey:@"inputImage"];
        grayGradientNorm = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        
    } else {
        diffMaskGray = [diffMaskFilter valueForKey:kCIOutputImageKey];
        diffColorGray = [diffColorFilter valueForKey:kCIOutputImageKey];
    }
    
    // Red Images
    if (inSRGB)
    {
        [linearToSRGBFilter setValue:redGreenBar forKey:@"inputImage"];
        redGreenBar = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
        [linearToSRGBFilter setValue:redGradient forKey:@"inputImage"];
        redGradient = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
    }
    
    [diffMaskFilter setValue:redGreenBar forKey:@"inputImage"];
    [diffMaskFilter setValue:redGradient forKey:@"inputAverageImage"];
    [diffMaskFilter setValue:testThreshold forKey:@"inputThreshold"];
    
    [diffColorFilter setValue:redGreenBar forKey:@"inputImage"];
    [diffColorFilter setValue:redGradient forKey:@"inputAverageImage"];
    
    CIImage *redGreenBarNorm;
    CIImage *redGradientNorm;
    [normalizeFilter setValue:redGreenBar forKey:@"inputImage"];
    redGreenBarNorm = [normalizeFilter valueForKey:kCIOutputImageKey];
    [normalizeFilter setValue:redGradient forKey:@"inputImage"];
    redGradientNorm = [normalizeFilter valueForKey:kCIOutputImageKey];
    
    CIImage *diffMaskRed;
    CIImage *diffColorRed;
    if (inSRGB)
    {
        [sRGBToLinearFilter setValue:[diffMaskFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
        diffMaskRed = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        
        [sRGBToLinearFilter setValue:[diffColorFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
        diffColorRed = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        
        [sRGBToLinearFilter setValue:redGreenBarNorm forKey:@"inputImage"];
        redGreenBarNorm = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        [sRGBToLinearFilter setValue:redGradientNorm forKey:@"inputImage"];
        redGradientNorm = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        
    } else {
        diffMaskRed = [diffMaskFilter valueForKey:kCIOutputImageKey];
        diffColorRed = [diffColorFilter valueForKey:kCIOutputImageKey];
    }
    
    NSLog(@"CalibrationTests Complete");
}

- (void)runParametricTestWithMinDiffFiltered:(Boolean)minDiffFiltered
                             maxDiffFiltered:(Boolean)maxDiffFiltered
                               minDiffInSRGB:(Boolean)minDiffInSRGB
                               maxDiffInSRGB:(Boolean)maxDiffInSRGB
                           minDiffNormalized:(Boolean)minDiffNormalized
                           maxDiffNormalized:(Boolean)maxDiffNormalized
                        useAverageNotMinDiff:(Boolean)useAverageNotMinDiff
                               averageInSRGB:(Boolean)averageInSRGB
                             noiseReduceMask:(Boolean)noiseReduceMask
                            maxDiffThreshold:(float)maxDiffThreshold
                            filterRadiusSize:(float)filterRadiusSize
                          noiseReductionSize:(int)noiseReductionSize
{
    //Average Images
    [self averageAllImagesForOutputResolutionExpiremental:averageInSRGB];
    
    //Compute minDiff
    [self computeMinDifferenceForOutputResolutionExpirementalNormalized:minDiffNormalized
                                                               filtered:minDiffFiltered
                                                                 inSRGB:minDiffInSRGB
                                                           filterRadius:filterRadiusSize];
    //Compute maxDiff
    [self computeMaxDifferenceForOutputResolutionExpirementalNormalized:maxDiffNormalized
                                                               filtered:maxDiffFiltered
                                                                 inSRGB:maxDiffInSRGB
                                                   useAverageNotMinDiff:useAverageNotMinDiff
                                                       noiseReducedMask:noiseReduceMask
                                                       maxDiffThreshold:maxDiffThreshold
                                                           filterRadius:filterRadiusSize
                                                     noiseReductionSize:noiseReductionSize];
    
    //Save Images
}

- (void)averageAllImagesForOutputResolutionExpiremental:(Boolean)averageInSRGB
{
    @autoreleasepool {
        
        // Set up progress
        float progressIncrement = self.averageImageProgressWeight/((float)[TFSPhotoStore photoStore].count * 2.0);
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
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
        
        // The linearToSRGBFilter is used to reverse the implicit conversion from SRGB to linear that occurs when the CI is created.
        CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
        CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
        
        // Create a black core image
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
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
                
                @autoreleasepool {
                    // Warp the images to start with
                    [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                    TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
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
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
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
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the mult filter
                //[multFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                if (averageInSRGB)
                {
                    // Feed warp output into the linear to rgb filter
                    [linearToSRGBFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                    // Feed the rgb to linear filter into the mult filter
                    [multFilter setValue:[linearToSRGBFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                    
                } else {
                    
                    // Feed warp output into the mult filter
                    [multFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                    
                }
                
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
            self.progress += progressIncrement;
            if (self.progressUser)
            {
                [self.progressUser progressAt:self.progress];
            }
        }
        
        if (averageInSRGB)
        {
            // convert back to linear
            [sRGBToLinearFilter setValue:[imageAccumulatorDos image] forKey:@"inputImage"];
            // save a pointer to the average image
            self.outputResolutionAverageImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
            
        } else {
            
            self.outputResolutionAverageImage = [imageAccumulatorDos image];
        }
        
        imageAccumulatorDos = nil;
    }
    self.validOutputResolutionAverageImage = YES;
}

- (void)computeMinDifferenceForOutputResolutionExpirementalNormalized:(Boolean)normalized
                                                             filtered:(Boolean)filtered
                                                               inSRGB:(Boolean)inSRGB
                                                         filterRadius:(float)filterRadius
{
    float t;
    t = (double)cv::getTickCount();
    
    @autoreleasepool {
        self.outputResolutionImage = nil;
    }
    
    @autoreleasepool {
        
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // set up the minDiffFilter based on the normalized parameter
        CIFilter *minDiffFilter;
        if (filtered)
        {
            if (normalized)
            {
                minDiffFilter = [CIFilter filterWithName:@"TSFilteredNormalizedMinDiffFilter"];
            } else {
                minDiffFilter = [CIFilter filterWithName:@"TSFilteredMinDiffFilter"];
            }
        } else {
            if (normalized)
            {
                minDiffFilter = [CIFilter filterWithName:@"TSNormalizedMinDiffFilter"];
            } else {
                minDiffFilter = [CIFilter filterWithName:@"TSMinDiffFilter"];
            }
        }
        
        // The gaussian blur filter
        CIFilter *blurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        
        
        // The linear and sRGB conversion filters
        CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
        CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
        
        
        CIImage *averageImage;
        
        if (inSRGB)
        {
            // Convert Average image into SRGB
            [linearToSRGBFilter setValue:self.outputResolutionAverageImage forKey:@"inputImage"];
            averageImage = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
            
        } else {
            averageImage = self.outputResolutionAverageImage;
        }
        
        // Create an image extent of the proper scale
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
        
        // Create an image accumulator with that extent
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Create a black core image for the accumulator to start with
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        
        
        // Try a difference color
        if (normalized)
        {
            black = [CIColor colorWithRed:1.0 green:1.0 blue:0.1 alpha:1.0];
            blackImage = [CIImage imageWithColor:black];
        }
        // Try using a HEAVILY Filtered average image as the base for image accumulator
        //[blurFilter setValue:averageImage forKey:@"inputImage"];
        //[blurFilter setValue:[NSNumber numberWithFloat:20.0] forKey:@"inputRadius"];
        //blackImage = [blurFilter valueForKey:kCIOutputImageKey];
        // Try inverting average image
        CIFilter *invertFilter = [CIFilter filterWithName:@"CIColorInvert"];
        [invertFilter setValue:averageImage forKey:@"inputImage"];
        //blackImage = [invertFilter valueForKey:kCIOutputImageKey];
        
        // Give the black image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
        
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            @autoreleasepool {
                
                float t0;
                t0 = (double)cv::getTickCount();
                
                float t1;
                t1 = (double)cv::getTickCount();
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to retrieve image from photoStore: " << t1 << " milliseconds." << '\n';
                
                //TSImageCorners *corners = self.warpedCorners[i];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                
                t1 = (double)cv::getTickCount();
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to load corner into warpFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                
                CIImage *inputImage;
                
                if (inSRGB)
                {
                    // Feed warp filter into the Linear to SRGB Filter
                    [linearToSRGBFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
                    inputImage = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
                    
                } else {
                    inputImage = [warpFilter valueForKey:kCIOutputImageKey];
                }
                
                // Feed inputImage into the diff filter
                [minDiffFilter setValue:inputImage forKey:kCIInputImageKey];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set average image in diff filter
                [minDiffFilter setValue:averageImage forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // set diff image in diff filter
                [minDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed imageAccumulator image into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                if (filtered)
                {
                    [blurFilter setValue:inputImage forKey:kCIInputImageKey];
                    [blurFilter setValue:[NSNumber numberWithFloat:filterRadius] forKey:@"inputRadius"];
                    CIImage *filteredInputImage = [blurFilter valueForKey:kCIOutputImageKey];
                    [blurFilter setValue:averageImage forKey:kCIInputImageKey];
                    [blurFilter setValue:[NSNumber numberWithFloat:filterRadius] forKey:@"inputRadius"];
                    CIImage *filteredAverageImage = [blurFilter valueForKey:kCIOutputImageKey];
                    
                    [minDiffFilter setValue:filteredInputImage forKey:@"inputFilteredImage"];
                    [minDiffFilter setValue:filteredAverageImage forKey:@"inputFilteredAverageImage"];
                }
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[minDiffFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed minDiffFilter into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                // Repeat
                t0 = 1000*((double)cv::getTickCount() - t0)/cv::getTickFrequency();
                std::cout << "Time to complete min diff iteration: " << t0 << " milliseconds." << '\n';
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        //self.outputResolutionImage = [imageAccumulator image];
        
        CIImage *minDiffImage;
        if (inSRGB)
        {
            // Convert back to Linear
            [sRGBToLinearFilter setValue:[imageAccumulator image] forKey:@"inputImage"];
            minDiffImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        } else {
            minDiffImage = [imageAccumulator image];
        }
        
        self.outputResolutionMinDiffImage = minDiffImage;
        
        NSLog(@"Min Diff Complete");
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Min Difference: " << t << " milliseconds." << '\n';
    
}

- (void)computeMaxDifferenceForOutputResolutionExpirementalNormalized:(Boolean)normalized
                                                             filtered:(Boolean)filtered
                                                               inSRGB:(Boolean)inSRGB
                                                 useAverageNotMinDiff:(Boolean)useAverageNotMinDiff
                                                     noiseReducedMask:(Boolean)noiseReduceMask
                                                     maxDiffThreshold:(float)maxDiffThreshold
                                                         filterRadius:(float)filterRadius
                                                   noiseReductionSize:(int)noiseReductionSize
{
    
    float t;
    t = (double)cv::getTickCount();
    
    @autoreleasepool {
        self.outputResolutionImage = nil;
    }
    
    @autoreleasepool {
        
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        // Set up opacity parameters (consider moving to static)
        float startingOpacity = [self.startOpacity floatValue];
        float endingOpacity = [self.endOpacity floatValue];
        float incrementForOpacity = (endingOpacity - startingOpacity)/((float)self.selectedImageIndexes.count - 1.0);
        float opacity = startingOpacity;
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The blur filter will be used to blur input and average images ahead of applying the diff mask filter
        
        // The diff mask filter will be used to produce an image mask based on diff of image vs average image
        CIFilter *diffMaskFilter;
        if (normalized)
        {
            diffMaskFilter = [CIFilter filterWithName:@"TSNormalizedDiffMaskFilter"];
        } else {
            diffMaskFilter = [CIFilter filterWithName:@"TSDiffMaskFilter"];
        }
        
        // The diff color filter is used for troubleshooting
        CIFilter *diffColorFilter;
        if (normalized)
        {
            diffColorFilter = [CIFilter filterWithName:@"TSNormalizedDiffColorFilter"];
        } else {
            diffColorFilter = [CIFilter filterWithName:@"TSDiffColorFilter"];
        }
        
        // The compositeBackground filter will be used to produce a composite background image iteratively
        CIFilter *compositeBackgroundFilter = [CIFilter filterWithName:@"TSCompositeBackgroundFilter"];
        
        // The compositeForeground filter will be used to produce a composite foreground image iteratively
        CIFilter *compositeForegroundFilter = [CIFilter filterWithName:@"TSCompositeForegroundFilter"];
        
        // The compositeImage filter will be used to composite the background and foreground images into the final output image
        CIFilter *compositeImageFilter = [CIFilter filterWithName:@"TSCompositeImageFilter"];
        
        // The linear and sRGB conversion filters
        CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
        CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
        
        // Just for kicks
        CIFilter *normalizedFilter = [CIFilter filterWithName:@"TSNormalizedColorFilter"];
        
        // Blur Filter
        CIFilter *blurFilter = [CIFilter filterWithName:@"CIGaussianBlur"];
        [blurFilter setValue:[NSNumber numberWithFloat:filterRadius] forKey:@"inputRadius"];
        
        // Create an image extent of the proper scale
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
        
        // Create two image accumulators with the key image extent
        CIImageAccumulator *backgroundImageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                                 format:kCIFormatRGBAh
                                                                                             colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        CIImageAccumulator *foregroundImageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                                 format:kCIFormatRGBAh
                                                                                             colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        
        CIImage *minDiffImage;
        if (useAverageNotMinDiff)
        {
            minDiffImage = self.outputResolutionAverageImage;
        } else {
            minDiffImage = self.outputResolutionMinDiffImage;
        }
        
        if (inSRGB)
        {
            // Give the min diff image to the background accumulator to start with (process back to sRGB)
            [linearToSRGBFilter setValue:minDiffImage forKey:@"inputImage"];
            minDiffImage = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
        }
        
        [backgroundImageAccumulator setImage:minDiffImage dirtyRect:keyImageExtent];
        
        // Create a black core image for the foreground accumulator to start with
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        [foregroundImageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
        
        CIImage *filteredMinDiffImage;
        if (filtered)
        {
            [blurFilter setValue:minDiffImage forKey:@"inputImage"];
            filteredMinDiffImage = [blurFilter valueForKey:kCIOutputImageKey];
        }
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            @autoreleasepool {
                
                float t0;
                t0 = (double)cv::getTickCount();
                
                float t1;
                t1 = (double)cv::getTickCount();
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to retrieve image from photoStore: " << t1 << " milliseconds." << '\n';
                
                //TSImageCorners *corners = self.warpedCorners[i];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                
                t1 = (double)cv::getTickCount();
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to load corner into warpFilter: " << t1 << " milliseconds." << '\n';
                
                
                // Store the output of the warp filter
                CIImage *inputImage;
                if (inSRGB)
                {
                    // Feed the warp filter into the Linear to sRGB filter
                    [linearToSRGBFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
                    inputImage = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
                } else {
                    inputImage = [warpFilter valueForKey:kCIOutputImageKey];
                }
                
                [normalizedFilter setValue:inputImage forKey:@"inputImage"];
                CIImage *normalizedInputImage = [normalizedFilter valueForKey:kCIOutputImageKey];
                [normalizedFilter setValue:minDiffImage forKey:@"inputImage"];
                CIImage *normalizedMinDiffImage = [normalizedFilter valueForKey:kCIOutputImageKey];
                
                
                // TODO:Consider bluring inputImage here
                CIImage *filteredInputImage;
                if (filtered)
                {
                    [blurFilter setValue:inputImage forKey:@"inputImage"];
                    filteredInputImage = [blurFilter valueForKey:kCIOutputImageKey];
                }
                
                // Feed the diffMask filter
                
                // feed inputImage to diffMaskFilter
                t1 = (double)cv::getTickCount();
                if (filtered)
                {
                    [diffMaskFilter setValue:filteredInputImage forKey:@"inputImage"];
                } else {
                    [diffMaskFilter setValue:inputImage forKey:@"inputImage"];
                }
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // feed min diff image in diff filter
                if (filtered)
                {
                    [diffMaskFilter setValue:filteredMinDiffImage forKey:@"inputAverageImage"];
                } else {
                    [diffMaskFilter setValue:minDiffImage forKey:@"inputAverageImage"];
                }
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set threshold in diff filter
                [diffMaskFilter setValue:[NSNumber numberWithFloat:maxDiffThreshold] forKey:@"inputThreshold"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set threshold into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                // Store the output of the diffMask filter
                CIImage *inputMask = [diffMaskFilter valueForKey:kCIOutputImageKey];
                
                // Feed the diffColor filter
                
                // feed inputImage to diffColorFilter
                t1 = (double)cv::getTickCount();
                [diffColorFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into diffColorFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // feed average image in diffColor filter
                [diffColorFilter setValue:minDiffImage forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into diffColorFilter: " << t1 << " milliseconds." << '\n';
                
                // Store the output of the diffColor filter
                CIImage *inputMaskColor;
                if (inSRGB)
                {
                    [sRGBToLinearFilter setValue:[diffColorFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                    inputMaskColor = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
                    
                } else {
                    inputMaskColor = [diffColorFilter valueForKey:kCIOutputImageKey];
                }
                
                // TODO:Consider noise reduction on mask via contraction/expansion
                if (noiseReduceMask)
                {
                    // apply noise reduction here
                }
                // Feed the compositeForegroundFilter
                
                // Feed inputImage to compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputmask into compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:inputMask forKey:@"inputImageMask"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputMask into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputCompositeForeground into compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:[foregroundImageAccumulator image] forKey:@"inputCompositeForeground"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputCompositeForeground into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Set opacity in compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:[NSNumber numberWithFloat:opacity] forKey:@"inputOpacity"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set opacity into maxDiffFilter: " << t1 << " milliseconds." << '\n';
                
                // Update opacity
                NSLog(@"Opacity for this iteration is %f", opacity);
                opacity += incrementForOpacity;
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the compositeForegroundfilter back into the image accumulator
                [foregroundImageAccumulator setImage:[compositeForegroundFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed compositeForegound into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                
                // Feed the compositeBackgroundFilter
                
                // Feed inputImage to compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputmask into compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:inputMask forKey:@"inputImageMask"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputMask into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputCompositeBackground into compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:[backgroundImageAccumulator image] forKey:@"inputCompositeBackground"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputCompositeBackground into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the compositeBackgroundFilter back into the image accumulator
                [backgroundImageAccumulator setImage:[compositeBackgroundFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed compositeForegound into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                ////////HERE HERE is where to pick up with TSCompositeImageFilter
                
                
                // Repeat
                t0 = 1000*((double)cv::getTickCount() - t0)/cv::getTickFrequency();
                std::cout << "Time to complete max diff iteration: " << t0 << " milliseconds." << '\n';
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        
        //TODO: Verify timing
        [compositeImageFilter setValue:[foregroundImageAccumulator image] forKey:@"inputCompositeForeground"];
        
        [compositeImageFilter setValue:[backgroundImageAccumulator image] forKey:@"inputCompositeBackground"];
        
        if (inSRGB)
        {
            //Feed composite image into SRGBtoLinear Filter
            [sRGBToLinearFilter setValue:[compositeImageFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
            self.outputResolutionImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        } else {
            self.outputResolutionImage = [compositeImageFilter valueForKey:kCIOutputImageKey];
        }
        
        
        // Create scaled display image
        CIFilter *scaleFilter = [CIFilter filterWithName:@"CILanczosScaleTransform"];
        [scaleFilter setValue:self.outputResolutionImage forKey:kCIInputImageKey];
        NSNumber *outputToDisplayScaleFactor = [NSNumber numberWithFloat:[self.displayScaleFactor floatValue]/[self.outputScaleFactor floatValue]];
        
        [scaleFilter setValue:outputToDisplayScaleFactor forKey:kCIInputScaleKey];
        self.displayResolutionImage = [scaleFilter valueForKey:kCIOutputImageKey];
        
        // TODO: use ci to invert displayResolutionImage
        //CIFilter *monoFilter = [CIFilter filterWithName:@"CIPhotoEffectMono"];
        //[monoFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        
        CIFilter *lineScreenFilter = [CIFilter filterWithName:@"CILineScreen"];
        //[lineScreenFilter setValue:[monoFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
        [lineScreenFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        [lineScreenFilter setValue:[CIVector vectorWithX:150.0 Y:150.0] forKey:@"inputCenter"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:0.0] forKey:@"inputAngle"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:6.0] forKey:@"inputWidth"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:0.5] forKey:@"inputSharpness"];
        
        //CIFilter *invertFilter = [CIFilter filterWithName:@"CIColorInvert"];
        //[invertFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        //self.displayResolutionImageInverted = [invertFilter valueForKey:kCIOutputImageKey];
        self.displayResolutionImageInverted = [lineScreenFilter valueForKey:kCIOutputImageKey];
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Max Difference: " << t << " milliseconds." << '\n';
    
    self.validOutputResolutionImage = YES;
    self.validDisplayResolutionImage = YES;
    [self.progressUser displayResolutionImageComplete];
    [self.progressUser outputResolutionImageComplete];

}


- (void)averageAllImagesForOutputResolutionLinear
{
    @autoreleasepool {
        
        // Set up progress
        float progressIncrement = self.averageImageProgressWeight/((float)[TFSPhotoStore photoStore].count * 2.0);
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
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
        
        // The linearToSRGBFilter is used to reverse the implicit conversion from SRGB to linear that occurs when the CI is created.
        CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
        CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
        
        // Create a black core image
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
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
                
                @autoreleasepool {
                    // Warp the images to start with
                    [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                    TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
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
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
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
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                // Feed warp output into the mult filter
                //[multFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
                //TODO:Testing
                // Feed warp output into the linear to rgb filter
                [linearToSRGBFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                // Feed the rgb to linear filter into the mult filter
                [multFilter setValue:[linearToSRGBFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                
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
            self.progress += progressIncrement;
            if (self.progressUser)
            {
                [self.progressUser progressAt:self.progress];
            }
        }
        
        // convert back to linear
        [sRGBToLinearFilter setValue:[imageAccumulatorDos image] forKey:@"inputImage"];
        // save a pointer to the average image
        self.outputResolutionAverageImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        imageAccumulatorDos = nil;
    }
    self.validOutputResolutionAverageImage = YES;
}

- (void)computeMinDifferenceForOutputResolutionExpiremental
{
    float t;
    t = (double)cv::getTickCount();
    
    @autoreleasepool {
        self.outputResolutionImage = nil;
    }
    
    @autoreleasepool {
        
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The diff filter will be used to extract the diff from the series of images
        CIFilter *minDiffFilter = [CIFilter filterWithName:@"TSMinDiffFilter"];
        
        // The linear and sRGB conversion filters
        CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
        CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
        
        
        // Create an image extent of the proper scale
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
        
        // Create an image accumulator with that extent
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Create a black core image for the accumulator to start with
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        
        // Give the black image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
        
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            @autoreleasepool {
                
                float t0;
                t0 = (double)cv::getTickCount();
                
                float t1;
                t1 = (double)cv::getTickCount();
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to retrieve image from photoStore: " << t1 << " milliseconds." << '\n';
                
                //TSImageCorners *corners = self.warpedCorners[i];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                
                t1 = (double)cv::getTickCount();
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to load corner into warpFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                
                // Feed warp filter to Linear filter into the diff filter
                [minDiffFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed warpFilter-cropFilter into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set average image in diff filter
                [minDiffFilter setValue:self.outputResolutionAverageImage forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // set diff image in diff filter
                [minDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed imageAccumulator image into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[minDiffFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed minDiffFilter into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                
                // Repeat
                t0 = 1000*((double)cv::getTickCount() - t0)/cv::getTickFrequency();
                std::cout << "Time to complete min diff iteration: " << t0 << " milliseconds." << '\n';
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        //self.outputResolutionImage = [imageAccumulator image];
        CIImage *minDiffImage = [imageAccumulator image];
        
        //TODO Clean this up later
        self.outputResolutionMinDiffImage = minDiffImage;
        
        NSLog(@"Min Diff Complete");
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Min Difference: " << t << " milliseconds." << '\n';

}


- (void)computeMinDifferenceForOutputResolutionExpirementalSRGB
{
    float t;
    t = (double)cv::getTickCount();
    
    @autoreleasepool {
        self.outputResolutionImage = nil;
    }
    
    @autoreleasepool {
        
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The diff filter will be used to extract the diff from the series of images
        CIFilter *minDiffFilter = [CIFilter filterWithName:@"TSMinDiffFilter"];
        
        // The linear and sRGB conversion filters
        CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
        CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
        
        
        // Create an image extent of the proper scale
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
        
        // Create an image accumulator with that extent
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Create a black core image for the accumulator to start with
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        
        // Give the black image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
        
        // Convert Average image into SRGB
        [linearToSRGBFilter setValue:self.outputResolutionAverageImage forKey:@"inputImage"];
        CIImage *sRGBAverageImage = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            @autoreleasepool {
                
                float t0;
                t0 = (double)cv::getTickCount();
                
                float t1;
                t1 = (double)cv::getTickCount();
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to retrieve image from photoStore: " << t1 << " milliseconds." << '\n';
                
                //TSImageCorners *corners = self.warpedCorners[i];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                
                t1 = (double)cv::getTickCount();
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to load corner into warpFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                
                // Feed warp filter into the Linear to SRGB Filter
                [linearToSRGBFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
                //CIImage *inputImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
                
                // Feed Linear to SRGB filter into the diff filter
                [minDiffFilter setValue:[linearToSRGBFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed warpFilter-cropFilter into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set average image in diff filter
                [minDiffFilter setValue:sRGBAverageImage forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // set diff image in diff filter
                [minDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed imageAccumulator image into minDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the diff filter back into the image accumulator
                [imageAccumulator setImage:[minDiffFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed minDiffFilter into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                
                // Repeat
                t0 = 1000*((double)cv::getTickCount() - t0)/cv::getTickFrequency();
                std::cout << "Time to complete min diff iteration: " << t0 << " milliseconds." << '\n';
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        //self.outputResolutionImage = [imageAccumulator image];
        // Convert back to Linear
        [sRGBToLinearFilter setValue:[imageAccumulator image] forKey:@"inputImage"];
        
        CIImage *minDiffImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey]  ;
        
        //TODO Clean this up later
        self.outputResolutionMinDiffImageSRGBProcessed = minDiffImage;
        
        NSLog(@"Min Diff Complete");
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Min Difference: " << t << " milliseconds." << '\n';
    
}

- (void)computeMaxDifferenceForOutputResolutionExpiremental
{
    
    //TODO: DELETE FOR TESTING ONLY:
    self.threshold = [NSNumber numberWithFloat:0.001];
    
    float t;
    t = (double)cv::getTickCount();
    
    //TODO: See if this helps memory
    @autoreleasepool {
        self.outputResolutionImage = nil;
        // TODO:invalidate images?
    }
    
    @autoreleasepool {
        
        //TODO: Adjust progressIncrement according to timing studies
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        //TODO: Implement bounding extent behavior
        
        // Set up opacity parameters (consider moving to static)
        float startingOpacity = [self.startOpacity floatValue];
        float endingOpacity = [self.endOpacity floatValue];
        float incrementForOpacity = (endingOpacity - startingOpacity)/((float)self.selectedImageIndexes.count - 1.0);
        float opacity = startingOpacity;
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The blur filter will be used to blur input and average images ahead of applying the diff mask filter
        
        // The diff mask filter will be used to produce an image mask based on diff of image vs average image
        CIFilter *diffMaskFilter = [CIFilter filterWithName:@"TSDiffMaskFilter"];
        
        // The diff color filter is used for troubleshooting
        CIFilter *diffColorFilter = [CIFilter filterWithName:@"TSDiffColorFilter"];
        
        // The compositeBackground filter will be used to produce a composite background image iteratively
        CIFilter *compositeBackgroundFilter = [CIFilter filterWithName:@"TSCompositeBackgroundFilter"];
        
        // The compositeForeground filter will be used to produce a composite foreground image iteratively
        CIFilter *compositeForegroundFilter = [CIFilter filterWithName:@"TSCompositeForegroundFilter"];
        
        // The compositeImage filter will be used to composite the background and foreground images into the final output image
        CIFilter *compositeImageFilter = [CIFilter filterWithName:@"TSCompositeImageFilter"];
        
        // The linear and sRGB conversion filters
        CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
        CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
        
        // Create an image extent of the proper scale
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
        
        // Create two image accumulators with the key image extent
        CIImageAccumulator *backgroundImageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                                 format:kCIFormatRGBAh
                                                                                             colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        CIImageAccumulator *foregroundImageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                                 format:kCIFormatRGBAh
                                                                                             colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the average image to the background accumulator to start with
        [backgroundImageAccumulator setImage:self.outputResolutionAverageImage dirtyRect:keyImageExtent];
        
        // Create a black core image for the foreground accumulator to start with
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        [foregroundImageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
        
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            @autoreleasepool {
                
                float t0;
                t0 = (double)cv::getTickCount();
                
                float t1;
                t1 = (double)cv::getTickCount();
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to retrieve image from photoStore: " << t1 << " milliseconds." << '\n';
                
                //TSImageCorners *corners = self.warpedCorners[i];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                
                t1 = (double)cv::getTickCount();
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to load corner into warpFilter: " << t1 << " milliseconds." << '\n';
                
                
                // Store the output of the warp filter
                //CIImage *inputImage = [warpFilter valueForKey:kCIOutputImageKey];
                
                
                // Feed the warp filter into the sRGB to Linear filter
                t1 = (double)cv::getTickCount();
                [sRGBToLinearFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
                CIImage *inputImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to convert sRGB to Linear: " << t1 << " milliseconds." << '\n';
                
                // Convert Average image [now handled in averageImageGeneration]
                //t1 = (double)cv::getTickCount();
                //[sRGBToLinearFilter setValue:self.outputResolutionAverageImage forKey:@"inputImage"];
                //self.outputResolutionAverageImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
                //t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                //std::cout << "Time to convert sRGB to Linear: " << t1 << " milliseconds." << '\n';
                
                // TODO:Consider bluring inputImage and averageImage here
                
                
                
                // Feed the diffMask filter
                
                // feed inputImage to diffMaskFilter
                t1 = (double)cv::getTickCount();
                [diffMaskFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // feed average image in diff filter
                [diffMaskFilter setValue:self.outputResolutionAverageImage forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set threshold in diff filter
                [diffMaskFilter setValue:self.threshold forKey:@"inputThreshold"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set threshold into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                // Store the output of the diffMask filter
                CIImage *inputMask = [diffMaskFilter valueForKey:kCIOutputImageKey];
                
                // Feed the diffColor filter
                
                // feed inputImage to diffColorFilter
                t1 = (double)cv::getTickCount();
                [diffColorFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into diffColorFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // feed average image in diffColor filter
                [diffColorFilter setValue:self.outputResolutionAverageImage forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into diffColorFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set threshold in diffColor filter
                [diffColorFilter setValue:self.threshold forKey:@"inputThreshold"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set threshold into diffColorFilter: " << t1 << " milliseconds." << '\n';
                
                // Store the output of the diffColor filter
                [sRGBToLinearFilter setValue:[diffColorFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                CIImage *inputMaskColor = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
                
                //CIImage *inputMaskColor = [diffColorFilter valueForKey:kCIOutputImageKey];
                
                
                // TODO:Consider noise reduction on mask via contraction/expansion
                
                // Feed the compositeForegroundFilter
                
                // Feed inputImage to compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputmask into compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:inputMask forKey:@"inputImageMask"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputMask into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputCompositeForeground into compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:[foregroundImageAccumulator image] forKey:@"inputCompositeForeground"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputCompositeForeground into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Set opacity in compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:[NSNumber numberWithFloat:opacity] forKey:@"inputOpacity"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set opacity into maxDiffFilter: " << t1 << " milliseconds." << '\n';
                
                // Update opacity
                NSLog(@"Opacity for this iteration is %f", opacity);
                opacity += incrementForOpacity;
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the compositeForegroundfilter back into the image accumulator
                [foregroundImageAccumulator setImage:[compositeForegroundFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed compositeForegound into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                
                // Feed the compositeBackgroundFilter
                
                // Feed inputImage to compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputmask into compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:inputMask forKey:@"inputImageMask"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputMask into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputCompositeBackground into compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:[backgroundImageAccumulator image] forKey:@"inputCompositeBackground"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputCompositeBackground into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                ////////HERE HERE is where to pick up with TSCompositeImageFilter
                
                
                // Repeat
                t0 = 1000*((double)cv::getTickCount() - t0)/cv::getTickFrequency();
                std::cout << "Time to complete max diff iteration: " << t0 << " milliseconds." << '\n';
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        
        //TODO: Verify timing
        [compositeImageFilter setValue:[foregroundImageAccumulator image] forKey:@"inputCompositeForeground"];
        
        [compositeImageFilter setValue:[backgroundImageAccumulator image] forKey:@"inputCompositeBackground"];
        
        
        self.outputResolutionImage = [compositeImageFilter valueForKey:kCIOutputImageKey];
        
        // Create scaled display image
        CIFilter *scaleFilter = [CIFilter filterWithName:@"CILanczosScaleTransform"];
        [scaleFilter setValue:self.outputResolutionImage forKey:kCIInputImageKey];
        NSNumber *outputToDisplayScaleFactor = [NSNumber numberWithFloat:[self.displayScaleFactor floatValue]/[self.outputScaleFactor floatValue]];
        
        [scaleFilter setValue:outputToDisplayScaleFactor forKey:kCIInputScaleKey];
        self.displayResolutionImage = [scaleFilter valueForKey:kCIOutputImageKey];
        
        // TODO: use ci to invert displayResolutionImage
        //CIFilter *monoFilter = [CIFilter filterWithName:@"CIPhotoEffectMono"];
        //[monoFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        
        CIFilter *lineScreenFilter = [CIFilter filterWithName:@"CILineScreen"];
        //[lineScreenFilter setValue:[monoFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
        [lineScreenFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        [lineScreenFilter setValue:[CIVector vectorWithX:150.0 Y:150.0] forKey:@"inputCenter"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:0.0] forKey:@"inputAngle"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:6.0] forKey:@"inputWidth"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:0.5] forKey:@"inputSharpness"];
        
        //CIFilter *invertFilter = [CIFilter filterWithName:@"CIColorInvert"];
        //[invertFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        //self.displayResolutionImageInverted = [invertFilter valueForKey:kCIOutputImageKey];
        self.displayResolutionImageInverted = [lineScreenFilter valueForKey:kCIOutputImageKey];
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Max Difference: " << t << " milliseconds." << '\n';
    
    self.validOutputResolutionImage = YES;
    self.validDisplayResolutionImage = YES;
    [self.progressUser displayResolutionImageComplete];
    [self.progressUser outputResolutionImageComplete];
}


- (void)computeMaxDifferenceForOutputResolutionExpirementalSRGB
{
    
    //TODO: DELETE FOR TESTING ONLY:
    //self.threshold = [NSNumber numberWithFloat:0.001];
    
    float t;
    t = (double)cv::getTickCount();
    
    //TODO: See if this helps memory
    @autoreleasepool {
        self.outputResolutionImage = nil;
        // TODO:invalidate images?
    }
    
    @autoreleasepool {
        
        //TODO: Adjust progressIncrement according to timing studies
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        //TODO: Implement bounding extent behavior
        
        // Set up opacity parameters (consider moving to static)
        float startingOpacity = [self.startOpacity floatValue];
        float endingOpacity = [self.endOpacity floatValue];
        float incrementForOpacity = (endingOpacity - startingOpacity)/((float)self.selectedImageIndexes.count - 1.0);
        float opacity = startingOpacity;
        
        // Set up Filters
        
        // The warp filter will be used to warp each image to register with the key image
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // The blur filter will be used to blur input and average images ahead of applying the diff mask filter
        
        // The diff mask filter will be used to produce an image mask based on diff of image vs average image
        CIFilter *diffMaskFilter = [CIFilter filterWithName:@"TSDiffMaskFilter"];
        
        // The diff color filter is used for troubleshooting
        CIFilter *diffColorFilter = [CIFilter filterWithName:@"TSDiffColorFilter"];
        
        // The compositeBackground filter will be used to produce a composite background image iteratively
        CIFilter *compositeBackgroundFilter = [CIFilter filterWithName:@"TSCompositeBackgroundFilter"];
        
        // The compositeForeground filter will be used to produce a composite foreground image iteratively
        CIFilter *compositeForegroundFilter = [CIFilter filterWithName:@"TSCompositeForegroundFilter"];
        
        // The compositeImage filter will be used to composite the background and foreground images into the final output image
        CIFilter *compositeImageFilter = [CIFilter filterWithName:@"TSCompositeImageFilter"];
        
        // The linear and sRGB conversion filters
        CIFilter *sRGBToLinearFilter = [CIFilter filterWithName:@"TSSRGBToLinearFilter"];
        CIFilter *linearToSRGBFilter = [CIFilter filterWithName:@"TSLinearToSRGBFilter"];
        
        // Create an image extent of the proper scale
        CGRect keyImageExtent = [TSImageCorners boundingRect:[TSImageCorners scaleCorners:self.warpedCorners[self.keyImageIndex] scaleFactor:self.outputScaleFactor]];
        
        
        // Create two image accumulators with the key image extent
        CIImageAccumulator *backgroundImageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                                 format:kCIFormatRGBAh
                                                                                             colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        CIImageAccumulator *foregroundImageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                                 format:kCIFormatRGBAh
                                                                                             colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the min diff image to the background accumulator to start with (process back to sRGB)
        [linearToSRGBFilter setValue:self.outputResolutionMinDiffImageSRGBProcessed forKey:@"inputImage"];
        CIImage *minDiffImageLinear = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
        
        [backgroundImageAccumulator setImage:minDiffImageLinear dirtyRect:keyImageExtent];
        
        // Create a black core image for the foreground accumulator to start with
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        [foregroundImageAccumulator setImage:blackImage dirtyRect:keyImageExtent];
        
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
            @autoreleasepool {
                
                float t0;
                t0 = (double)cv::getTickCount();
                
                float t1;
                t1 = (double)cv::getTickCount();
                
                // Warp the images to start with
                [warpFilter setValue:[[TFSPhotoStore photoStore] scaledImageAtIndex:i scaleFactor:self.outputScaleFactor] forKey:kCIInputImageKey];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to retrieve image from photoStore: " << t1 << " milliseconds." << '\n';
                
                //TSImageCorners *corners = self.warpedCorners[i];
                TSImageCorners *corners = [TSImageCorners scaleCorners:self.warpedCorners[i] scaleFactor:self.outputScaleFactor];
                
                t1 = (double)cv::getTickCount();
                
                [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
                [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
                [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
                [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
                
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to load corner into warpFilter: " << t1 << " milliseconds." << '\n';
                
                
                // Store the output of the warp filter
                //CIImage *inputImage = [warpFilter valueForKey:kCIOutputImageKey];
                
                
                // Feed the warp filter into the Linear to sRGB filter
                t1 = (double)cv::getTickCount();
                [linearToSRGBFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
                CIImage *inputImage = [linearToSRGBFilter valueForKey:kCIOutputImageKey];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time to convert sRGB to Linear: " << t1 << " milliseconds." << '\n';
                
                // TODO:Consider bluring inputImage and averageImage here
                
                // Feed the diffMask filter
                
                // feed inputImage to diffMaskFilter
                t1 = (double)cv::getTickCount();
                [diffMaskFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // feed min diff image in diff filter
                [diffMaskFilter setValue:minDiffImageLinear forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set threshold in diff filter
                [diffMaskFilter setValue:self.threshold forKey:@"inputThreshold"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set threshold into diffMaskFilter: " << t1 << " milliseconds." << '\n';
                
                // Store the output of the diffMask filter
                CIImage *inputMask = [diffMaskFilter valueForKey:kCIOutputImageKey];
                
                // Feed the diffColor filter
                
                // feed inputImage to diffColorFilter
                t1 = (double)cv::getTickCount();
                [diffColorFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into diffColorFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // feed average image in diffColor filter
                [diffColorFilter setValue:minDiffImageLinear forKey:@"inputAverageImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed load averageImage into diffColorFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set threshold in diffColor filter
                [diffColorFilter setValue:self.threshold forKey:@"inputThreshold"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set threshold into diffColorFilter: " << t1 << " milliseconds." << '\n';
                
                // Store the output of the diffColor filter
                [sRGBToLinearFilter setValue:[diffColorFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                CIImage *inputMaskColor = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
                
                // TODO:Consider noise reduction on mask via contraction/expansion
                
                // Feed the compositeForegroundFilter
                
                // Feed inputImage to compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputmask into compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:inputMask forKey:@"inputImageMask"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputMask into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputCompositeForeground into compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:[foregroundImageAccumulator image] forKey:@"inputCompositeForeground"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputCompositeForeground into compositeForegroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Set opacity in compositeForegroundFilter
                t1 = (double)cv::getTickCount();
                [compositeForegroundFilter setValue:[NSNumber numberWithFloat:opacity] forKey:@"inputOpacity"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time set opacity into maxDiffFilter: " << t1 << " milliseconds." << '\n';
                
                // Update opacity
                NSLog(@"Opacity for this iteration is %f", opacity);
                opacity += incrementForOpacity;
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the compositeForegroundfilter back into the image accumulator
                [foregroundImageAccumulator setImage:[compositeForegroundFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed compositeForegound into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                
                // Feed the compositeBackgroundFilter
                
                // Feed inputImage to compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:inputImage forKey:@"inputImage"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputImage into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputmask into compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:inputMask forKey:@"inputImageMask"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputMask into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                // Feed inputCompositeBackground into compositeBackgroundFilter
                t1 = (double)cv::getTickCount();
                [compositeBackgroundFilter setValue:[backgroundImageAccumulator image] forKey:@"inputCompositeBackground"];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed inputCompositeBackground into compositeBackgroundFilter: " << t1 << " milliseconds." << '\n';
                
                
                t1 = (double)cv::getTickCount();
                // Feed the output of the compositeBackgroundFilter back into the image accumulator
                [backgroundImageAccumulator setImage:[compositeBackgroundFilter valueForKey:kCIOutputImageKey]];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed compositeForegound into imageAccumulator: " << t1 << " milliseconds." << '\n';
                
                ////////HERE HERE is where to pick up with TSCompositeImageFilter
                
                
                // Repeat
                t0 = 1000*((double)cv::getTickCount() - t0)/cv::getTickFrequency();
                std::cout << "Time to complete max diff iteration: " << t0 << " milliseconds." << '\n';
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        
        //TODO: Verify timing
        [compositeImageFilter setValue:[foregroundImageAccumulator image] forKey:@"inputCompositeForeground"];
        
        [compositeImageFilter setValue:[backgroundImageAccumulator image] forKey:@"inputCompositeBackground"];
        
        //Feed composite image into SRGBtoLinear Filter
        [sRGBToLinearFilter setValue:[compositeImageFilter valueForKey:kCIOutputImageKey] forKey:@"inputImage"];
        
        self.outputResolutionImage = [sRGBToLinearFilter valueForKey:kCIOutputImageKey];
        
        // Create scaled display image
        CIFilter *scaleFilter = [CIFilter filterWithName:@"CILanczosScaleTransform"];
        [scaleFilter setValue:self.outputResolutionImage forKey:kCIInputImageKey];
        NSNumber *outputToDisplayScaleFactor = [NSNumber numberWithFloat:[self.displayScaleFactor floatValue]/[self.outputScaleFactor floatValue]];
        
        [scaleFilter setValue:outputToDisplayScaleFactor forKey:kCIInputScaleKey];
        self.displayResolutionImage = [scaleFilter valueForKey:kCIOutputImageKey];
        
        // TODO: use ci to invert displayResolutionImage
        //CIFilter *monoFilter = [CIFilter filterWithName:@"CIPhotoEffectMono"];
        //[monoFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        
        CIFilter *lineScreenFilter = [CIFilter filterWithName:@"CILineScreen"];
        //[lineScreenFilter setValue:[monoFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
        [lineScreenFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        [lineScreenFilter setValue:[CIVector vectorWithX:150.0 Y:150.0] forKey:@"inputCenter"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:0.0] forKey:@"inputAngle"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:6.0] forKey:@"inputWidth"];
        [lineScreenFilter setValue:[NSNumber numberWithFloat:0.5] forKey:@"inputSharpness"];
        
        //CIFilter *invertFilter = [CIFilter filterWithName:@"CIColorInvert"];
        //[invertFilter setValue:self.displayResolutionImage forKey:kCIInputImageKey];
        //self.displayResolutionImageInverted = [invertFilter valueForKey:kCIOutputImageKey];
        self.displayResolutionImageInverted = [lineScreenFilter valueForKey:kCIOutputImageKey];
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Max Difference: " << t << " milliseconds." << '\n';
    
    self.validOutputResolutionImage = YES;
    self.validDisplayResolutionImage = YES;
    [self.progressUser displayResolutionImageComplete];
    [self.progressUser outputResolutionImageComplete];
}



#pragma mark - Unused Functions

- (void)createDisplayResolutionImage
{
    float t;
    t = (double)cv::getTickCount();
    
    self.progress = 0.0;
    
    if (!self.validWarpedCorners)
    {
        self.warpedCornerProgressWeight = 0.66;
        self.averageImageProgressWeight = 0.33 * 0.66;
        self.maxDiffImageProgressWeight = 0.33 * 0.33;
        [self computeWarpedCorners];
        [self averageAllImagesForDisplayResolution];
        [self computeMaxDifferenceForDisplayResolution];
    }
    
    if (!self.validDisplayResolutionAverageImage)
    {
        self.averageImageProgressWeight = 0.66;
        self.maxDiffImageProgressWeight = 0.33;
        [self averageAllImagesForDisplayResolution];
        [self computeMaxDifferenceForDisplayResolution];
    }
    
    if (!self.validDisplayResolutionImage)
    {
        self.maxDiffImageProgressWeight = 1.0;
        [self computeMaxDifferenceForDisplayResolution];
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete display resolution image: " << t << " milliseconds." << '\n';
}

- (void)createFullResolutionImage
{
    float t;
    t = (double)cv::getTickCount();
    
    self.progress = 0.0;
    
    if (!self.validWarpedCorners)
    {
        self.warpedCornerProgressWeight = 0.66;
        self.averageImageProgressWeight = 0.33 * 0.66;
        self.maxDiffImageProgressWeight = 0.33 * 0.33;
        [self computeWarpedCorners];
        if (!self.validWarpedCorners)
        {
            return;
        }
        [self averageAllImagesForFullResolution];
        [self computeMaxDifferenceForFullResolution];
    }
    
    if (!self.validFullResolutionAverageImage)
    {
        self.averageImageProgressWeight = 0.66;
        self.maxDiffImageProgressWeight = 0.33;
        [self averageAllImagesForFullResolution];
        [self computeMaxDifferenceForFullResolution];
    }
    
    if (!self.validFullResolutionImage)
    {
        self.maxDiffImageProgressWeight = 1.0;
        [self computeMaxDifferenceForFullResolution];
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete full resolution image: " << t << " milliseconds." << '\n';
}

- (void)averageAllImagesForDisplayResolution
{
    @autoreleasepool {
        
        
        //TODO: Implement bounding extent behavior
        
        // Set up progress
        float progressIncrement = self.averageImageProgressWeight/((float)[TFSPhotoStore photoStore].count * 2.0);
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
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
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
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
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        // save a pointer to the average image
        self.displayResolutionAverageImage = [imageAccumulatorDos image];
        imageAccumulatorDos = nil;
        
    }
    
    self.validDisplayResolutionAverageImage = YES;
}

- (void)averageAllImagesForFullResolution
{
    @autoreleasepool {
        
        // Set up progress
        float progressIncrement = self.averageImageProgressWeight/((float)[TFSPhotoStore photoStore].count * 2.0);
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
        //TODO: Implement bounding extent behavior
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
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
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
            
            self.progress += progressIncrement;
            if (self.progressUser)
            {
                [self.progressUser progressAt:self.progress];
            }
        }
        
        // save a pointer to the average image
        self.fullResolutionAverageImage = [imageAccumulatorDos image];
        imageAccumulatorDos = nil;
        
    }
    
    self.validFullResolutionAverageImage = YES;
}


- (void)computeMaxDifferenceForDisplayResolution
{
    float t;
    t = (double)cv::getTickCount();
    
    @autoreleasepool {
        
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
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
        [imageAccumulator setImage:self.displayResolutionAverageImage dirtyRect:keyImageExtent];
        
        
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
                
                // Feed warp filter into the diff filter
                [maxDiffFilter setValue:[warpFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
                t1 = 1000*((double)cv::getTickCount() - t1)/cv::getTickFrequency();
                std::cout << "Time feed warpFilter-cropFilter into maxDiffFilter: " << t1 << " milliseconds." << '\n';
                
                t1 = (double)cv::getTickCount();
                // Set average image in diff filter
                [maxDiffFilter setValue:self.displayResolutionAverageImage forKey:@"inputAverageImage"];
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
                
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        //self.displayResolutionImage = [imageAccumulator image];
        //CIImage *ciImage = [imageAccumulator image];
        //CGRect extent = ciImage.extent;
        //CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
        //self.displayResolutionImage = [[UIImage alloc] initWithCGImage:cgImage];
        //CGImageRelease(cgImage); //TODO: See if this works
        
        self.displayResolutionImage = [maxDiffFilter valueForKey:kCIOutputImageKey];
        
        
        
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
    
    self.validDisplayResolutionImage = YES;
    [self.progressUser displayResolutionImageComplete];
    
}


- (void)computeMaxDifferenceForFullResolution
{
    
    //TODO: See if this helps memory
    @autoreleasepool {
        self.fullResolutionImage = nil;
        self.displayResolutionImage = nil;
        // TODO:invalidate images?
    }
    
    @autoreleasepool {
        
        float progressIncrement = self.maxDiffImageProgressWeight/(float)[TFSPhotoStore photoStore].count;
        
        if (self.progressUser)
        {
            [self.progressUser progressAt:self.progress];
        }
        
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
        
        // Create an image extent of the proper scale
        CGRect keyImageExtent = [TSImageCorners boundingRect:self.warpedCorners[self.keyImageIndex]];
        
        // Create an image accumulator with that extent
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:keyImageExtent
                                                                                       format:kCIFormatRGBAh
                                                                                   colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        // Give the average image to the accumulator to start with (the diff filter depends on this in the iteration loop)
        [imageAccumulator setImage:self.fullResolutionAverageImage dirtyRect:keyImageExtent];
        
        for (NSNumber *index in self.selectedImageIndexes){
            int i = (int)[index integerValue];
            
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
                [maxDiffFilter setValue:self.fullResolutionAverageImage forKey:@"inputAverageImage"];
                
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
                self.progress += progressIncrement;
                if (self.progressUser)
                {
                    [self.progressUser progressAt:self.progress];
                }
            }
        }
        
        float t;
        t = (double)cv::getTickCount();
        
        self.fullResolutionImage = [imageAccumulator image];
        //CIImage *ciImage = [imageAccumulator image];
        
        // Create scaled display image
        CIFilter *scaleFilter = [CIFilter filterWithName:@"CILanczosScaleTransform"];
        [scaleFilter setValue:self.fullResolutionImage forKey:kCIInputImageKey];
        [scaleFilter setValue:self.displayScaleFactor forKey:kCIInputScaleKey];
        //CIImage *ciImageScaled = [scaleFilter valueForKey:kCIOutputImageKey];
        self.displayResolutionImage = [scaleFilter valueForKey:kCIOutputImageKey];
        
        // TODO: create inverted displayResolutionImage
        
        NSLog(@"DisplayScaleFactor = %@", self.displayScaleFactor);
        // TODO: See if this improves VM Memory Usage: (did not)
        //CIContext *altCIContext = [CIContext contextWithOptions:@{}];
        
        // Create display UIImage
        //CGRect extent = ciImageScaled.extent;
        //        CGImageRef cgImage = [self.ciContext createCGImage:ciImageScaled fromRect:extent];
        //CGImageRef cgImage = [altCIContext createCGImage:ciImageScaled fromRect:extent];
        //self.displayResolutionImage = [[UIImage alloc] initWithCGImage:cgImage]; //Did not seem to help
        //self.displayResolutionImage = [UIImage imageWithCGImage:cgImage];
        
        // Create FullSize UIImage
        //extent = ciImage.extent;
        //        cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
        //cgImage = [altCIContext createCGImage:ciImage fromRect:extent];
        //self.fullResolutionImage = [[UIImage alloc] initWithCGImage:cgImage]; // Did not seem to help
        //self.fullResolutionImage = [UIImage imageWithCGImage:cgImage];
        
        // Check the retain count of cgImage (show 2)
        //CFIndex count = CFGetRetainCount(cgImage);
        //NSLog(@"retain count on cgImage= %ld", count);
        
        //cgImage = nil; //TODO: See if this works
        //CGImageRelease(cgImage);
        
        
        
        
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to extract from accumulator and convert to UIImage: " << t << " milliseconds." << '\n';
        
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
    
    self.validFullResolutionImage = YES;
    self.validDisplayResolutionImage = YES;
    [self.progressUser displayResolutionImageComplete];
    [self.progressUser fullResolutionImageComplete];
}


@end

#pragma mark - Archiving Helper Class

@implementation __TFSUtilityArchive

- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeBool:self.warpedCornersComplete forKey:@"warpedCornersComplete"];
    [aCoder encodeObject:self.startOpacity forKey:@"startOpacity"];
    [aCoder encodeObject:self.endOpacity forKey:@"endOpacity"];
    [aCoder encodeObject:self.threshold forKey:@"threshold"];
    [aCoder encodeObject:self.displayResolution forKey:@"displayResolution"];
    [aCoder encodeObject:self.outputResolution forKey:@"outputResolution"];
    
    [aCoder encodeObject:self.selectedImageIndexes forKey:@"selectedImageIndexes"];
    [aCoder encodeBool:self.highContrastRegistration forKey:@"highContrastRegistration"];
    
    [aCoder encodeObject:self.displayResolutionImage forKey:@"displayResolutionImage"];
    [aCoder encodeObject:self.displayResolutionImageInverted forKey:@"displayResolutionImageInverted"];
    [aCoder encodeObject:self.fullResolutionImage forKey:@"fullResolutionImage"];
    [aCoder encodeObject:self.outputResolutionImage forKey:@"outputResolutionImage"];
    
    [aCoder encodeBool:self.validDisplayResolutionImage forKey:@"validDisplayResolutionImage"];
    [aCoder encodeBool:self.validFullResolutionImage forKey:@"validFullResolutionImage"];
    [aCoder encodeBool:self.validOutputResolutionImage forKey:@"validOutputResolutionImage"];
    
    [aCoder encodeObject:self.minimumPhotoNumber forKey:@"minimumPhotoNumber"];
    
    [aCoder encodeObject:self.imageIndexes forKey:@"imageIndexes"];
    [aCoder encodeInteger:self.keyImageIndex forKey:@"keyImageIndex"];
    [aCoder encodeObject:self.fullResolutionAverageImage forKey:@"fullResolutionAverageImage"];
    [aCoder encodeObject:self.displayResolutionAverageImage forKey:@"displayResolutionAverageImage"];
    [aCoder encodeObject:self.outputResolutionAverageImage forKey:@"outputResolutionAverageImage"];
    
    [aCoder encodeObject:self.warpedCorners forKey:@"warpedCorners"];
    
    [aCoder encodeObject:self.alignmentScaleFactor forKey:@"alignmentScaleFactor"];
    [aCoder encodeObject:self.displayScaleFactor forKey:@"displayScaleFactor"];
    [aCoder encodeObject:self.outputScaleFactor forKey:@"outputScaleFactor"];
    
    [aCoder encodeBool:self.validWarpedCorners forKey:@"validWarpedCorners"];
    [aCoder encodeBool:self.validDisplayResolutionAverageImage forKey:@"validDisplayResolutionAverageImage"];
    [aCoder encodeBool:self.validFullResolutionAverageImage forKey:@"validFullResolutionAverageImage"];
    [aCoder encodeBool:self.validOutputResolutionAverageImage forKey:@"validOutputResolutionAverageImage"];
    
    // Progress related properties (will be set by defaults)
    [aCoder encodeFloat:self.warpedCornerProgressWeight forKey:@"warpedCornerProgressWeight"];
    [aCoder encodeFloat:self.averageImageProgressWeight forKey:@"averageImageProgressWeight"];
    [aCoder encodeFloat:self.maxDiffImageProgressWeight forKey:@"maxDiffImageProgressWeight"];
    [aCoder encodeFloat:self.progress forKey:@"progress"];
}

- (instancetype)initWithCoder:(NSCoder *)aDecoder
{
    self = [super init];
    if (self)
    {
        _warpedCornersComplete = [aDecoder decodeBoolForKey:@"warpedCornersComplete"];
        _startOpacity = [aDecoder decodeObjectForKey:@"startOpacity"];
        _endOpacity = [aDecoder decodeObjectForKey:@"endOpacity"];
        _threshold = [aDecoder decodeObjectForKey:@"threshold"];
        _displayResolution = [aDecoder decodeObjectForKey:@"displayResolution"];
        _outputResolution = [aDecoder decodeObjectForKey:@"outputResolution"];
        
        _selectedImageIndexes = [aDecoder decodeObjectForKey:@"selectedImageIndexes"];
        _highContrastRegistration = [aDecoder decodeBoolForKey:@"highContrastRegistration"];
        
        _displayResolutionImage = [aDecoder decodeObjectForKey:@"displayResolutionImage"];
        _displayResolutionImageInverted = [aDecoder decodeObjectForKey:@"displayResolutionImageInverted"];
        _fullResolutionImage = [aDecoder decodeObjectForKey:@"fullResolutionImage"];
        _outputResolutionImage = [aDecoder decodeObjectForKey:@"outputResolutionImage"];
        
        _validDisplayResolutionImage = [aDecoder decodeBoolForKey:@"validDisplayResolutionImage"];
        _validFullResolutionImage = [aDecoder decodeBoolForKey:@"validFullResolutionImage"];
        _validOutputResolutionImage = [aDecoder decodeBoolForKey:@"validOutputResolutionImage"];
        
        _minimumPhotoNumber = [aDecoder decodeObjectForKey:@"minimumPhotoNumber"];
        
        
        _imageIndexes = [aDecoder decodeObjectForKey:@"imageIndexes"];
        _keyImageIndex = [aDecoder decodeIntegerForKey:@"keyImageIndex"];
        _fullResolutionAverageImage = [aDecoder decodeObjectForKey:@"fullResolutionAverageImage"];
        _displayResolutionAverageImage = [aDecoder decodeObjectForKey:@"displayResolutionAverageImage"];
        _outputResolutionAverageImage = [aDecoder decodeObjectForKey:@"outputResolutionAverageImage"];
        
        _warpedCorners = [aDecoder decodeObjectForKey:@"warpedCorners"];
        
        _alignmentScaleFactor = [aDecoder decodeObjectForKey:@"alignmentScaleFactor"];
        _displayScaleFactor = [aDecoder decodeObjectForKey:@"displayScaleFactor"];
        _outputScaleFactor = [aDecoder decodeObjectForKey:@"outputScaleFactor"];
        
        _validWarpedCorners = [aDecoder decodeBoolForKey:@"validWarpedCorners"];
        _validDisplayResolutionAverageImage = [aDecoder decodeBoolForKey:@"validDisplayResolutionAverageImage"];
        _validFullResolutionAverageImage = [aDecoder decodeBoolForKey:@"validFullResolutionAverageImage"];
        _validOutputResolutionAverageImage = [aDecoder decodeBoolForKey:@"validOutputResolutionAverageImage"];
        
        _warpedCornerProgressWeight = [aDecoder decodeFloatForKey:@"warpedCornerProgressWeight"];
        _averageImageProgressWeight = [aDecoder decodeFloatForKey:@"averageImageProgressWeight"];
        _maxDiffImageProgressWeight = [aDecoder decodeFloatForKey:@"maxDiffImageProgressWeight"];
        _progress = [aDecoder decodeFloatForKey:@"progress"];
    }
    return self;
}

@end
