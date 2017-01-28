//
//  TSMakeColorFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/26/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSMakeColorFilter : CIFilter

@property (nonatomic) NSNumber *inputRed;
@property (nonatomic) NSNumber *inputGreen;
@property (nonatomic) NSNumber *inputBlue;
@property (nonatomic) NSNumber *inputAlpha;

@end
