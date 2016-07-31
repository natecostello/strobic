//
//  TSMaxDifferenceFilter.h
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/1/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSMaxDifferenceFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAverageImage;
@property (nonatomic) CIImage *inputDifferenceImage;
@property (nonatomic) NSNumber *inputThreshold;
@end
