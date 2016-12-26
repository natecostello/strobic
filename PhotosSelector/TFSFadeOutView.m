//
//  TFSFadeOutView.m
//  TFSCustomView
//
//  Created by Nathaniel Costello on 12/25/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSFadeOutView.h"

@implementation TFSFadeOutView


- (void)drawRect:(CGRect)rect {
    // Drawing code
    //// Color Declarations
    UIColor *color = self.tintColor;
    UIColor* color2 = [color colorWithAlphaComponent: 0.75];
    UIColor* color3 = [color colorWithAlphaComponent: 0.5];
    UIColor* color4 = [color colorWithAlphaComponent: 0.25];
    
    //// Oval Drawing
    UIBezierPath* ovalPath = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(61, 6, 20, 20)];
    [color4 setFill];
    [ovalPath fill];
    
    
    //// Oval 2 Drawing
    UIBezierPath* oval2Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(41, 6, 20, 20)];
    [color3 setFill];
    [oval2Path fill];
    
    
    //// Oval 3 Drawing
    UIBezierPath* oval3Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(21, 6, 20, 20)];
    [color2 setFill];
    [oval3Path fill];
    
    
    //// Oval 4 Drawing
    UIBezierPath* oval4Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(1, 6, 20, 20)];
    [color setFill];
    [oval4Path fill];
}


@end
