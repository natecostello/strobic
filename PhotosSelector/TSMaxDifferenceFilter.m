//
//  TSMaxDifferenceFilter.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/1/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSMaxDifferenceFilter.h"

@implementation TSMaxDifferenceFilter
static CIColorKernel *maxDifferenceKernel = nil;

- (id)init
{
    if (maxDifferenceKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"maxDifference"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        maxDifferenceKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputAverageImage" : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputDifferenceImage" : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputThreshold" : @{
                     kCIAttributeType    : kCIAttributeTypeScalar,
                     kCIAttributeMin     : @0.0,
                     kCIAttributeMax     : @1.0,
                     kCIAttributeDefault : @0.1
                     }
             
             };
}

- (CIImage *)outputImage
{
    //TODO this might need to be the differnce image extent
    CGRect dod = self.inputImage.extent;
    
    return [maxDifferenceKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                            self.inputAverageImage,
                                                            self.inputDifferenceImage,
                                                            self.inputThreshold]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSMaxDifferenceFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Max Difference Filter",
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
