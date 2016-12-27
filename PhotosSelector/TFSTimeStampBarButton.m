//
//  TFSTimeStampBarButton.m
//  TFSCustomView
//
//  Created by Nathaniel Costello on 12/26/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSTimeStampBarButton.h"

@implementation TFSTimeStampBarButton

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
        
        UIColor* sc0_color = [background colorWithAlphaComponent: 1];
        UIColor* sc3_color = [background colorWithAlphaComponent: 0.5];
        UIColor* sc2_color = [background colorWithAlphaComponent: 0.67];
        UIColor* sc1_color = [background colorWithAlphaComponent: 0.83];
        UIColor* sc4_color = [background colorWithAlphaComponent: 0.33];
        UIColor* sc5_color = [background colorWithAlphaComponent: 0.17];
        
        
        //// Subframes
        CGRect frame = rect;
        CGRect group = CGRectMake(CGRectGetMinX(frame) + 6, CGRectGetMinY(frame) + 6, CGRectGetWidth(frame) - 12, CGRectGetHeight(frame) - 12);
        
        
        //// Group
        {
            //// Group 5
            {
                //// sc5 Drawing
                UIBezierPath* sc5Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.39815 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.03472 + 0.25) + 0.25, floor(CGRectGetWidth(group) * 0.60185 + 0.5) - floor(CGRectGetWidth(group) * 0.39815 + 0.5), floor(CGRectGetHeight(group) * 0.23843 + 0.25) - floor(CGRectGetHeight(group) * 0.03472 + 0.25))];
                [sc5_color setFill];
                [sc5Path fill];
            }
            
            
            //// Group 4
            {
                //// sc4 Drawing
                UIBezierPath* sc4Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.58796) + 0.5, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.07870) + 0.5, floor(CGRectGetWidth(group) * 0.79167) - floor(CGRectGetWidth(group) * 0.58796), floor(CGRectGetHeight(group) * 0.28241) - floor(CGRectGetHeight(group) * 0.07870))];
                [sc4_color setFill];
                [sc4Path fill];
            }
            
            
            //// Group 3
            {
                //// sc3 Drawing
                UIBezierPath* sc3Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.71759) + 0.5, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.22105 + 0.37) + 0.13, floor(CGRectGetWidth(group) * 0.92130) - floor(CGRectGetWidth(group) * 0.71759), floor(CGRectGetHeight(group) * 0.42476 + 0.37) - floor(CGRectGetHeight(group) * 0.22105 + 0.37))];
                [sc3_color setFill];
                [sc3Path fill];
            }
            
            
            //// Group 2
            {
                //// sc2 Drawing
                UIBezierPath* sc2Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.75926 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.40278) + 0.5, floor(CGRectGetWidth(group) * 0.96296 + 0.5) - floor(CGRectGetWidth(group) * 0.75926 + 0.5), floor(CGRectGetHeight(group) * 0.60648) - floor(CGRectGetHeight(group) * 0.40278))];
                [sc2_color setFill];
                [sc2Path fill];
            }
            
            
            //// Group 1
            {
                //// sc1 Drawing
                UIBezierPath* sc1Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.71759) + 0.5, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.57790 - 0.09) + 0.59, floor(CGRectGetWidth(group) * 0.92130) - floor(CGRectGetWidth(group) * 0.71759), floor(CGRectGetHeight(group) * 0.78160 - 0.09) - floor(CGRectGetHeight(group) * 0.57790 - 0.09))];
                [sc1_color setFill];
                [sc1Path fill];
            }
            
            
            //// Group 0
            {
                //// sc0 Drawing
                UIBezierPath* sc0Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.58796) + 0.5, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.71866 + 0.12) + 0.38, floor(CGRectGetWidth(group) * 0.79167) - floor(CGRectGetWidth(group) * 0.58796), floor(CGRectGetHeight(group) * 0.92237 + 0.12) - floor(CGRectGetHeight(group) * 0.71866 + 0.12))];
                [sc0_color setFill];
                [sc0Path fill];
            }
            
            
            //// Oval 2 Drawing
            UIBezierPath* oval2Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.00000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.00000 + 0.5), floor(CGRectGetWidth(group) * 1.00000 + 0.5) - floor(CGRectGetWidth(group) * 0.00000 + 0.5), floor(CGRectGetHeight(group) * 1.00000 + 0.5) - floor(CGRectGetHeight(group) * 0.00000 + 0.5))];
            [background setStroke];
            oval2Path.lineWidth = 1;
            [oval2Path stroke];
        }
    } else {
        
        //// Color Declarations
        //UIColor* background = [UIColor colorWithRed: 0 green: 0 blue: 0 alpha: 1];
        UIColor *background = self.tintColor;
        
        UIColor* sc0_color = [background colorWithAlphaComponent: 0.17];
        UIColor* sc3_color = [background colorWithAlphaComponent: 0.17];
        UIColor* sc2_color = [background colorWithAlphaComponent: 0.17];
        UIColor* sc1_color = [background colorWithAlphaComponent: 0.17];
        UIColor* sc4_color = [background colorWithAlphaComponent: 0.17];
        UIColor* sc5_color = [background colorWithAlphaComponent: 0.17];
        
        background = [background colorWithAlphaComponent:0.17];
        
        //// Subframes
        CGRect frame = rect;
        CGRect group = CGRectMake(CGRectGetMinX(frame) + 6, CGRectGetMinY(frame) + 6, CGRectGetWidth(frame) - 12, CGRectGetHeight(frame) - 12);
        
        
        //// Group
        {
            //// Group 5
            {
                //// sc5 Drawing
                UIBezierPath* sc5Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.39815 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.03472 + 0.25) + 0.25, floor(CGRectGetWidth(group) * 0.60185 + 0.5) - floor(CGRectGetWidth(group) * 0.39815 + 0.5), floor(CGRectGetHeight(group) * 0.23843 + 0.25) - floor(CGRectGetHeight(group) * 0.03472 + 0.25))];
                [sc5_color setFill];
                [sc5Path fill];
            }
            
            
            //// Group 4
            {
                //// sc4 Drawing
                UIBezierPath* sc4Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.58796) + 0.5, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.07870) + 0.5, floor(CGRectGetWidth(group) * 0.79167) - floor(CGRectGetWidth(group) * 0.58796), floor(CGRectGetHeight(group) * 0.28241) - floor(CGRectGetHeight(group) * 0.07870))];
                [sc4_color setFill];
                [sc4Path fill];
            }
            
            
            //// Group 3
            {
                //// sc3 Drawing
                UIBezierPath* sc3Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.71759) + 0.5, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.22105 + 0.37) + 0.13, floor(CGRectGetWidth(group) * 0.92130) - floor(CGRectGetWidth(group) * 0.71759), floor(CGRectGetHeight(group) * 0.42476 + 0.37) - floor(CGRectGetHeight(group) * 0.22105 + 0.37))];
                [sc3_color setFill];
                [sc3Path fill];
            }
            
            
            //// Group 2
            {
                //// sc2 Drawing
                UIBezierPath* sc2Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.75926 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.40278) + 0.5, floor(CGRectGetWidth(group) * 0.96296 + 0.5) - floor(CGRectGetWidth(group) * 0.75926 + 0.5), floor(CGRectGetHeight(group) * 0.60648) - floor(CGRectGetHeight(group) * 0.40278))];
                [sc2_color setFill];
                [sc2Path fill];
            }
            
            
            //// Group 1
            {
                //// sc1 Drawing
                UIBezierPath* sc1Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.71759) + 0.5, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.57790 - 0.09) + 0.59, floor(CGRectGetWidth(group) * 0.92130) - floor(CGRectGetWidth(group) * 0.71759), floor(CGRectGetHeight(group) * 0.78160 - 0.09) - floor(CGRectGetHeight(group) * 0.57790 - 0.09))];
                [sc1_color setFill];
                [sc1Path fill];
            }
            
            
            //// Group 0
            {
                //// sc0 Drawing
                UIBezierPath* sc0Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.58796) + 0.5, CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.71866 + 0.12) + 0.38, floor(CGRectGetWidth(group) * 0.79167) - floor(CGRectGetWidth(group) * 0.58796), floor(CGRectGetHeight(group) * 0.92237 + 0.12) - floor(CGRectGetHeight(group) * 0.71866 + 0.12))];
                [sc0_color setFill];
                [sc0Path fill];
            }
            
            
            //// Oval 2 Drawing
            UIBezierPath* oval2Path = [UIBezierPath bezierPathWithOvalInRect: CGRectMake(CGRectGetMinX(group) + floor(CGRectGetWidth(group) * 0.00000 + 0.5), CGRectGetMinY(group) + floor(CGRectGetHeight(group) * 0.00000 + 0.5), floor(CGRectGetWidth(group) * 1.00000 + 0.5) - floor(CGRectGetWidth(group) * 0.00000 + 0.5), floor(CGRectGetHeight(group) * 1.00000 + 0.5) - floor(CGRectGetHeight(group) * 0.00000 + 0.5))];
            [background setStroke];
            oval2Path.lineWidth = 1;
            [oval2Path stroke];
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
