//
//  TSImageCorners.h
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/5/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import <CoreImage/CoreImage.h>
#import "stamping.hpp"

@interface TSImageCorners : NSObject <NSCoding>

@property (nonatomic) CIVector *topLeft;
@property (nonatomic) CIVector *topRight;
@property (nonatomic) CIVector *bottomLeft;
@property (nonatomic) CIVector *bottomRight;

+ (TSImageCorners *)unscaleCorners:(TSImageCorners *)scaledCorners scaleFactor:(NSNumber *)scaleFactor;
+ (TSImageCorners *)scaleCorners:(TSImageCorners *)unscaledCorners scaleFactor:(NSNumber *)scaleFactor;
+ (CGRect)boundingRect:(TSImageCorners *)corners;
+ (TSImageCorners *)rect2Corners:(CGRect)rect;
+ (TSImageCorners *)struct2Corners:(CVQuad)corners;
+ (CVQuad)corners2Struct:(TSImageCorners *)corners;

@end
