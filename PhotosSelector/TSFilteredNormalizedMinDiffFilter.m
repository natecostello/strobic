//
//  TSFilteredNormalizedMinDiffFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/28/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSFilteredNormalizedMinDiffFilter.h"

@implementation TSFilteredNormalizedMinDiffFilter

static CIColorKernel *filteredNormalizedMinDiffKernel = nil;

- (id)init
{
    if (filteredNormalizedMinDiffKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"filteredNormalizedMinDiff"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        filteredNormalizedMinDiffKernel = kernels[0];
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
    
    return [filteredNormalizedMinDiffKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                  self.inputAverageImage,
                                                                  self.inputDifferenceImage,
                                                                  self.inputFilteredImage,
                                                                  self.inputFilteredAverageImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSFilteredNormalizedMinDiffFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Filtered Normalized Min Difference Filter",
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
