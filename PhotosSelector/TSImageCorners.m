//
//  TSImageCorners.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/5/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSImageCorners.h"

@implementation TSImageCorners

+ (TSImageCorners *)unscaleCorners:(TSImageCorners *)scaledCorners scaleFactor:(NSNumber *)scaleFactor
{
    TSImageCorners *unscaledCorners = [[TSImageCorners alloc] init];
    unscaledCorners.bottomLeft = [CIVector vectorWithX:scaledCorners.bottomLeft.X/[scaleFactor doubleValue]
                                                     Y:scaledCorners.bottomLeft.Y/[scaleFactor doubleValue]];
    unscaledCorners.bottomRight = [CIVector vectorWithX:scaledCorners.bottomRight.X/[scaleFactor doubleValue]
                                                     Y:scaledCorners.bottomRight.Y/[scaleFactor doubleValue]];
    unscaledCorners.topLeft = [CIVector vectorWithX:scaledCorners.topLeft.X/[scaleFactor doubleValue]
                                                  Y:scaledCorners.topLeft.Y/[scaleFactor doubleValue]];
    unscaledCorners.topRight = [CIVector vectorWithX:scaledCorners.topRight.X/[scaleFactor doubleValue]
                                                  Y:scaledCorners.topRight.Y/[scaleFactor doubleValue]];
    
    return unscaledCorners;
}

+ (TSImageCorners *)scaleCorners:(TSImageCorners *)unscaledCorners scaleFactor:(NSNumber *)scaleFactor
{
    TSImageCorners *scaledCorners = [[TSImageCorners alloc] init];
    scaledCorners.bottomLeft = [CIVector vectorWithX:unscaledCorners.bottomLeft.X*[scaleFactor doubleValue]
                                                   Y:unscaledCorners.bottomLeft.Y*[scaleFactor doubleValue]];
    scaledCorners.bottomRight = [CIVector vectorWithX:unscaledCorners.bottomRight.X*[scaleFactor doubleValue]
                                                    Y:unscaledCorners.bottomRight.Y*[scaleFactor doubleValue]];
    scaledCorners.topLeft = [CIVector vectorWithX:unscaledCorners.topLeft.X*[scaleFactor doubleValue]
                                                Y:unscaledCorners.topLeft.Y*[scaleFactor doubleValue]];
    scaledCorners.topRight = [CIVector vectorWithX:unscaledCorners.topRight.X*[scaleFactor doubleValue]
                                                 Y:unscaledCorners.topRight.Y*[scaleFactor doubleValue]];
    
    return scaledCorners;
}

+ (CGRect)boundingRect:(TSImageCorners *)corners
{
    CGFloat minX;
    CGFloat minY;
    CGFloat maxY;
    CGFloat maxX;
    
    minX = corners.bottomLeft.X;
    minY = corners.bottomLeft.Y;
    maxX = corners.bottomLeft.X;
    maxY = corners.bottomLeft.Y;
    
    minX = MIN(minX, corners.bottomRight.X);
    minY = MIN(minY, corners.bottomRight.Y);
    maxX = MAX(maxX, corners.bottomRight.X);
    maxY = MAX(maxY, corners.bottomRight.Y);
    
    minX = MIN(minX, corners.topLeft.X);
    minY = MIN(minY, corners.topLeft.Y);
    maxX = MAX(maxX, corners.topLeft.X);
    maxY = MAX(maxY, corners.topLeft.Y);
    
    minX = MIN(minX, corners.topRight.X);
    minY = MIN(minY, corners.topRight.Y);
    maxX = MAX(maxX, corners.topRight.X);
    maxY = MAX(maxY, corners.topRight.Y);
    
    CGFloat width = maxX - minX;
    CGFloat height = maxY - minY;
    
    return CGRectMake(minX, minY, width, height);
}

- (NSString *)description
{
    return [NSString stringWithFormat:
            @"TSImageCorners:\n"\
            "TopLeft is %@\n"\
            "TopRight is %@\n"\
            "BottomLeft is %@\n"\
            "BottomRight is %@\n",
            self.topLeft,
            self.topRight,
            self.bottomLeft,
            self.bottomRight];
}

@end
