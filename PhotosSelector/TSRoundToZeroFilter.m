//
//  TSRoundToZeroFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSRoundToZeroFilter.h"

@implementation TSRoundToZeroFilter

static CIColorKernel *roundToZeroKernel = nil;

- (id)init
{
    if (roundToZeroKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"roundToZero"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        roundToZeroKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputImage"        : @{kCIAttributeType: kCIAttributeTypeImage},
             };
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputImage.extent;
    
    return [roundToZeroKernel applyWithExtent:dod arguments:@[self.inputImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSRoundToZeroFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Round To Zero Filter",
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
