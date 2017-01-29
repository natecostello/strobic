//
//  TSNormalizedColorFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/28/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSNormalizedColorFilter.h"

@implementation TSNormalizedColorFilter

static CIColorKernel *normalizedColorKernel = nil;

- (id)init
{
    if (normalizedColorKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"normalizedColor"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        normalizedColorKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{@"inputImage"        : @{kCIAttributeType: kCIAttributeTypeImage}};
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputImage.extent;
    
    return [normalizedColorKernel applyWithExtent:dod arguments:@[self.inputImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSNormalizedColorFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Normalized Color Filter",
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
