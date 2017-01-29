//
//  TSFilteredNormalizedMinDiffFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/28/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSFilteredNormalizedMinDiffFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAverageImage;
@property (nonatomic) CIImage *inputDifferenceImage;
@property (nonatomic) CIImage *inputFilteredImage;
@property (nonatomic) CIImage *inputFilteredAverageImage;

@end
