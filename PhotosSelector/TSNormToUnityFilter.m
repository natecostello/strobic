//
//  TSNormToUnityFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/25/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSNormToUnityFilter.h"

@implementation TSNormToUnityFilter

static CIColorKernel *normToUnityKernel = nil;

- (id)init
{
    if (normToUnityKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"normToUnity"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        normToUnityKernel = kernels[0];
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
    
    return [normToUnityKernel applyWithExtent:dod arguments:@[self.inputImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSNormToUnityFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Norm To Unity Filter",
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
