//
//  TSMaxDifferenceTranFilter.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/20/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSMaxDifferenceTranFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAverageImage;
@property (nonatomic) CIImage *inputDifferenceImage;
@property (nonatomic) NSNumber *inputThreshold;
@property (nonatomic) NSNumber *inputOpacity;

@end

