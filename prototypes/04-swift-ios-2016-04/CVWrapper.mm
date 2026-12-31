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


@implementation CVWrapper

+ (UIImage*) processImageWithOpenCV: (UIImage*) inputImage
{
    NSArray* imageArray = [NSArray arrayWithObject:inputImage];
    UIImage* result = [[self class] processWithArray:imageArray];
    return result;
}

+ (UIImage*) processWithOpenCVImage1:(UIImage*)inputImage1 image2:(UIImage*)inputImage2;
{
    NSArray* imageArray = [NSArray arrayWithObjects:inputImage1,inputImage2,nil];
    UIImage* result = [[self class] processWithArray:imageArray];
    return result;
}

+ (UIImage*) processWithArray:(NSArray*)imageArray
{
    if ([imageArray count]==0){
        NSLog (@"imageArray is empty");
        return 0;
        }
    std::vector<cv::Mat> matImages;

    for (id image in imageArray) {
        if ([image isKindOfClass: [UIImage class]]) {
            /*
             All images taken with the iPhone/iPa cameras are LANDSCAPE LEFT orientation. The  UIImage imageOrientation flag is an instruction to the OS to transform the image during display only. When we feed images into openCV, they need to be the actual orientation that we expect them to be for stitching. So we rotate the actual pixel matrix here if required.
             */
            UIImage* rotatedImage = [image rotateToImageOrientation];
            cv::Mat matImage = [rotatedImage CVMat3];
            NSLog (@"matImage: %@",image);
            matImages.push_back(matImage);
        }
    }
    NSLog (@"stitching...");
    cv::Mat stitchedMat = stitch (matImages);
    UIImage* result =  [UIImage imageWithCVMat:stitchedMat];
    return result;
}

+ (UIImage*) processWithArrayTS:(NSArray*)imageArray
{
    //testing the utility class
    TSUtility *util = [[TSUtility alloc] init];
//    [util setUpFileSystem];
//    //UIImage *utilTestKeyImage = imageArray[1];
//    [util addKeyImage:imageArray[1] withImageIndex:1];
//    //UIImage *utilTestImage0 = imageArray[0];
//    [util addImage:imageArray[0] withImageIndex:0];
//    //UIImage *utilTestImage2 = imageArray[2];
//    [util addImage:imageArray[2] withImageIndex:2];
    
    int i = 0;
    for (UIImage *image in imageArray){
        if (i == 1){
            [util addKeyUIImage:image];
        } else {
            [util addUIImage:image];
        }
        i++;
    }

    
    i = 0;
    for (UIImage *image in imageArray){
        if (i == 1){
            [util addKeyCIImage:[[CIImage alloc] initWithCGImage:image.CGImage]];
        } else {
            [util addCIImage:[[CIImage alloc] initWithCGImage:image.CGImage]];
        }
        i++;
    }

    [util computeWarpedCorners];
    [util warpImages];
    [util averageAllImages];
    [util computeMaxDifferenceImage];
    
    
//    [util preprocessImages];
//    [util computeHomographies];
//    [util computeCanvasSizeAndOffset];
//    [util computeTranslationMatrix];
//    [util canvasKeyImage];
//    [util canvasImages];
//    [util averageAllImages];
//    [util computeMaxDifferenceImage];
    //util = nil;
    
    
    NSLog(@"TSUtility portion complete");
    
//    if ([imageArray count]==0){
//        NSLog (@"imageArray is empty");
//        return 0;
//    }
//    float size;
//    UIImage *img = imageArray[0];
//    size = (float)(img.size.width * img.size.height * img.scale);
//    NSLog(@"Image0 size in MP is : %f", size);
//    
//    
//    std::vector<cv::Mat> matImages;
//    //nsc add
//    cv::Mat keyImage;
//    int img_cnt = 0;
//    int num_images = imageArray.count;
//    int middle_image_num = (num_images)/2;
//    NSLog(@"Key image index is %d", middle_image_num);
//    
//    
//    for (id image in imageArray) {
//        if ([image isKindOfClass: [UIImage class]]) {
//            /*
//             All images taken with the iPhone/iPa cameras are LANDSCAPE LEFT orientation. The  UIImage imageOrientation flag is an instruction to the OS to transform the image during display only. When we feed images into openCV, they need to be the actual orientation that we expect them to be for stitching. So we rotate the actual pixel matrix here if required.
//             */
//            UIImage* rotatedImage = [image rotateToImageOrientation];
//            cv::Mat matImage = [rotatedImage CVMat3];
//            NSLog (@"matImage: %@",image);
//            if (img_cnt == middle_image_num){
//                keyImage = matImage;
//            } else {
//                matImages.push_back(matImage);
//            }
//            
//        }
//        img_cnt++;
//    }
//    NSLog (@"stamping...");
//    cv::Mat stitchedMat = timeStamp (keyImage, matImages);
//    UIImage* result =  [UIImage imageWithCVMat:stitchedMat];
//    return result;
    return util.testImage;
}


@end
