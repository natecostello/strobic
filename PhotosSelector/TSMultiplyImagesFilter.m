//
//  TSMultiplyImages.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/1/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSMultiplyImagesFilter.h"

@implementation TSMultiplyImagesFilter

static CIColorKernel *multiplyImagesKernel = nil;

- (id)init
{
    if (multiplyImagesKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"multiplyImages"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        multiplyImagesKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputMultiplierImage" : @{kCIAttributeType: kCIAttributeTypeImage}
             };
}

- (CIImage *)outputImage
{
    //CGRect dod = self.inputImage.extent;
    CGRect dod = self.inputMultiplierImage.extent;
    
    //    CISampler *imgSrc = [CISampler samplerWithImage:inputImage];
    //    CISampler *multSrc = [CISampler samplerWithImage:accumulatedMultipliers];
    
    return [multiplyImagesKernel applyWithExtent:dod arguments:@[self.inputImage, self.inputMultiplierImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSMultiplyImagesFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Multiply Filter",
       kCIAttributeFilterCategories : @[
               kCICategoryColorAdjustment, kCICategoryVideo,
               kCICategoryStillImage, kCICategoryInterlaced,
               kCICategoryNonSquarePixels]}
     ];
}

+ (CIFilter *)filterWithName: (NSString *)name
{
    CIFilter  *filter;
    filter = [[self alloc] init];
    return filter;
}
@end
