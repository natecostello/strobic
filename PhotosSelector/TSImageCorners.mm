//
//  TSImageCorners.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/5/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSImageCorners.h"
#import <opencv2/opencv.hpp>
#import "stamping.hpp"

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

+ (TSImageCorners *)rect2Corners:(CGRect)rect
{
    TSImageCorners *corners = [[TSImageCorners alloc] init];
    corners.bottomLeft = [CIVector vectorWithCGPoint:rect.origin];
    corners.bottomRight = [CIVector vectorWithX:rect.origin.x + rect.size.width Y:rect.origin.y];
    corners.topLeft = [CIVector vectorWithX:rect.origin.x Y:rect.origin.y + rect.size.height];
    corners.topRight = [CIVector vectorWithX:rect.origin.x + rect.size.width
                                           Y:rect.origin.y + rect.size.height];
    
    return corners;
}

+ (TSImageCorners *)struct2Corners:(CVQuad)corners
{
    TSImageCorners *cs = [[TSImageCorners alloc] init];
    cs.bottomLeft = [CIVector vectorWithX:corners.bottomLeft.x Y:corners.bottomLeft.y];
    cs.bottomRight = [CIVector vectorWithX:corners.bottomRight.x Y:corners.bottomRight.y];
    cs.topLeft = [CIVector vectorWithX:corners.topLeft.x Y:corners.topLeft.y];
    cs.topRight = [CIVector vectorWithX:corners.topRight.x Y:corners.topRight.y];
    return cs;
}

+ (CVQuad)corners2Struct:(TSImageCorners *)corners
{
    CVQuad cs;
    cs.bottomLeft = cv::Point2d(corners.bottomLeft.X, corners.bottomLeft.Y);
    cs.bottomRight = cv::Point2d(corners.bottomRight.X, corners.bottomRight.Y);
    cs.topLeft = cv::Point2d(corners.topLeft.X, corners.topLeft.Y);
    cs.topRight = cv::Point2d(corners.topRight.X, corners.topRight.Y);
    return cs;
}

#pragma mark - NSCoding methods

- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeObject:self.topLeft forKey:@"topLeft"];
    [aCoder encodeObject:self.topRight forKey:@"topRight"];
    [aCoder encodeObject:self.bottomLeft forKey:@"bottomLeft"];
    [aCoder encodeObject:self.bottomRight forKey:@"bottomRight"];
}

- (instancetype)initWithCoder:(NSCoder *)aDecoder
{
    self = [super init];
    if (self)
    {
        _topLeft = [aDecoder decodeObjectForKey:@"topLeft"];
        _topRight = [aDecoder decodeObjectForKey:@"topRight"];
        _bottomLeft = [aDecoder decodeObjectForKey:@"bottomLeft"];
        _bottomRight = [aDecoder decodeObjectForKey:@"bottomRight"];
    }
    return self;
}

@end
