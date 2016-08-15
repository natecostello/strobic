//
//  TSImageCorners.h
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/5/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSImageCorners : NSObject

@property (nonatomic) CIVector *topLeft;
@property (nonatomic) CIVector *topRight;
@property (nonatomic) CIVector *bottomLeft;
@property (nonatomic) CIVector *bottomRight;

+ (TSImageCorners *)unscaleCorners:(TSImageCorners *)scaledCorners scaleFactor:(NSNumber *)scaleFactor;
+ (TSImageCorners *)scaleCorners:(TSImageCorners *)unscaledCorners scaleFactor:(NSNumber *)scaleFactor;
+ (CGRect)boundingRect:(TSImageCorners *)corners;

@end
