//
//  TSOrMaskFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSOrMaskFilter.h"

@implementation TSOrMaskFilter

static CIColorKernel *orMaskKernel = nil;

- (id)init
{
    if (orMaskKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"orMask"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        orMaskKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"firstMask"        : @{kCIAttributeType: kCIAttributeTypeImage},
             @"secondMask"       : @{kCIAttributeType: kCIAttributeTypeImage}};
}

- (CIImage *)outputImage
{
    CGRect dod = self.firstMask.extent;
    
    return [orMaskKernel applyWithExtent:dod arguments:@[self.firstMask,
                                                         self.secondMask]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSOrMaskFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Or Mask Filter",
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
