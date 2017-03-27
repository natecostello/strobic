//
//  TFSTutorial.m
//  PhotosSelectorPodEx
//
//  Created by Nathaniel Costello on 3/25/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSTutorial.h"
#import "JDFTooltips.h"


@interface TFSTutorial ()

@property (nonatomic, strong) NSMutableArray *tooltipTextArray;
@property (nonatomic, strong) NSMutableArray *tooltipTargetArray;
@property (nonatomic, strong) NSMutableArray *tooltipArrowArray;
@property (nonatomic, strong) UIView *tooltipPresentingView;
@property (nonatomic, strong) JDFSequentialTooltipManager *tooltipManager;

@end

@implementation TFSTutorial

- (instancetype)init
{
    self = [super init];
    return self;
}

- (void)doTutorial:(NSMutableArray *)tooltipTextArray tooltipTargetArray:(NSMutableArray *)tooltipTargetArray
 tooltipArrowArray:(NSMutableArray *)tooltipArrowArray tooltipPresentingView:(UIView *)tooltipPresentingView
{
    // set properties
    self.tooltipTextArray = tooltipTextArray;
    self.tooltipTargetArray = tooltipTargetArray;
    self.tooltipArrowArray = tooltipArrowArray;
    self.tooltipManager = [[JDFSequentialTooltipManager alloc] initWithHostView:tooltipPresentingView];
    
    // setup sequentialtooltipmanager
    [self.tooltipManager setShowsBackdropView:YES];
    
    for (int i = 0; i < [self.tooltipTargetArray count]; i++)
    {
        UIView *targetView;
        UIBarButtonItem *targetBarButtonItem;
        Boolean targetIsView = NO;
        Boolean targetIsBarButtonItem = NO;
        //CGFloat width = 200.0f;
        CGFloat width = tooltipPresentingView.frame.size.width * 0.75f;
        
        if ([[self.tooltipTargetArray objectAtIndex:i] isKindOfClass:[UIBarButtonItem class]])
        {
           //NSLog(@"TooltipTarget is a barButtonItem");
            targetBarButtonItem = [self.tooltipTargetArray objectAtIndex:i];
            targetIsView = NO;
            targetIsBarButtonItem = YES;
        }
        
        if ([[self.tooltipTargetArray objectAtIndex:i] isKindOfClass:[UIView class]])
        {
           //NSLog(@"TooltipTarget is a view");
            targetView = [self.tooltipTargetArray objectAtIndex:i];
            targetIsView = YES;
            targetIsBarButtonItem = NO;
        }
        
        if (targetIsView && !targetIsBarButtonItem)
        {
            // target is a view
            [self.tooltipManager addTooltipWithTargetView:targetView
                                                 hostView:tooltipPresentingView
                                              tooltipText:[self.tooltipTextArray objectAtIndex:i]
                                           arrowDirection:[[tooltipArrowArray objectAtIndex:i] unsignedIntegerValue]
                                                    width:width];
        }
        
        if (!targetIsView && targetIsBarButtonItem)
        {
            // target is a barbuttonitem
            [self.tooltipManager addTooltipWithTargetBarButtonItem:targetBarButtonItem
                                                          hostView:tooltipPresentingView
                                                       tooltipText:[self.tooltipTextArray objectAtIndex:i]
                                                    arrowDirection:[[tooltipArrowArray objectAtIndex:i] unsignedIntegerValue]
                                                             width:width];
        }
    }
    
    // Set tooltip look and feel
    [self.tooltipManager setBackgroundColourForAllTooltips:[UIColor blackColor]];
    [self.tooltipManager setTextColourForAllTooltips:[UIColor whiteColor]];
    [self.tooltipManager setFontForAllTooltips:[UIFont systemFontOfSize:20.0]];
    
   //NSLog(@"tooltips: %@",[self.tooltipManager tooltips]);
    [self.tooltipManager showNextTooltip];
}

@end
