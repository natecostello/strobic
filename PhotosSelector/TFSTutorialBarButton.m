//
//  TFSTutorialBarButton.m
//  cqwnc
//
//  Created by Nathaniel Costello on 3/26/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSTutorialBarButton.h"

@implementation TFSTutorialBarButton

-(id)initWithCoder:(NSCoder *)coder {
    if (self = [super initWithCoder:coder]) {
        self.contentMode = UIViewContentModeRedraw;
    }
    
    return self;
}

-(id)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.contentMode = UIViewContentModeRedraw;
    }
    
    return self;
}

- (void)drawRect:(CGRect)rect
{
    //total hack
    self.adjustsImageWhenHighlighted = YES;
    
    if (self.state != UIControlStateHighlighted)
    {
        //// Color Declarations
        //UIColor* background = [UIColor colorWithRed: 0 green: 0 blue: 0 alpha: 1];
        UIColor *background = self.tintColor;
        
        //// Color Declarations
        UIColor* color = background;
        
        
        //// Subframes
        CGRect frame = rect;
        CGRect group = CGRectMake(CGRectGetMinX(frame) + 6, CGRectGetMinY(frame) + 6, CGRectGetWidth(frame) - 12, CGRectGetHeight(frame) - 12);
        
        
        
        //// Group
        {
            //// Oval 2 Drawing
            UIBezierPath* oval2Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.00000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.00000 + 0.5), floor(CGRectGetWidth(group) * 1.00000 + 0.5) - floor(CGRectGetWidth(group) * 0.00000 + 0.5), floor(CGRectGetHeight(group) * 1.00000) - floor(CGRectGetHeight(group) * 0.00000 + 0.5) + 0.5)];
            [color setStroke];
            oval2Path.lineWidth = 1;
            [oval2Path stroke];
            
            
            //// top Drawing
            UIBezierPath* topPath = [UIBezierPath bezierPath];
            [topPath moveToPoint: CGPointMake(CGRectGetMinX(group) + 0.48534 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.15208 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.28290 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.28990 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.32811 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.15208 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.28290 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.28990 * CGRectGetHeight(group))];
            [topPath addLineToPoint: CGPointMake(CGRectGetMinX(group) + 0.37163 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.34370 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.42830 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.26628 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.37163 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.34370 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.39037 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.29387 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.56785 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.27415 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.46075 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.24266 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.53049 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.22691 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.50005 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.44543 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.61193 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.32990 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.55716 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.37412 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.43716 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.67566 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.44012 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.52013 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.43716 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.67566 * CGRectGetHeight(group))];
            [topPath addLineToPoint: CGPointMake(CGRectGetMinX(group) + 0.56099 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.67566 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.62646 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.46269 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.56099 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.67566 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.56948 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.52965 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.71721 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.30559 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.66438 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.41815 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.71721 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.37840 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.48534 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.15208 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.71721 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.23277 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.64256 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.15208 * CGRectGetHeight(group))];
            [topPath closePath];
            topPath.miterLimit = 4;
            
            [color setFill];
            [topPath fill];
            
            
            //// bottom Drawing
            UIBezierPath* bottomPath = [UIBezierPath bezierPathWithRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.44450 + 0.49) + 0.01, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.74482 - 0.19) + 0.69, floor(CGRectGetWidth(group) * 0.55561 + 0.49) - floor(CGRectGetWidth(group) * 0.44450 + 0.49), floor(CGRectGetHeight(group) * 0.86463 - 0.19) - floor(CGRectGetHeight(group) * 0.74482 - 0.19))];
            [color setFill];
            [bottomPath fill];
        }

    } else {
        
        //// Color Declarations
        //UIColor* background = [UIColor colorWithRed: 0 green: 0 blue: 0 alpha: 1];
        UIColor *background = self.tintColor;
        background = [background colorWithAlphaComponent:0.17];
        
        UIColor* color = background;
        
        
        //// Subframes
        CGRect frame = rect;
        CGRect group = CGRectMake(CGRectGetMinX(frame) + 6, CGRectGetMinY(frame) + 6, CGRectGetWidth(frame) - 12, CGRectGetHeight(frame) - 12);
        
        
        //// Group
        {
            //// Oval 2 Drawing
            UIBezierPath* oval2Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.00000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.00000 + 0.5), floor(CGRectGetWidth(group) * 1.00000 + 0.5) - floor(CGRectGetWidth(group) * 0.00000 + 0.5), floor(CGRectGetHeight(group) * 1.00000) - floor(CGRectGetHeight(group) * 0.00000 + 0.5) + 0.5)];
            [color setStroke];
            oval2Path.lineWidth = 1;
            [oval2Path stroke];
            
            
            //// top Drawing
            UIBezierPath* topPath = [UIBezierPath bezierPath];
            [topPath moveToPoint: CGPointMake(CGRectGetMinX(group) + 0.48534 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.15208 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.28290 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.28990 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.32811 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.15208 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.28290 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.28990 * CGRectGetHeight(group))];
            [topPath addLineToPoint: CGPointMake(CGRectGetMinX(group) + 0.37163 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.34370 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.42830 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.26628 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.37163 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.34370 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.39037 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.29387 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.56785 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.27415 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.46075 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.24266 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.53049 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.22691 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.50005 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.44543 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.61193 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.32990 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.55716 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.37412 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.43716 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.67566 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.44012 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.52013 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.43716 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.67566 * CGRectGetHeight(group))];
            [topPath addLineToPoint: CGPointMake(CGRectGetMinX(group) + 0.56099 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.67566 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.62646 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.46269 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.56099 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.67566 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.56948 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.52965 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.71721 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.30559 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.66438 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.41815 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.71721 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.37840 * CGRectGetHeight(group))];
            [topPath addCurveToPoint: CGPointMake(CGRectGetMinX(group) + 0.48534 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.15208 * CGRectGetHeight(group)) controlPoint1: CGPointMake(CGRectGetMinX(group) + 0.71721 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.23277 * CGRectGetHeight(group)) controlPoint2: CGPointMake(CGRectGetMinX(group) + 0.64256 * CGRectGetWidth(group), CGRectGetMinY(group) + 0.15208 * CGRectGetHeight(group))];
            [topPath closePath];
            topPath.miterLimit = 4;
            
            [color setFill];
            [topPath fill];
            
            
            //// bottom Drawing
            UIBezierPath* bottomPath = [UIBezierPath bezierPathWithRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.44450 + 0.49) + 0.01, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.74482 - 0.19) + 0.69, floor(CGRectGetWidth(group) * 0.55561 + 0.49) - floor(CGRectGetWidth(group) * 0.44450 + 0.49), floor(CGRectGetHeight(group) * 0.86463 - 0.19) - floor(CGRectGetHeight(group) * 0.74482 - 0.19))];
            [color setFill];
            [bottomPath fill];
        }
    }
}

-(void)setEnabled:(BOOL)enabled {
    [super setEnabled:enabled];
    [self setNeedsDisplay];
}

-(void)setHighlighted:(BOOL)value {
    [super setHighlighted:value];
    [self setNeedsDisplay];
}

-(void)setSelected:(BOOL)value {
    [super setSelected:value];
    [self setNeedsDisplay];
}

@end
