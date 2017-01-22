//
//  TSCompositeImageFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSCompositeImageFilter : CIFilter

@property (nonatomic) CIImage *inputCompositeForeground;
@property (nonatomic) CIImage *inputCompositeBackground;

@end
