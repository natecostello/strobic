//
//  TSOverlapFilter.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TSOverlapFilter.h"
#import "TSAndMaskFilter.h"
#import <CoreImage/CoreImage.h>

@implementation TSOverlapFilter

- (id)init
{
    return [super init];
}

+ (NSDictionary *)customAttributes
{
    return @{
             @"firstMask"        : @{kCIAttributeType: kCIAttributeTypeImage},
             @"secondMask"       : @{kCIAttributeType: kCIAttributeTypeImage}};
}

- (CIImage *)outputImage
{
    CIFilter *andFilter = [CIFilter filterWithName:@"TSMAndMaskFilter"];
    CIFilter *areaAverageFilter = [CIFilter filterWithName:@"CIAreaAverage"];
    
    [andFilter setValue:self.firstMask forKey:@"firstMask"];
    [andFilter setValue:self.secondMask forKey:@"secondMask"];
    
    [areaAverageFilter setValue:[andFilter valueForKey:kCIOutputImageKey] forKey:kCIInputImageKey];
    
    CIVector *extent = [[CIVector alloc] initWithCGRect:self.firstMask.extent];
    
    [areaAverageFilter setValue:extent forKey:kCIInputExtentKey];
    
    return [areaAverageFilter valueForKey:kCIOutputImageKey];
}

+ (void)initialize
{
    [CIFilter registerFilterName: @"TSOverlapFilter"
                     constructor: self
                 classAttributes:
     @{kCIAttributeFilterDisplayName : @"Overlap Mask Filter",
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
