//
//  TSCompositeImageFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSCompositeImageFilter.h"

@implementation TSCompositeImageFilter

static CIColorKernel *compositeImageKernel = nil;

- (id)init
{
    if (compositeImageKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"compositeImage"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        compositeImageKernel = kernels[0];
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputCompositeForeground" : @{kCIAttributeType: kCIAttributeTypeImage},
             @"inputCompositeBackground" : @{kCIAttributeType: kCIAttributeTypeImage}
             };
}

- (CIImage *)outputImage
{
    CGRect dod = self.inputCompositeBackground.extent;
    
    return [compositeImageKernel applyWithExtent:dod arguments:@[self.inputCompositeForeground,
                                                                 self.inputCompositeBackground]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSCompositeImageFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Composite Image Filter",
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
