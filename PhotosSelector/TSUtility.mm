//
//  TSUtility.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 4/23/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSUtility.h"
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

// A class extension for some cpp/opencv utilities
@interface TSUtility ()

@property (nonatomic, strong) TFSPhotoStore *photoStore;
@property (nonatomic) int keyImageIndex;
@property (nonatomic) int numImages;

+ (TSHomography *)homographyMat2Obj:(cv::Mat)homo;
+ (cv::Mat)homographyObj2Mat:(TSHomography *)homo;
+ (TSSize *)sizeSize2Obj:(cv::Size)size;
+ (cv::Size)sizeObj2Size:(TSSize *)size;
+ (TSTranslationMatrix *)translationMat2Obj:(cv::Mat)trans;
+ (cv::Mat)translationObj2Mat:(TSTranslationMatrix *)trans;

// Core Image Experiment
+ (TSImageCorners *)rect2Corners:(CGRect)rect;
+ (TSImageCorners *)vect2Corners:(CVQuad)corners;
+ (TSImageCorners *)struct2Corners:(CVQuad)corners;
+ (CVQuad)corners2Struct:(TSImageCorners *)corners;

@end


@implementation TSUtility

- (instancetype)init
{
    self = [super init];
    if (self)
    {
        _photoStore = [TFSPhotoStore photoStore];
        _numImages = (int)_photoStore.count;
        _keyImageIndex = _numImages/2;
    }
    
    return self;
}

+ (TSHomography *)homographyMat2Obj:(cv::Mat)homo
{
    
    TSHomography *h = [[TSHomography alloc] init];
    
    h.m00 = [NSNumber numberWithDouble:(double)homo.at<double>(0,0)];
    h.m01 = [NSNumber numberWithDouble:(double)homo.at<double>(0,1)];
    h.m02 = [NSNumber numberWithDouble:(double)homo.at<double>(0,2)];
    h.m10 = [NSNumber numberWithDouble:(double)homo.at<double>(1,0)];
    h.m11 = [NSNumber numberWithDouble:(double)homo.at<double>(1,1)];
    h.m12 = [NSNumber numberWithDouble:(double)homo.at<double>(1,2)];
    h.m20 = [NSNumber numberWithDouble:(double)homo.at<double>(2,0)];
    h.m21 = [NSNumber numberWithDouble:(double)homo.at<double>(2,1)];
    h.m22 = [NSNumber numberWithDouble:(double)homo.at<double>(2,2)];
    
    return h;
}

+ (cv::Mat)homographyObj2Mat:(TSHomography *)homo
{
    cv::Mat h;
    h = (cv::Mat_<double>(3,3) <<
         [homo.m00 doubleValue],
         [homo.m01 doubleValue],
         [homo.m02 doubleValue],
         [homo.m10 doubleValue],
         [homo.m11 doubleValue],
         [homo.m12 doubleValue],
         [homo.m20 doubleValue],
         [homo.m21 doubleValue],
         [homo.m22 doubleValue]);
    
    return h;
}

+ (TSSize *)sizeSize2Obj:(cv::Size)size
{
    TSSize *s = [[TSSize alloc] init];
    s.width = [NSNumber numberWithInt:size.width];
    s.height = [NSNumber numberWithInt:size.height];
    return s;
}

+ (cv::Size)sizeObj2Size:(TSSize *)size
{
    int width = (int)[size.width integerValue];
    int height = (int)[size.height integerValue];
    return cv::Size(width, height);
}

+ (TSTranslationMatrix *)translationMat2Obj:(cv::Mat)trans
{
    TSTranslationMatrix *t = [[TSTranslationMatrix alloc] init];
    
    t.m00 = [NSNumber numberWithDouble:(double)trans.at<double>(0,0)];
    t.m01 = [NSNumber numberWithDouble:(double)trans.at<double>(0,1)];
    t.m02 = [NSNumber numberWithDouble:(double)trans.at<double>(0,2)];
    t.m10 = [NSNumber numberWithDouble:(double)trans.at<double>(1,0)];
    t.m11 = [NSNumber numberWithDouble:(double)trans.at<double>(1,1)];
    t.m12 = [NSNumber numberWithDouble:(double)trans.at<double>(1,2)];
    t.m20 = [NSNumber numberWithDouble:(double)trans.at<double>(2,0)];
    t.m21 = [NSNumber numberWithDouble:(double)trans.at<double>(2,1)];
    t.m22 = [NSNumber numberWithDouble:(double)trans.at<double>(2,2)];
    
    return t;
}

+ (cv::Mat)translationObj2Mat:(TSTranslationMatrix *)trans
{
    cv::Mat t;
    t = (cv::Mat_<double>(3,3) <<
         [trans.m00 doubleValue],
         [trans.m01 doubleValue],
         [trans.m02 doubleValue],
         [trans.m10 doubleValue],
         [trans.m11 doubleValue],
         [trans.m12 doubleValue],
         [trans.m20 doubleValue],
         [trans.m21 doubleValue],
         [trans.m22 doubleValue]);
    
    return t;
}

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


// This function resizes and preprocesses the key image and all other images.
// This function populates the scaleFactor property used for resizing.
// This function populates the size properties for the key image and all other images.
// This function populates the properties for the preprossed key image and all other images.
- (void)preprocessImages
{
    float t;
    t = (double)cv::getTickCount();
    
    // Preprocess key image
    
    UIImage *rotatedImage = [self.keyImage rotateToImageOrientation];
    
    int workingResolution = 600000;
    int fullResolution = (int)(rotatedImage.size.width * rotatedImage.size.height);
    
    // TODO: consider making this a double
    double factor = calcResizeFactor(fullResolution, workingResolution);
    
    self.scaleFactor = [NSNumber numberWithDouble:factor];
    NSLog(@"The resize factor is %.20f", factor);
    cv::Mat keyImageMat;
    keyImageMat = [rotatedImage CVMat3];
    
    // Testing
//    CIImage *keyImageCI = [CIImage imageWithCVMat:keyImageMat];
//    cv::Mat keyImageCIMat = [keyImageCI CVMat3];
//    CIImage *keyImageCIMatCI = [CIImage imageWithCVMat:keyImageCIMat];
//    NSLog(@"Hold Please");
    // End Testing
    
    self.keyImageSize = [TSUtility sizeSize2Obj:keyImageMat.size()];
    keyImageMat = resizeImage(keyImageMat, factor);
    keyImageMat = preprocessImage(keyImageMat);
    self.ppKeyImage = [UIImage imageWithCVMat:keyImageMat];
    keyImageMat.release();

    self.imagesSize = [[NSMutableArray alloc] init];
    self.ppImages = [[NSMutableArray alloc] init];
    
    for (UIImage *image in self.images)
    {
        rotatedImage = [image rotateToImageOrientation];
        cv::Mat imageMat = [rotatedImage CVMat3];
        [self.imagesSize addObject:[TSUtility sizeSize2Obj:imageMat.size()]];
        imageMat = resizeImage(imageMat, factor);
        imageMat = preprocessImage(imageMat);
        [self.ppImages addObject:[UIImage imageWithCVMat:imageMat]];
        imageMat.release();
    }
    
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Total Time to preprocess: " << t << " milliseconds." << '\n';
    
}



// This function computes homographies for all images relative to the key image.
// This function populates the homographies property with these homographies.
- (void)computeHomographies
{
    cv::Mat ppKeyImageMat = [self.ppKeyImage CVGrayscaleMat];
    
    NSMutableArray *ppImages = [self ppImages];
    std::vector<cv::Mat> ppImagesScaledMat;
    
    for (int i = 0; i < [ppImages count]; i++){
        UIImage *pp_Image = [ppImages objectAtIndex:i];
        cv::Mat ppImageMat = [pp_Image CVGrayscaleMat];
        ppImagesScaledMat.push_back(ppImageMat);
    }
    
    float factor = [self.scaleFactor floatValue];
    
    std::vector<cv::Mat> homographiesMat;
    
    homographiesMat = getHomographies(ppKeyImageMat, ppImagesScaledMat, factor);
    
    NSMutableArray *homographiesObj = [[NSMutableArray alloc] init];
    
    for (cv::Mat homoMat : homographiesMat){
        TSHomography *homoTS;
        homoTS = [TSUtility homographyMat2Obj:homoMat];
        NSLog(@"%@", homoTS);
        [homographiesObj addObject:homoTS];
    }
    
    self.homographies = homographiesObj;
}


// This function computes the canvas size of the final image.
// This function computes the x and y offsets to position images on the canvas.
// This function poulates the canvasSize property and offset properties accordingly.

- (void)computeCanvasSizeAndOffset
{
    cv::Size cvKeyImageSize = [TSUtility sizeObj2Size:self.keyImageSize];
    
    std::vector<cv::Size> cvImagesSize;
    
    for (TSSize *imgSize in self.imagesSize){
        cv::Size cvImgSize = [TSUtility sizeObj2Size:imgSize];
        cvImagesSize.push_back(cvImgSize);
    }
    
    std::vector<cv::Mat> cvHomographies;
    
    for (TSHomography *homo in self.homographies){
        cv::Mat cvHomo = [TSUtility homographyObj2Mat:homo];
        cvHomographies.push_back(cvHomo);
    }
    
    std::vector<int> sizeAndOffset;
    sizeAndOffset = calcCanvasSizeAndOffset(cvKeyImageSize, cvImagesSize, cvHomographies);
    
    int xSizeIndex   = 0;
    int ySizeIndex   = 1;
    int xOffsetIndex = 2;
    int yOffsetIndex = 3;
    
    cv::Size cvCanvasSize = cv::Size(sizeAndOffset[xSizeIndex], sizeAndOffset[ySizeIndex]);
    self.canvasSize = [TSUtility sizeSize2Obj:cvCanvasSize];
    self.xOffset = [NSNumber numberWithInt:sizeAndOffset[xOffsetIndex]];
    self.yOffset = [NSNumber numberWithInt:sizeAndOffset[yOffsetIndex]];
    
    NSLog(@"canvas size is %ld x %ld", [self.canvasSize.width integerValue], [self.canvasSize.height integerValue]);
    NSLog(@"x offset is %ld", (long)[self.xOffset integerValue]);
    NSLog(@"y offset is %ld", (long)[self.yOffset integerValue]);
    
}

// This function computes the translation matrix to place images on the canvas.
// This function populates the transMatrix property accordingly
- (void)computeTranslationMatrix
{
    int cvXOffset = (int)[self.xOffset integerValue];
    int cvYOffset = (int)[self.yOffset integerValue];
    
    cv::Mat cvTransMatrix = calcTranslationMatrix(cvXOffset, cvYOffset);
    
    self.transMatrix = [TSUtility translationMat2Obj:cvTransMatrix];
    
    NSLog(@"computeTranslationMatrix complete");
    NSLog(@"%@ ", self.transMatrix);
}

// This function translates the key image onto a canvas.
// This function populates the keyImageCanvasCI property.
- (void)canvasKeyImage
{
    // TODO: Verify whether we need to rotate image
    UIImage *rotatedImage = [self.keyImage rotateToImageOrientation];
    cv::Mat cvKeyImage = [rotatedImage CVMat3];
    
    cv::Size cvCanvasSize = [TSUtility sizeObj2Size:self.canvasSize];
    
    cv::Mat cvTranslationMatrix = [TSUtility translationObj2Mat:self.transMatrix];
    
    cv::Mat keyImageCanvasMat = translateKeyImage(cvKeyImage, cvCanvasSize, cvTranslationMatrix);
    
    //self.keyImageCanvas = [UIImage imageWithCVMat:keyImageCanvasMat];
    self.keyImageCanvasCI = [CIImage imageWithCVMat:keyImageCanvasMat];
}

// This function warps and translates all non key images on a canvas.
// This function populates the imagesCanvasCI property.
- (void)canvasImages
{
    float t;
    t = (double)cv::getTickCount();
    //self.imagesCanvas = [[NSMutableArray alloc] init];
    self.imagesCanvasCI = [[NSMutableArray alloc] init];
    
    cv::Size cvCanvasSize = [TSUtility sizeObj2Size:self.canvasSize];
    cv::Mat cvTranslationMatrix = [TSUtility translationObj2Mat:self.transMatrix];
    
    int numImages = (int)[self.images count];
    for (int i = 0; i < numImages; i++)
    {
        // TODO: Verify whether we need to rotate image
        t = (double)cv::getTickCount();
        UIImage *rotatedImage = [[self.images objectAtIndex:i] rotateToImageOrientation];
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to rotateToImageOrientation: " << t << " milliseconds." << '\n';
        
        t = (double)cv::getTickCount();
        cv::Mat cvImage = [rotatedImage CVMat3];
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to create cv image: " << t << " milliseconds." << '\n';
        
        t = (double)cv::getTickCount();
        cv::Mat cvHomography = [TSUtility homographyObj2Mat:[self.homographies objectAtIndex:i]];
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();

        std::cout << "Time to create cv homography: " << t << " milliseconds." << '\n';
        
        t = (double)cv::getTickCount();
        cv::Mat imageCanvasMat = warpAndTranslateImage(cvImage, cvCanvasSize, cvHomography, cvTranslationMatrix);
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to warp and translate: " << t << " milliseconds." << '\n';
        
        t = (double)cv::getTickCount();
        //[self.imagesCanvas addObject:[UIImage imageWithCVMat:imageCanvasMat]];
        [self.imagesCanvasCI addObject:[CIImage imageWithCVMat:imageCanvasMat]];
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to create CIImage: " << t << " milliseconds." << '\n';
        
    }
    
}

// This function produces an average image from all images and key image.
// This function populates the averageImageCI property.
- (void)averageAllImages
{
    @autoreleasepool {
        float t;
        t = (double)cv::getTickCount();
        
        
        //Create a black core image
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        //[blackImage setValue:[NSNull null] forKey:kCIImageColorSpace];
        
        // Create an imageAccumulator
        //CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:self.keyImageCanvasCI.extent format:kCIFormatRGBA8];
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:self.keyImageCanvasCI.extent format:kCIFormatRGBAh colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];//Linear)];
        
        [imageAccumulator setImage:blackImage dirtyRect:self.keyImageCanvasCI.extent];
        
        CIFilter *countNonBlackFilter = [CIFilter filterWithName:@"TSCountNonBlackFilter"];
        
        [countNonBlackFilter setValue:self.keyImageCanvasCI
                               forKey:kCIInputImageKey];
        [countNonBlackFilter setValue:[imageAccumulator image]
                               forKey:@"inputAccumulatedMultipliers"];
        
        [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey]];
        
        for (CIImage *img in self.imagesCanvasCI){
            [countNonBlackFilter setValue:img forKey:kCIInputImageKey];
            [countNonBlackFilter setValue:[imageAccumulator image]
                                   forKey:@"inputAccumulatedMultipliers"];
            
            [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey]];
            [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey] dirtyRect:self.keyImageCanvasCI.extent];
        }
        
        self.averageImageMuliplierCI = [imageAccumulator image];
        
        //    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        //    std::cout << "Time to construct Average Multiplier: " << t << " milliseconds." << '\n';
        //
        t = (double)cv::getTickCount();
        
        // create a new image accumulator
        //CIImageAccumulator *imageAccumulatorDos = [CIImageAccumulator imageAccumulatorWithExtent:self.keyImageCanvasCI.extent format:kCIFormatRGBA8];
        CIImageAccumulator *imageAccumulatorDos = [CIImageAccumulator imageAccumulatorWithExtent:self.keyImageCanvasCI.extent format:kCIFormatRGBAh colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];//Linear)];
        
        [imageAccumulatorDos setImage:blackImage dirtyRect:self.keyImageCanvasCI.extent];
        
        CIFilter *multFilter = [CIFilter filterWithName:@"TSMultiplyImagesFilter"];
        //testing
        [multFilter setValue:self.keyImageCanvasCI forKey:kCIInputImageKey];
        //CIColor *some_color = [CIColor colorWithRed:0.5 green:0.75 blue:0.25 alpha:1.0];
        //[multFilter setValue:[CIImage imageWithColor:some_color] forKey:kCIInputImageKey];
        [multFilter setValue:self.averageImageMuliplierCI forKey:@"inputMultiplierImage"];
        
        CIFilter *addFilter = [CIFilter filterWithName:@"TSAddImagesFilter"];
        [addFilter setValue:[multFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
        [addFilter setValue:[imageAccumulatorDos image] forKey:@"inputAdditiveImage"];
        [imageAccumulatorDos setImage:[addFilter valueForKey:kCIOutputImageKey] dirtyRect:self.keyImageCanvasCI.extent];
        
        for (CIImage *img in self.imagesCanvasCI){
            //testing
            [multFilter setValue:img forKey:kCIInputImageKey];
            //[multFilter setValue:[CIImage imageWithColor:some_color] forKey:kCIInputImageKey];
            //[multFilter setValue:self.keyImageCanvasCI forKey:kCIInputImageKey];
            [multFilter setValue:self.averageImageMuliplierCI forKey:@"inputMultiplierImage"];
            [addFilter setValue:[multFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
            [addFilter setValue:[imageAccumulatorDos image] forKey:@"inputAdditiveImage"];
            [imageAccumulatorDos setImage:[addFilter valueForKey:kCIOutputImageKey] dirtyRect:self.keyImageCanvasCI.extent];
        }
        
        self.averageImageCI = [imageAccumulatorDos image];
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to construct finish Averaging: " << t << " milliseconds." << '\n';
        
        //testing
        //    NSDictionary *options = @{ kCIContextWorkingColorSpace : [NSNull null] };
        //    NSDictionary *options = @{ kCIContextWorkingColorSpace : [NSNull null], kCIContextOutputColorSpace : [NSNull null] };
        //    CIContext *myContext = [CIContext contextWithOptions:options];
        //    CGRect extent = self.averageImageCI.extent;
        //    CGImageRef cgImage = [myContext createCGImage:self.averageImageCI fromRect:extent];
        //    UIImage *finalUIImage = [[UIImage alloc] initWithCGImage:cgImage];
        //    self.testImage = finalUIImage;
        //    self.averageImageCI = [CIImage imageWithCGImage:cgImage];
    }
    
//    
}

- (void)computeMaxDifferenceImage
{
    
    float t;
    t = (double)cv::getTickCount();
    
    //TODO: Make this function process Key Image in the proper order
    
    CIFilter *maxDiffFilter = [CIFilter filterWithName:@"TSMaxDifferenceFilter"];
    CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:self.keyImageCanvasCI.extent format:kCIFormatRGBAh colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
    [maxDiffFilter setValue:self.keyImageCanvasCI forKey:kCIInputImageKey];
    [maxDiffFilter setValue:self.averageImageCI forKey:@"inputAverageImage"];
    [maxDiffFilter setValue:self.averageImageCI forKey:@"inputDifferenceImage"];
    //[maxDiffFilter setValue:[NSNumber numberWithFloat:30.0] forKey:@"inputThreshold"];
    [maxDiffFilter setValue:[NSNumber numberWithFloat:50.0] forKey:@"inputThreshold"];
    [imageAccumulator setImage:[maxDiffFilter valueForKey:kCIOutputImageKey]];
    
    for (CIImage *img in self.imagesCanvasCI){
        [maxDiffFilter setValue:img forKey:kCIInputImageKey];
        [maxDiffFilter setValue:self.averageImageCI forKey:@"inputAverageImage"];
        //[maxDiffFilter setValue:[NSNumber numberWithFloat:30.0] forKey:@"inputThreshold"];
        [maxDiffFilter setValue:[NSNumber numberWithFloat:50.0] forKey:@"inputThreshold"];
        [maxDiffFilter setValue:[imageAccumulator image] forKey:@"inputDifferenceImage"];
        [imageAccumulator setImage:[maxDiffFilter valueForKey:kCIOutputImageKey]];
    }
    
    self.maxDifferenceCI = [imageAccumulator image];
    t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
    std::cout << "Time to complete Max Difference: " << t << " milliseconds." << '\n';
    
    //testing
    //NSDictionary *options = @{ kCIContextWorkingColorSpace : [NSNull null], kCIContextOutputColorSpace : [NSNull null] };
//    NSDictionary *options = @{ kCIContextWorkingColorSpace : [NSNull null] };
    NSDictionary *options = @{ };
    CIContext *myContext = [CIContext contextWithOptions:options];
    CGRect extent = self.maxDifferenceCI.extent;
    CGImageRef cgImage = [myContext createCGImage:self.maxDifferenceCI fromRect:extent];
    
    
    //UIImage *finalUIImage = [[UIImage alloc] initWithCIImage:self.maxDifferenceCI];
    UIImage *finalUIImage = [[UIImage alloc] initWithCGImage:cgImage];
    self.testImage = finalUIImage;
}


- (void)addKeyCIImage:(CIImage *)keyImage
{
    self.keyImageCI = keyImage;
    self.keyImageCorners = [TSUtility rect2Corners:keyImage.extent];
}

- (void)addCIImage:(CIImage *)image
{
    if (!self.imagesCI){
        self.imagesCI = [[NSMutableArray alloc] init];
    }
    [self.imagesCI addObject:image];
    
    if (!self.imagesCorners){
        self.imagesCorners = [[NSMutableArray alloc] init];
    }
    [self.imagesCorners addObject:[TSUtility rect2Corners:image.extent]];
}


- (void)computeWarpedCorners
{
    
    float tt;
    tt = (double)cv::getTickCount();
    
    
    // key parameters and settings
    double lowe_ratio = 0.5;
    int norm_type = cv::NORM_HAMMING; //since we are using AKAZE which has binary descriptors
    double repro_threshold = 0.9;
    
    // Preprocess key image
    
    //UIImage *rotatedImage = [self.keyImage rotateToImageOrientation];
    
    int workingResolution = 600000;
//    int workingResolution = 800000;
    
    int fullResolution = self.keyImageCI.extent.size.width * self.keyImageCI.extent.size.height;
    
    self.scaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, workingResolution)];
    
    double factor = [self.scaleFactor doubleValue];
    
    NSLog(@"The resize factor is %@", self.scaleFactor);
    
    CIFilter *scaleFilter = [CIFilter filterWithName:@"CILanczosScaleTransform"];
    [scaleFilter setValue:self.keyImageCI forKey:kCIInputImageKey];
    [scaleFilter setValue:self.scaleFactor forKey:kCIInputScaleKey];
    
    CIImage *scaledImageCI = [scaleFilter valueForKey:kCIOutputImageKey];
    
    cv::Mat ppKeyImageMat;
    ppKeyImageMat = [scaledImageCI CVMat3];
    ppKeyImageMat = preprocessImage(ppKeyImageMat);
    
    std::vector<cv::KeyPoint> key_image_keypoints;
    cv::Mat key_image_descriptors;
    computeKeyPointsAndDescriptors_AKAZE(ppKeyImageMat, key_image_keypoints, key_image_descriptors);
    
    //test to remove memory usage
    scaledImageCI = nil;
    ppKeyImageMat.release();
    
    // Iterate through the remaining images:
    for (CIImage *image in self.imagesCI)
    {
        float t;
        t = (double)cv::getTickCount();
        
        //  resize
        [scaleFilter setValue:image forKey:kCIInputImageKey];
        [scaleFilter setValue:self.scaleFactor forKey:kCIInputScaleKey];
        scaledImageCI = [scaleFilter valueForKey:kCIOutputImageKey];
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to resize: " << t << " milliseconds." << '\n';
        
        
        t = (double)cv::getTickCount();
        //  convert to Mat
        //  preprocess
        cv::Mat ppImageMat;
        ppImageMat = [scaledImageCI CVMat3];
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to convert to mat: " << t << " milliseconds." << '\n';
        
        t = (double)cv::getTickCount();
        ppImageMat = preprocessImage(ppImageMat);
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to preprocess: " << t << " milliseconds." << '\n';
        
        //  compute key points and descriptors
        t = (double)cv::getTickCount();
        std::vector<cv::KeyPoint> img_scaled_keypoints;
        cv::Mat img_scaled_descriptors;
        computeKeyPointsAndDescriptors_AKAZE(ppImageMat, img_scaled_keypoints, img_scaled_descriptors);
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to compute Ks and Ds: " << t << " milliseconds." << '\n';
        
        //  match features
        t = (double)cv::getTickCount();
        std::vector<cv::DMatch> matches;
        matchFeatures(key_image_descriptors, img_scaled_descriptors, matches, lowe_ratio, norm_type);
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to match Features: " << t << " milliseconds." << '\n';
        
        //  correspond points
        t = (double)cv::getTickCount();
        std::vector<cv::Point2f> corr_points_key_image;
        std::vector<cv::Point2f> corr_points_image;
        correspondPoints(key_image_keypoints, img_scaled_keypoints, matches, corr_points_key_image, corr_points_image);
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to correspond points: " << t << " milliseconds." << '\n';
        
        //  getHomography
        t = (double)cv::getTickCount();
        cv::Mat img_homography;
        img_homography = findHomography(corr_points_image, corr_points_key_image, cv::RANSAC, repro_threshold);
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to get scaled Homography: " << t << " milliseconds." << '\n';
        
        // compute homographies for full size images to full size key image
        t = (double)cv::getTickCount();
        
        cv::Mat up_matrix;
        cv::Mat down_matrix;
        
        computeScalingUpMatrix(factor, up_matrix);
        computeScalingDownMatrix(factor, down_matrix);
        
        cv::Mat full_homography;
        computeFullSizeHomography(up_matrix, down_matrix, img_homography, full_homography);
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to get full Homography: " << t << " milliseconds." << '\n';
        
        //  getWarpedCorners
        t = (double)cv::getTickCount();
        
        TSImageCorners *corners = [TSUtility rect2Corners:image.extent];
//        NSLog(@"Original corners: %@", corners);
        CVQuad cvCorners = [TSUtility corners2Struct:corners];
        cvCorners = warpCorners(cvCorners, full_homography);
        corners = [TSUtility struct2Corners:cvCorners];
//        NSLog(@"Warped corners: %@", corners);
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to get warped corners: " << t << " milliseconds." << '\n';
        
        if (!self.warpedCorners){
            self.warpedCorners = [[NSMutableArray alloc] init];
        }
        
        [self.warpedCorners addObject:corners];
    }
    
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    std::cout << "Total Time to preprocess: " << tt << " milliseconds." << '\n';
    
}

- (void)warpImages
{
    self.imagesWarpedCI = [[NSMutableArray alloc] init];
    //testing related
    self.imagesCanvasCI = [[NSMutableArray alloc] init];
    
    CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
    
    for (int i = 0; i < self.imagesCI.count; i++) {
        [warpFilter setValue:self.imagesCI[i] forKey:kCIInputImageKey];
        TSImageCorners *corners = self.warpedCorners[i];
        [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
        [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
        [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
        [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
        [self.imagesWarpedCI addObject:[warpFilter valueForKey:kCIOutputImageKey]];
        
        //testing related
        [self.imagesCanvasCI addObject:[warpFilter valueForKey:kCIOutputImageKey]];
    }
    // Testing related
    self.keyImageCanvasCI = self.keyImageCI;
    
}

// This function resizes and preprocesses the key image and all other images.
// This function populates the scaleFactor property used for resizing.
// This function populates the size properties for the key image and all other images.
// This function populates the properties for the preprossed key image and all other images.



// Ignore the stuff above here
- (void)computeWarpedCornersNoPersistence
{
    
    @autoreleasepool {
        float tt;
        tt = (double)cv::getTickCount();
        
        
        // key parameters and settings
        double lowe_ratio = 0.5;
        int norm_type = cv::NORM_HAMMING; //since we are using AKAZE which has binary descriptors
        double repro_threshold = 0.9;
        
        // Preprocess key image
        
        int workingResolution = 600000;
        
        // Establish working CIImage
        CIImage *workingCIImage;
        
        workingCIImage = [self.photoStore imageAtIndex:self.keyImageIndex];
        
        //TODO: remove this hack
        TSImageCorners *keyImageCorners = [TSUtility rect2Corners:workingCIImage.extent];
        
        int fullResolution = workingCIImage.extent.size.width * workingCIImage.extent.size.height;
        
        self.scaleFactor = [NSNumber numberWithDouble:calcResizeFactor(fullResolution, workingResolution)];
        
        double factor = [self.scaleFactor doubleValue];
        
        NSLog(@"The resize factor is %@", self.scaleFactor);
        
        CIFilter *scaleFilter = [CIFilter filterWithName:@"CILanczosScaleTransform"];
        [scaleFilter setValue:workingCIImage forKey:kCIInputImageKey];
        [scaleFilter setValue:self.scaleFactor forKey:kCIInputScaleKey];
        
        workingCIImage = [scaleFilter valueForKey:kCIOutputImageKey];
        //CIImage *scaledImageCI = [scaleFilter valueForKey:kCIOutputImageKey];
        
        cv::Mat ppKeyImageMat;
        ppKeyImageMat = [workingCIImage CVMat3];
        ppKeyImageMat = preprocessImage(ppKeyImageMat);
        
        std::vector<cv::KeyPoint> key_image_keypoints;
        cv::Mat key_image_descriptors;
        computeKeyPointsAndDescriptors_AKAZE(ppKeyImageMat, key_image_keypoints, key_image_descriptors);
        
        //test to remove memory usage
        //scaledImageCI = nil;
        workingCIImage = nil;
        ppKeyImageMat.release();
        
        // Iterate through the remaining images:
        //for (CIImage *image in self.imagesCI)
        for (int i = 0; i < self.numImages; i++)
        {
            
            @autoreleasepool {
                if (i == self.keyImageIndex) {
                    [self.warpedCorners addObject:keyImageCorners];
                    //TODO: verify break only breaks the current iteration
                    continue;
                } else {
                    workingCIImage = [self.photoStore imageAtIndex:i];
                }
                
                float t;
                t = (double)cv::getTickCount();
                
                // get corners before resizing
                TSImageCorners *corners = [TSUtility rect2Corners:workingCIImage.extent];
                
                //  resize
                [scaleFilter setValue:workingCIImage forKey:kCIInputImageKey];
                [scaleFilter setValue:self.scaleFactor forKey:kCIInputScaleKey];
                //scaledImageCI = [scaleFilter valueForKey:kCIOutputImageKey];
                workingCIImage = [scaleFilter valueForKey:kCIOutputImageKey];
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to resize: " << t << " milliseconds." << '\n';
                
                
                t = (double)cv::getTickCount();
                //  convert to Mat
                //  preprocess
                cv::Mat ppImageMat;
                //ppImageMat = [scaledImageCI CVMat3];
                ppImageMat = [workingCIImage CVMat3];
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to convert to mat: " << t << " milliseconds." << '\n';
                
                t = (double)cv::getTickCount();
                ppImageMat = preprocessImage(ppImageMat);
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to preprocess: " << t << " milliseconds." << '\n';
                
                //  compute key points and descriptors
                t = (double)cv::getTickCount();
                std::vector<cv::KeyPoint> img_scaled_keypoints;
                cv::Mat img_scaled_descriptors;
                computeKeyPointsAndDescriptors_AKAZE(ppImageMat, img_scaled_keypoints, img_scaled_descriptors);
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to compute Ks and Ds: " << t << " milliseconds." << '\n';
                
                //  match features
                t = (double)cv::getTickCount();
                std::vector<cv::DMatch> matches;
                matchFeatures(key_image_descriptors, img_scaled_descriptors, matches, lowe_ratio, norm_type);
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to match Features: " << t << " milliseconds." << '\n';
                
                //  correspond points
                t = (double)cv::getTickCount();
                std::vector<cv::Point2f> corr_points_key_image;
                std::vector<cv::Point2f> corr_points_image;
                correspondPoints(key_image_keypoints, img_scaled_keypoints, matches, corr_points_key_image, corr_points_image);
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to correspond points: " << t << " milliseconds." << '\n';
                
                //  getHomography
                t = (double)cv::getTickCount();
                cv::Mat img_homography;
                img_homography = findHomography(corr_points_image, corr_points_key_image, cv::RANSAC, repro_threshold);
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to get scaled Homography: " << t << " milliseconds." << '\n';
                
                // compute homographies for full size images to full size key image
                t = (double)cv::getTickCount();
                
                cv::Mat up_matrix;
                cv::Mat down_matrix;
                
                computeScalingUpMatrix(factor, up_matrix);
                computeScalingDownMatrix(factor, down_matrix);
                
                cv::Mat full_homography;
                computeFullSizeHomography(up_matrix, down_matrix, img_homography, full_homography);
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to get full Homography: " << t << " milliseconds." << '\n';
                
                //  getWarpedCorners
                t = (double)cv::getTickCount();
                
                //TSImageCorners *corners = [TSUtility rect2Corners:image.extent]; //already got corners
                //        NSLog(@"Original corners: %@", corners);
                CVQuad cvCorners = [TSUtility corners2Struct:corners];
                cvCorners = warpCorners(cvCorners, full_homography);
                corners = [TSUtility struct2Corners:cvCorners];
                //        NSLog(@"Warped corners: %@", corners);
                t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
                std::cout << "Time to get warped corners: " << t << " milliseconds." << '\n';
                
                if (!self.warpedCorners){
                    self.warpedCorners = [[NSMutableArray alloc] init];
                }
                
                [self.warpedCorners addObject:corners];
                
                //TODO: Look into purging and releasing some stuff
            }
            
        }
        
        tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
        std::cout << "Total Time to preprocess: " << tt << " milliseconds." << '\n';
    }
    
    
    
    
    
}

- (void)warpImagesNoPersistence
{
    
    @autoreleasepool {
        self.imagesWarpedCI = [[NSMutableArray alloc] init];
        //testing related
        self.imagesCanvasCI = [[NSMutableArray alloc] init];
        
        
        CIFilter *warpFilter = [CIFilter filterWithName:@"CIPerspectiveTransform"];
        
        // Establish working CIImage
        CIImage *workingCIImage;
        
        //for (int i = 0; i < self.imagesCI.count; i++) {
        for (int i = 0; i < self.numImages; i++) {
            if (i == self.keyImageIndex) {
                continue;
            } else {
                workingCIImage = [self.photoStore imageAtIndex:i];
            }
            
            [warpFilter setValue:workingCIImage forKey:kCIInputImageKey];
            TSImageCorners *corners = self.warpedCorners[i];
            [warpFilter setValue:corners.topLeft forKey:@"inputTopLeft"];
            [warpFilter setValue:corners.topRight forKey:@"inputTopRight"];
            [warpFilter setValue:corners.bottomLeft forKey:@"inputBottomLeft"];
            [warpFilter setValue:corners.bottomRight forKey:@"inputBottomRight"];
            [self.imagesWarpedCI addObject:[warpFilter valueForKey:kCIOutputImageKey]];
            
            //testing related
            [self.imagesCanvasCI addObject:[warpFilter valueForKey:kCIOutputImageKey]];
        }
        // Testing related (not sure if this is needed still but...)
        // TODO: verify necessary or remove
        //self.keyImageCanvasCI = self.keyImageCI;
        self.keyImageCanvasCI = [self.photoStore imageAtIndex:self.keyImageIndex];
        NSLog(@"There should be a non nill keyImageCanvasCI");
    }
    
    
}

// This function produces an average image from all images and key image.
// This function populates the averageImageCI property.
- (void)averageAllImagesNoPersistence
{
    @autoreleasepool {
        float t;
        t = (double)cv::getTickCount();
        
        
        //Create a black core image
        CIColor *black = [CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0];
        CIImage *blackImage = [CIImage imageWithColor:black];
        
        // Create an imageAccumulator
        CIImageAccumulator *imageAccumulator = [CIImageAccumulator imageAccumulatorWithExtent:self.keyImageCanvasCI.extent format:kCIFormatRGBAh colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        [imageAccumulator setImage:blackImage dirtyRect:self.keyImageCanvasCI.extent];
        
        CIFilter *countNonBlackFilter = [CIFilter filterWithName:@"TSCountNonBlackFilter"];
        
        [countNonBlackFilter setValue:self.keyImageCanvasCI
                               forKey:kCIInputImageKey];
        [countNonBlackFilter setValue:[imageAccumulator image]
                               forKey:@"inputAccumulatedMultipliers"];
        
        [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey]];
        
        for (CIImage *img in self.imagesCanvasCI){
            [countNonBlackFilter setValue:img forKey:kCIInputImageKey];
            [countNonBlackFilter setValue:[imageAccumulator image]
                                   forKey:@"inputAccumulatedMultipliers"];
            
            [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey]];
            [imageAccumulator setImage:[countNonBlackFilter valueForKey:kCIOutputImageKey] dirtyRect:self.keyImageCanvasCI.extent];
        }
        
        self.averageImageMuliplierCI = [imageAccumulator image];
        
        t = (double)cv::getTickCount();
        
        // create a new image accumulator
        CIImageAccumulator *imageAccumulatorDos = [CIImageAccumulator imageAccumulatorWithExtent:self.keyImageCanvasCI.extent format:kCIFormatRGBAh colorSpace:CGColorSpaceCreateWithName(kCGColorSpaceGenericRGBLinear)];
        
        [imageAccumulatorDos setImage:blackImage dirtyRect:self.keyImageCanvasCI.extent];
        
        CIFilter *multFilter = [CIFilter filterWithName:@"TSMultiplyImagesFilter"];
        
        //testing
        [multFilter setValue:self.keyImageCanvasCI forKey:kCIInputImageKey];
        [multFilter setValue:self.averageImageMuliplierCI forKey:@"inputMultiplierImage"];
        
        CIFilter *addFilter = [CIFilter filterWithName:@"TSAddImagesFilter"];
        [addFilter setValue:[multFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
        [addFilter setValue:[imageAccumulatorDos image] forKey:@"inputAdditiveImage"];
        [imageAccumulatorDos setImage:[addFilter valueForKey:kCIOutputImageKey] dirtyRect:self.keyImageCanvasCI.extent];
        
        for (CIImage *img in self.imagesCanvasCI){
            //testing
            [multFilter setValue:img forKey:kCIInputImageKey];
            [multFilter setValue:self.averageImageMuliplierCI forKey:@"inputMultiplierImage"];
            [addFilter setValue:[multFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
            [addFilter setValue:[imageAccumulatorDos image] forKey:@"inputAdditiveImage"];
            [imageAccumulatorDos setImage:[addFilter valueForKey:kCIOutputImageKey] dirtyRect:self.keyImageCanvasCI.extent];
        }
        
        self.averageImageCI = [imageAccumulatorDos image];
        t = 1000*((double)cv::getTickCount() - t)/cv::getTickFrequency();
        std::cout << "Time to construct finish Averaging: " << t << " milliseconds." << '\n';
        
    }
    
    //
}

@end
