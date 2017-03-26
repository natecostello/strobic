//
//  TFSTutorial.h
//  PhotosSelectorPodEx
//
//  Created by Nathaniel Costello on 3/25/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface TFSTutorial : NSObject

typedef void(^tutorialCompletionHandler)(void);

typedef NS_ENUM(NSUInteger, tooltipArrowDirection){
    tooltipArrowDirectionUp,
    tooltipArrowDirectionRight,
    tooltipArrowDirectionDown,
    tooltipArrowDirectionLeft
};

- (instancetype)init;

- (void)doTutorial:(NSMutableArray *)tooltipTextArray tooltipTargetArray:(NSMutableArray *)tooltipTargetArray
 tooltipArrowArray:(NSMutableArray *)tooltipArrowArray
tooltipPresentingView:(UIView *)tooltipPresentingView;
@end
