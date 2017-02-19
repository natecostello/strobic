//
//  TSDiffColorFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/23/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSDiffColorFilter.h"

@implementation TSDiffColorFilter

static CIColorKernel *diffColorKernel = nil;

- (id)init
{
    if (diffColorKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"diffColor"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        
        
        //NSMutableArray *messageLog = [NSMutableArray array];
        //NSArray *kernels = [[CIColorKernel class] performSelector:@selector(kernelsWithString:messageLog:) withObject:code withObject:messageLog];
        //if ( messageLog.count > 0) //NSLog(@"Error: %@", messageLog.description);
        
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        diffColorKernel = kernels[0];
        
        
        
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
    
    return [diffColorKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                            self.inputAverageImage]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSDiffColorFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Diff Color Filter",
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
