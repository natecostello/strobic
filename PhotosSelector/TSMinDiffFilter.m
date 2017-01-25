//
//  TSMinDiffFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/24/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSMinDiffFilter.h"

@implementation TSMinDiffFilter
static CIColorKernel *minDiffKernel = nil;

- (id)init
{
    if (minDiffKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"minDiff"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        minDiffKernel = kernels[0];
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
    
    return [minDiffKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                          self.inputAverageImage,
                                                          self.inputDifferenceImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSMinDiffFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Min Difference Filter",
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
