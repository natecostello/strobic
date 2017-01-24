//
//  TSSRGBToLinearFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/24/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSSRGBToLinearFilter.h"

@implementation TSSRGBToLinearFilter

static CIColorKernel *sRGBToLinearKernel = nil;

- (id)init
{
    if (sRGBToLinearKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"sRGBToLinear"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        sRGBToLinearKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputImage"        : @{kCIAttributeType: kCIAttributeTypeImage}};
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputImage.extent;
    
    return [sRGBToLinearKernel applyWithExtent:dod arguments:@[self.inputImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSSRGBToLinearFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"SRGB To Linear Filter",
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
