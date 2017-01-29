//
//  TSNormalizedMinDiffFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/27/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSNormalizedMinDiffFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAverageImage;
@property (nonatomic) CIImage *inputDifferenceImage;

@end
