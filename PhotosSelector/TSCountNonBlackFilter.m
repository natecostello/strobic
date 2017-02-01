//
//  TSCountNonBlackFilter.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 4/29/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSCountNonBlackFilter.h"

@implementation TSCountNonBlackFilter

static CIColorKernel *countNonBlackKernel = nil;

- (id)init
{
    if (countNonBlackKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"countNonBlack"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        countNonBlackKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputAccumulatedMultipliers" : @{kCIAttributeType: kCIAttributeTypeImage}
             };
}

- (CIImage *)outputImage
{
    //TODO consider making extent the accumulator to fix banding problem
    CGRect dod = self.inputAccumulatedMultipliers.extent;
//    CISampler *imgSrc = [CISampler samplerWithImage:inputImage];
//    CISampler *multSrc = [CISampler samplerWithImage:accumulatedMultipliers];
    
    return [countNonBlackKernel applyWithExtent:dod arguments:@[self.inputImage, self.inputAccumulatedMultipliers]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSCountNonBlackFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Count Non-black Filter",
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

