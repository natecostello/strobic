//
//  TSNormalizedMinDiffFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/27/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSNormalizedMinDiffFilter.h"

@implementation TSNormalizedMinDiffFilter
static CIColorKernel *normalizedMinDiffKernel = nil;

- (id)init
{
    if (normalizedMinDiffKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"normalizedMinDiff"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        normalizedMinDiffKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputImage"           : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputAverageImage"    : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputDifferenceImage" : @{kCIAttributeType: kCIAttributeTypeImage}
             };
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputImage.extent;
    
    return [normalizedMinDiffKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                    self.inputAverageImage,
                                                                    self.inputDifferenceImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSNormalizedMinDiffFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Normalized Min Difference Filter",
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
