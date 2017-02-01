//
//  TSFilteredMaxDifferenceTranFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/29/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSFilteredMaxDifferenceTranFilter.h"

@implementation TSFilteredMaxDifferenceTranFilter

static CIColorKernel *filteredMaxDifferenceTranKernel = nil;

- (id)init
{
    if (filteredMaxDifferenceTranKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"filteredMaxDifferenceTran"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        filteredMaxDifferenceTranKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{@"inputImage"              : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputAverageImage"       : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputDifferenceImage"    : @{kCIAttributeType: kCIAttributeTypeImage},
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
                     },
             @"inputFilteredImage"          : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputFilteredAverageImage"   : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputFilteredDifferenceImage"   : @{kCIAttributeType: kCIAttributeTypeImage}
             
             };
}

- (CIImage *)outputImage
{
    //TODO this may need to be the larger image extent
    //CGRect dod = self.inputImage.extent;
    CGRect dod = self.inputAverageImage.extent;
    
    return [filteredMaxDifferenceTranKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                            self.inputAverageImage,
                                                                            self.inputDifferenceImage,
                                                                            self.inputThreshold,
                                                                            self.inputOpacity,
                                                                            self.inputFilteredImage,
                                                                            self.inputFilteredAverageImage,
                                                                            self.inputFilteredDifferenceImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSFilteredMaxDifferenceTranFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Filtered Max Difference Transparent Filter",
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
