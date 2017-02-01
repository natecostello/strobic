//
//  TSAddImages.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/1/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSAddImagesFilter.h"

@implementation TSAddImagesFilter

static CIColorKernel *addImagesKernel = nil;

- (id)init
{
    if (addImagesKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"addImages"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        addImagesKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputAdditiveImage" : @{kCIAttributeType: kCIAttributeTypeImage}
             };
}

- (CIImage *)outputImage
{
    //TODO: this should probably be inputAdditiveImage since the extent would be dictated by the accumulator which corresponds to the key image (VALI ERROR)
    CGRect dod = self.inputAdditiveImage.extent;
    //    CISampler *imgSrc = [CISampler samplerWithImage:inputImage];
    //    CISampler *multSrc = [CISampler samplerWithImage:accumulatedMultipliers];
    
    return [addImagesKernel applyWithExtent:dod arguments:@[self.inputImage, self.inputAdditiveImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSAddImagesFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Add Images Filter",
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
