//
//  TSCompositeBackground.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSCompositeBackgroundFilter.h"

@implementation TSCompositeBackgroundFilter

static CIColorKernel *compositeBackgroundKernel = nil;

- (id)init
{
    if (compositeBackgroundKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"compositeBackground"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        compositeBackgroundKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputImage"               : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputImageMask"           : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputCompositeBackground" : @{kCIAttributeType: kCIAttributeTypeImage}
             };
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputCompositeBackground.extent;
    
    return [compositeBackgroundKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                      self.inputImageMask,
                                                                      self.inputCompositeBackground]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSCompositeBackgroundFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Composite Background Filter",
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
