//
//  TSAndMaskFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSAndMaskFilter.h"

@implementation TSAndMaskFilter

static CIColorKernel *andMaskKernel = nil;

- (id)init
{
    if (andMaskKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"andMask"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        andMaskKernel = kernels[0];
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
    
    return [andMaskKernel applyWithExtent:dod arguments:@[self.firstMask,
                                                           self.secondMask]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSAndMaskFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"And Mask Filter",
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
