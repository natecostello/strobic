//
//  TSCompositeForegroundFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSCompositeForegroundFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputImageMask;
@property (nonatomic) CIImage *inputCompositeForeground;
@property (nonatomic) NSNumber *inputOpacity;

@end
