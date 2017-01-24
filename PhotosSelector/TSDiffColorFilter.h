//
//  TSDiffColorFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/23/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSDiffColorFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAverageImage;
@property (nonatomic) NSNumber *inputThreshold;

@end
