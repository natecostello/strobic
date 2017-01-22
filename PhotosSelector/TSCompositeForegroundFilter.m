//
//  TSCompositeForegroundFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSCompositeForegroundFilter.h"

@implementation TSCompositeForegroundFilter

static CIColorKernel *compositeForegroundKernel = nil;

- (id)init
{
    if (compositeForegroundKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"compositeForeground"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        compositeForegroundKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputImage"               : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputImageMask"           : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputCompositeForeground" : @{kCIAttributeType: kCIAttributeTypeImage},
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
    CGRect dod = self.inputCompositeForeground.extent;
    
    return [compositeForegroundKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                      self.inputImageMask,
                                                                      self.inputCompositeForeground,
                                                                      self.inputOpacity]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSCompositeForegroundFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Composite Foreground Filter",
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
