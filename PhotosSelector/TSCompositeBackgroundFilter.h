//
//  TSCompositeBackground.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSCompositeBackgroundFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputImageMaskInverted;
@property (nonatomic) CIImage *inputCompositeBackground;

@end
