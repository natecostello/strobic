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

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

- (void)drawSelectIndicatorWithFrame: (CGRect)frame
{
    
    UIColor *ringColor;
    UIColor *centerColor;
    
    //// Color Declarations
    if (!self.isSelected)
    {
        ringColor = [UIColor blackColor];
        centerColor = [UIColor whiteColor];
    } else {
        ringColor = [UIColor whiteColor];
        centerColor = [UIColor blackColor];
    }
    
    //// Subframes
    CGRect group = CGRectMake(CGRectGetMinX(frame) + 2, CGRectGetMinY(frame) + 2, CGRectGetWidth(frame) - 4, CGRectGetHeight(frame) - 4);
    
    
    //// Group
    {
        //// ring Drawing
        UIBezierPath* ringPath = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.00000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.00000 + 0.5), floor(CGRectGetWidth(group) * 1.00000 + 0.5) - floor(CGRectGetWidth(group) * 0.00000 + 0.5), floor(CGRectGetHeight(group) * 1.00000 + 0.5) - floor(CGRectGetHeight(group) * 0.00000 + 0.5))];
        [ringColor setFill];
        [ringPath fill];
        
        
        //// center Drawing
        UIBezierPath* centerPath = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.20000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.20000 + 0.5), floor(CGRectGetWidth(group) * 0.80000 + 0.5) - floor(CGRectGetWidth(group) * 0.20000 + 0.5), floor(CGRectGetHeight(group) * 0.80000 + 0.5) - floor(CGRectGetHeight(group) * 0.20000 + 0.5))];
        [centerColor setFill];
        [centerPath fill];
    }
}
@end
