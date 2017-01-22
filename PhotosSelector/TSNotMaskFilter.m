//
//  TSNotMaskFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSNotMaskFilter.h"

@implementation TSNotMaskFilter

static CIColorKernel *notMaskKernel = nil;

- (id)init
{
    if (notMaskKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"notMask"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        notMaskKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputMask"        : @{kCIAttributeType: kCIAttributeTypeImage}};
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputMask.extent;
    
    return [notMaskKernel applyWithExtent:dod arguments:@[self.inputMask]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSNotMaskFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Not Mask Filter",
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
