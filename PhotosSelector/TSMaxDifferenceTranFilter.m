//
//  TSMaxDifferenceTranFilter.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/20/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TSMaxDifferenceTranFilter.h"

@implementation TSMaxDifferenceTranFilter

static CIColorKernel *maxDifferenceTranKernel = nil;

- (id)init
{
    if (maxDifferenceTranKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"maxDifferenceTran"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        maxDifferenceTranKernel = kernels[0];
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
                     },
             @"inputOpacity" : @{
                     kCIAttributeType    : kCIAttributeTypeScalar,
                     kCIAttributeMin     : @0.0,
                     kCIAttributeMax     : @1.0,
                     kCIAttributeDefault : @1.0
                     }
             
             };
}

- (CIImage *)outputImage
{
    //TODO this may need to be the larger image extent
    CGRect dod = self.inputAverageImage.extent;
    
    return [maxDifferenceTranKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                    self.inputAverageImage,
                                                                    self.inputDifferenceImage,
                                                                    self.inputThreshold,
                                                                    self.inputOpacity]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSMaxDifferenceTranFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Max Difference Transparent Filter",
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
