//
//  TSNormalizedDiffColorFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/28/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSNormalizedDiffColorFilter.h"

@implementation TSNormalizedDiffColorFilter

static CIColorKernel *normalizedDiffColorKernel = nil;

- (id)init
{
    if (normalizedDiffColorKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"normalizedDiffColor"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        
        
        //NSMutableArray *messageLog = [NSMutableArray array];
        //NSArray *kernels = [[CIColorKernel class] performSelector:@selector(kernelsWithString:messageLog:) withObject:code withObject:messageLog];
        //if ( messageLog.count > 0) //NSLog(@"Error: %@", messageLog.description);
        
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        normalizedDiffColorKernel = kernels[0];
        
        
        
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputImage"        : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputAverageImage" : @{kCIAttributeType: kCIAttributeTypeImage}
             };
}

- (CIImage *)outputImage
{
    //CGRect dod = self.inputImage.extent;
    CGRect dod = self.inputAverageImage.extent;
    
    return [normalizedDiffColorKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                                      self.inputAverageImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSNormalizedDiffColorFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Normalized Diff Color Filter",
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
