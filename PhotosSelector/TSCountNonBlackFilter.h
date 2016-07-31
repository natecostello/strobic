//
//  TSCountNonBlackFilter.h
//  SwiftStitch
//
//  Created by Nathaniel Costello on 4/29/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSCountNonBlackFilter : CIFilter
//{
//    CIImage *inputImage;
//    CIImage *accumulatedMultipliers;
//}

//@property (retain, nonatomic) CIImage *inputImage;
//@property (retain, nonatomic) CIImage *accumulatedMultipliers;
@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAccumulatedMultipliers;
@end
