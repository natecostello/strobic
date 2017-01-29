//
//  TSFilteredMinDiff.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/28/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSFilteredMinDiffFilter.h"

@implementation TSFilteredMinDiffFilter

static CIColorKernel *filteredMinDiffKernel = nil;

- (id)init
{
    if (filteredMinDiffKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"filteredMinDiff"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        filteredMinDiffKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputImage"                : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputAverageImage"         : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputDifferenceImage"      : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputFilteredImage"        : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputFilteredAverageImage" : @{kCIAttributeType: kCIAttributeTypeImage}
             };
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputImage.extent;
    
    return [filteredMinDiffKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                  self.inputAverageImage,
                                                                  self.inputDifferenceImage,
                                                                  self.inputFilteredImage,
                                                                  self.inputFilteredAverageImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSFilteredMinDiffFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Filtered Min Difference Filter",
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
