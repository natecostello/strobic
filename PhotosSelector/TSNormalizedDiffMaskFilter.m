//
//  TSNormalizedDiffMask.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/27/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSNormalizedDiffMaskFilter.h"

@implementation TSNormalizedDiffMaskFilter

static CIColorKernel *normalizedDiffMaskKernel = nil;

- (id)init
{
    if (normalizedDiffMaskKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"normalizedDiffMask"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        
        
        //NSMutableArray *messageLog = [NSMutableArray array];
        //NSArray *kernels = [[CIColorKernel class] performSelector:@selector(kernelsWithString:messageLog:) withObject:code withObject:messageLog];
        //if ( messageLog.count > 0) //NSLog(@"Error: %@", messageLog.description);
        
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        normalizedDiffMaskKernel = kernels[0];
        
        
        
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputImage"        : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputAverageImage" : @{kCIAttributeType: kCIAttributeTypeImage},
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
    //CGRect dod = self.inputImage.extent;
    CGRect dod = self.inputAverageImage.extent;
    
    return [normalizedDiffMaskKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                     self.inputAverageImage,
                                                                     self.inputThreshold]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSNormalizedDiffMaskFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Normalized Diff Mask Filter",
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
