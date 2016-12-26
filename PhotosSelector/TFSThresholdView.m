//
//  TFSThresholdView.m
//  TFSCustomView
//
//  Created by Nathaniel Costello on 12/25/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSThresholdView.h"

@implementation TFSThresholdView

- (void)drawRect:(CGRect)rect {
    // Drawing code
    //// Color Declarations
    UIColor *color = self.tintColor;
    
    //// Oval Drawing
    UIBezierPath* ovalPath = [UIBezierPath bezierPath];
    [ovalPath moveToPoint: CGPointMake(71, 6)];
    [ovalPath addCurveToPoint: CGPointMake(81, 16) controlPoint1: CGPointMake(76.52, 6) controlPoint2: CGPointMake(81, 10.48)];
    [ovalPath addCurveToPoint: CGPointMake(71, 26) controlPoint1: CGPointMake(81, 21.52) controlPoint2: CGPointMake(76.52, 26)];
    [color setFill];
    [ovalPath fill];
    
    
    //// Oval 2 Drawing
    UIBezierPath* oval2Path = [UIBezierPath bezierPath];
    [oval2Path moveToPoint: CGPointMake(47.02, 6.82)];
    [oval2Path addCurveToPoint: CGPointMake(51, 6) controlPoint1: CGPointMake(48.24, 6.29) controlPoint2: CGPointMake(49.59, 6)];
    [oval2Path addCurveToPoint: CGPointMake(61, 16) controlPoint1: CGPointMake(56.52, 6) controlPoint2: CGPointMake(61, 10.48)];
    [oval2Path addCurveToPoint: CGPointMake(51, 26) controlPoint1: CGPointMake(61, 21.52) controlPoint2: CGPointMake(56.52, 26)];
    [oval2Path addCurveToPoint: CGPointMake(46.99, 25.17) controlPoint1: CGPointMake(49.58, 26) controlPoint2: CGPointMake(48.22, 25.7)];
    [color setFill];
    [oval2Path fill];
    
    
    //// Oval 3 Drawing
    UIBezierPath* oval3Path = [UIBezierPath bezierPath];
    [oval3Path moveToPoint: CGPointMake(24.01, 8.85)];
    [oval3Path addCurveToPoint: CGPointMake(31, 6) controlPoint1: CGPointMake(25.81, 7.09) controlPoint2: CGPointMake(28.28, 6)];
    [oval3Path addCurveToPoint: CGPointMake(41, 16) controlPoint1: CGPointMake(36.52, 6) controlPoint2: CGPointMake(41, 10.48)];
    [oval3Path addCurveToPoint: CGPointMake(31, 26) controlPoint1: CGPointMake(41, 21.52) controlPoint2: CGPointMake(36.52, 26)];
    [oval3Path addCurveToPoint: CGPointMake(23.94, 23.08) controlPoint1: CGPointMake(28.24, 26) controlPoint2: CGPointMake(25.75, 24.89)];
    [color setFill];
    [oval3Path fill];
    
    
    //// Oval 4 Drawing
    UIBezierPath* oval4Path = [UIBezierPath bezierPath];
    [oval4Path moveToPoint: CGPointMake(18.08, 8.94)];
    [oval4Path addCurveToPoint: CGPointMake(21, 16) controlPoint1: CGPointMake(19.88, 10.75) controlPoint2: CGPointMake(21, 13.24)];
    [oval4Path addCurveToPoint: CGPointMake(17.81, 23.32) controlPoint1: CGPointMake(21, 18.89) controlPoint2: CGPointMake(19.77, 21.5)];
    [oval4Path addCurveToPoint: CGPointMake(11, 26) controlPoint1: CGPointMake(16.02, 24.98) controlPoint2: CGPointMake(13.63, 26)];
    [oval4Path addCurveToPoint: CGPointMake(1, 16) controlPoint1: CGPointMake(5.48, 26) controlPoint2: CGPointMake(1, 21.52)];
    [oval4Path addCurveToPoint: CGPointMake(11, 6) controlPoint1: CGPointMake(1, 10.48) controlPoint2: CGPointMake(5.48, 6)];
    [oval4Path addCurveToPoint: CGPointMake(18.08, 8.94) controlPoint1: CGPointMake(13.77, 6) controlPoint2: CGPointMake(16.27, 7.12)];
    [oval4Path closePath];
    [color setFill];
    [oval4Path fill];
}


@end
