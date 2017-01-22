//
//  TFSSelectionIndicatorView.m
//  cqwnc
//
//  Created by Nathaniel Costello on 1/21/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSSelectionIndicatorView.h"

@interface TFSSelectionIndicatorView ()

@end

@implementation TFSSelectionIndicatorView


// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    [self drawSelectIndicatorWithFrame:rect];
}


- (void)drawSelectIndicatorWithFrame: (CGRect)frame
{
    
    UIColor *ringColor;
    UIColor *centerColor;
    UIColor *outerRingColor;
    
    //// Color Declarations
    if (!self.isSelected)
    {
        ringColor = [UIColor blackColor];
        centerColor = [UIColor clearColor];
        outerRingColor = [UIColor whiteColor];
    } else {
        ringColor = [UIColor whiteColor];
        centerColor = [UIColor blackColor];
        outerRingColor = [UIColor blackColor];
    }
    
    //// Subframes
    CGRect group = CGRectMake(CGRectGetMinX(frame) + 2, CGRectGetMinY(frame) + 2, CGRectGetWidth(frame) - 4, CGRectGetHeight(frame) - 4);
    
    
    //// Group
    {
        //// center Drawing
        UIBezierPath* centerPath = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.00000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.00000 + 0.5), floor(CGRectGetWidth(group) * 1.00000 + 0.5) - floor(CGRectGetWidth(group) * 0.00000 + 0.5), floor(CGRectGetHeight(group) * 1.00000 + 0.5) - floor(CGRectGetHeight(group) * 0.00000 + 0.5))];
        [centerColor setFill];
        [centerPath fill];
        
        
        //// outerRing Drawing
        UIBezierPath* outerRingPath = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.00000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.00000 + 0.5), floor(CGRectGetWidth(group) * 1.00000 + 0.5) - floor(CGRectGetWidth(group) * 0.00000 + 0.5), floor(CGRectGetHeight(group) * 1.00000 + 0.5) - floor(CGRectGetHeight(group) * 0.00000 + 0.5))];
        [outerRingColor setStroke];
        outerRingPath.lineWidth = 1;
        [outerRingPath stroke];
        
        
        //// ring Drawing
        UIBezierPath* ringPath = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.08000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.08000 + 0.5), floor(CGRectGetWidth(group) * 0.92000 + 0.5) - floor(CGRectGetWidth(group) * 0.08000 + 0.5), floor(CGRectGetHeight(group) * 0.92000 + 0.5) - floor(CGRectGetHeight(group) * 0.08000 + 0.5))];
        [ringColor setStroke];
        ringPath.lineWidth = 3;
        [ringPath stroke];
    }
}
@end
