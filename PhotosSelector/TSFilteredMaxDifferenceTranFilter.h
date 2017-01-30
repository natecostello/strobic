//
//  TSFilteredMaxDifferenceTranFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/29/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSFilteredMaxDifferenceTranFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAverageImage;
@property (nonatomic) CIImage *inputDifferenceImage;
@property (nonatomic) NSNumber *inputThreshold;
@property (nonatomic) NSNumber *inputOpacity;
@property (nonatomic) CIImage *inputFilteredImage;
@property (nonatomic) CIImage *inputFilteredAverageImage;
@property (nonatomic) CIImage *inputFilteredDifferenceImage;

@end
