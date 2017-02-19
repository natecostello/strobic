//
//  TSMakeColorFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/26/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSMakeColorFilter.h"

@implementation TSMakeColorFilter

static CIColorKernel *makeColorKernel = nil;

- (id)init
{
    if (makeColorKernel == nil)
    {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSString *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"makeColor"
                                                                             ofType:@"cikernel"]
                                               usedEncoding:NULL
                                                      error:NULL];
        
        
        //NSMutableArray *messageLog = [NSMutableArray array];
        //NSArray *kernels = [[CIColorKernel class] performSelector:@selector(kernelsWithString:messageLog:) withObject:code withObject:messageLog];
        //if ( messageLog.count > 0) //NSLog(@"Error: %@", messageLog.description);
        
        NSArray *kernels = [CIColorKernel kernelsWithString:code];
        makeColorKernel = kernels[0];
        
        
        
    }
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"inputRed" : @{
                     kCIAttributeType    : kCIAttributeTypeScalar,
                     kCIAttributeMin     : @0.0,
                     kCIAttributeMax     : @1.0,
                     kCIAttributeDefault : @0.1
                     },
             @"inputGreen" : @{
                     kCIAttributeType    : kCIAttributeTypeScalar,
                     kCIAttributeMin     : @0.0,
                     kCIAttributeMax     : @1.0,
                     kCIAttributeDefault : @0.1
                     },
             @"inputBlue" : @{
                     kCIAttributeType    : kCIAttributeTypeScalar,
                     kCIAttributeMin     : @0.0,
                     kCIAttributeMax     : @1.0,
                     kCIAttributeDefault : @0.1
                     },
             @"inputAlpha" : @{
                     kCIAttributeType    : kCIAttributeTypeScalar,
                     kCIAttributeMin     : @0.0,
                     kCIAttributeMax     : @1.0,
                     kCIAttributeDefault : @1.0
                     }
             
             };
}

- (CIImage *)outputImage
{
    //CGRect dod = self.inputImage.extent;
    CGRect dod = CGRectMake(0, 0, 200, 200);
    
    return [makeColorKernel applyWithExtent:dod arguments:@[self.inputRed,
                                                            self.inputGreen,
                                                            self.inputBlue,
                                                            self.inputAlpha]];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSMakeColorFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Make Color Filter",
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
