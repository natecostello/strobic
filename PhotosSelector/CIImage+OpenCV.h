//
//  CIImage+OpenCV.h
//  SwiftStitch
//
//  Created by Nathaniel Costello on 4/30/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

//#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <CoreImage/CoreImage.h>
#import <opencv2/opencv.hpp>

@interface CIImage (OpenCV)

//cv::Mat to CIImage
+ (CIImage *)imageWithCVMat:(const cv::Mat&)cvMat;
- (id)initWithCVMat:(const cv::Mat&)cvMat;

//CIImage to cv::Mat
- (cv::Mat)CVMat;
- (cv::Mat)CVMat3;  // no alpha channel
- (cv::Mat)CVGrayscaleMat;

@end

//@interface UIImage (OpenCV)
//
//
//
//@end