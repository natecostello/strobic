//
//  TSLinearToSRGBFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/24/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSLinearToSRGBFilter.h"

@implementation TSLinearToSRGBFilter

static CIColorKernel *LinearToSRGBKernel = nil;

- (id)init
{
    if (LinearToSRGBKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"linearToSRGB"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        LinearToSRGBKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{@"inputImage" : @{kCIAttributeType: kCIAttributeTypeImage}};
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputImage.extent;
    
    return [LinearToSRGBKernel applyWithExtent:dod arguments:@[self.inputImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSLinearToSRGBFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Linear To SRGB Filter",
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
