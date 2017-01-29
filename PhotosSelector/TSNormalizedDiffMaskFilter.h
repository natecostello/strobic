//
//  TSNormalizedDiffMask.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/27/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSNormalizedDiffMaskFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAverageImage;
@property (nonatomic) NSNumber *inputThreshold;

@end
