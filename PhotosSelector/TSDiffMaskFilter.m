//
//  TSDiffMaskFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSDiffMaskFilter.h"

@implementation TSDiffMaskFilter

static CIColorKernel *diffMaskKernel = nil;

- (id)init
{
    if (diffMaskKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"diffMask"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        
        
        //NSMutableArray *messageLog = [NSMutableArray array];
        //NSArray *kernels = [[CIColorKernel class] performSelector:@selector(kernelsWithString:messageLog:) withObject:code withObject:messageLog];
        //if ( messageLog.count > 0) //NSLog(@"Error: %@", messageLog.description);

        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        diffMaskKernel = kernels[0];
        
        
        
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
    
    return [diffMaskKernel applyWithExtent:dod arguments:@[self.inputImage,
                                                           self.inputAverageImage,
                                                           self.inputThreshold]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSDiffMaskFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Diff Mask Filter",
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
