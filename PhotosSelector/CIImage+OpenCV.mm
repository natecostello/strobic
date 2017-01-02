//
//  CIImage+OpenCV.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 4/30/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "CIImage+OpenCV.h"

@implementation CIImage (OpenCV)

-(cv::Mat)CVMat
{
    float tt;
    tt = (double)cv::getTickCount();
    CIContext *context = [CIContext contextWithOptions:NULL];
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to create CIContext: " << tt << " milliseconds." << '\n';
    
    tt = (double)cv::getTickCount();
    CGImageRef cgImg = [context createCGImage:self fromRect:self.extent];
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to create CGImageRef: " << tt << " milliseconds." << '\n';
    
    tt = (double)cv::getTickCount();
    CGColorSpaceRef colorSpace = CGImageGetColorSpace(cgImg);
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to create CGColorSpaceRef: " << tt << " milliseconds." << '\n';
    
    //    CGFloat cols = self.size.width;
    tt = (double)cv::getTickCount();
    CGFloat cols = CGImageGetWidth(cgImg);
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to create CGFloat width: " << tt << " milliseconds." << '\n';
    
    //    CGFloat rows = self.size.height;
    tt = (double)cv::getTickCount();
    CGFloat rows = CGImageGetHeight(cgImg);
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to create CGFloat rows: " << tt << " milliseconds." << '\n';
    
    tt = (double)cv::getTickCount();
    cv::Mat cvMat(rows, cols, CV_8UC4); // 8 bits per component, 4 channels
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to create cv::Mat: " << tt << " milliseconds." << '\n';
    
    tt = (double)cv::getTickCount();
    CGContextRef contextRef = CGBitmapContextCreate(cvMat.data,                 // Pointer to  data
                                                    cols,                       // Width of bitmap
                                                    rows,                       // Height of bitmap
                                                    8,                          // Bits per component
                                                    cvMat.step[0],              // Bytes per row
                                                    colorSpace,                 // Colorspace
                                                    kCGImageAlphaNoneSkipLast |
                                                    kCGBitmapByteOrderDefault); // Bitmap info flags
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to create CGContextRef: " << tt << " milliseconds." << '\n';
    
    tt = (double)cv::getTickCount();
    CGContextDrawImage(contextRef, CGRectMake(0, 0, cols, rows), cgImg);
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to CGContextDrawImage: " << tt << " milliseconds." << '\n';
    
    tt = (double)cv::getTickCount();
    CGContextRelease(contextRef);
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to CGContextRelease: " << tt << " milliseconds." << '\n';
    
    tt = (double)cv::getTickCount();
    CGImageRelease(cgImg);
    tt = 1000*((double)cv::getTickCount() - tt)/cv::getTickFrequency();
    //std::cout << "Time to CGImageRelease: " << tt << " milliseconds." << '\n';
    
    return cvMat;
}

- (cv::Mat)CVMat3
{
    cv::Mat result = [self CVMat];
    cv::cvtColor(result , result , CV_RGBA2RGB);
    return result;
    
}

-(cv::Mat)CVGrayscaleMat
{
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceGray();
    CIContext *context = [CIContext contextWithOptions:NULL];
    CGImageRef cgImg = [context createCGImage:self fromRect:self.extent];
    CGFloat cols = CGImageGetWidth(cgImg);
    CGFloat rows = CGImageGetHeight(cgImg);
    
//    CGFloat cols = self.size.width;
//    CGFloat rows = self.size.height;
    
    cv::Mat cvMat(rows, cols, CV_8UC1); // 8 bits per component, 1 channels
    //    CGContextRef contextRef = CGBitmapContextCreate(cvMat.data,                 // Pointer to data
    //                                                    cols,                       // Width of bitmap
    //                                                    rows,                       // Height of bitmap
    //                                                    8,                          // Bits per component
    //                                                    cvMat.step[0],              // Bytes per row
    //                                                    colorSpace,                 // Colorspace
    //                                                    kCGImageAlphaNoneSkipLast |
    //                                                    kCGBitmapByteOrderDefault); // Bitmap info flags
    CGContextRef contextRef = CGBitmapContextCreate(cvMat.data,                 // Pointer to data
                                                    cols,                       // Width of bitmap
                                                    rows,                       // Height of bitmap
                                                    8,                          // Bits per component
                                                    cvMat.step[0],              // Bytes per row
                                                    colorSpace,                 // Colorspace
                                                    kCGImageAlphaNone |
                                                    kCGBitmapByteOrderDefault); // Bitmap info flags
    
    CGContextDrawImage(contextRef, CGRectMake(0, 0, cols, rows), cgImg);
    CGContextRelease(contextRef);
    CGColorSpaceRelease(colorSpace);
    CGImageRelease(cgImg);
    
    return cvMat;
}

+ (CIImage *)imageWithCVMat:(const cv::Mat&)cvMat
{
    return [[CIImage alloc] initWithCVMat:cvMat];
}

- (id)initWithCVMat:(const cv::Mat&)cvMat
{
    cv::Mat test;
    
    //NSLog(@"Number of elements in cvMat is: %d", (int)cvMat.elemSize());
    
    CGColorSpaceRef colorSpace;
    if (cvMat.elemSize() == 1) {
        colorSpace = CGColorSpaceCreateDeviceGray();
        //This branch will cause errors
    } else {
        colorSpace = CGColorSpaceCreateDeviceRGB();
        cv::cvtColor(cvMat, test, CV_RGB2RGBA);
        
        //NSLog(@"Number of elements in cvMat is: %d", (int)cvMat.elemSize());
        
    }
    
    
//    NSData *data = [NSData dataWithBytes:cvMat.data length:cvMat.elemSize() * cvMat.total()];
    NSData *data = [NSData dataWithBytes:test.data length:test.elemSize() * test.total()];
    
//    if (cvMat.elemSize() == 1) {
//        colorSpace = CGColorSpaceCreateDeviceGray();
//    } else {
//        colorSpace = CGColorSpaceCreateDeviceRGB();
//    }
    
//    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
//    //NSLog(@"Pixel Element Size is : %d", (int)cvMat.elemSize());
//    // Creating CGImage from cv::Mat
//    CGImageRef imageRef = CGImageCreate(cvMat.cols,                                 //width
//                                        cvMat.rows,                                 //height
//                                        8,                                          //bits per component
//                                        8 * cvMat.elemSize(),                       //bits per pixel
//                                        cvMat.step[0],                              //bytesPerRow
//                                        colorSpace,                                 //colorspace
//                                        kCGImageAlphaLast|kCGBitmapByteOrderDefault,// bitmap info
//                                        provider,                                   //CGDataProviderRef
//                                        NULL,                                       //decode
//                                        false,                                      //should interpolate
//                                        kCGRenderingIntentDefault                   //intent
//                                        );
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
    //NSLog(@"Pixel Element Size is : %d", (int)test.elemSize());
    // Creating CGImage from cv::Mat
    CGImageRef imageRef = CGImageCreate(test.cols,                                 //width
                                        test.rows,                                 //height
                                        8,                                          //bits per component
                                        8 * test.elemSize(),                       //bits per pixel
                                        test.step[0],                              //bytesPerRow
                                        colorSpace,                                 //colorspace
                                        kCGImageAlphaLast|kCGBitmapByteOrderDefault,// bitmap info
                                        provider,                                   //CGDataProviderRef
                                        NULL,                                       //decode
                                        false,                                      //should interpolate
                                        kCGRenderingIntentDefault                   //intent
                                        );
    
    // Getting CIImage from CGImage
    self = [self initWithCGImage:imageRef];
    CGImageRelease(imageRef);
    CGDataProviderRelease(provider);
    CGColorSpaceRelease(colorSpace);
    
    return self;
}



@end
