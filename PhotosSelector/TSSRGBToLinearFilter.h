//
//  TSSRGBToLinearFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/24/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSSRGBToLinearFilter : CIFilter

@property (nonatomic) CIImage *inputImage;

@end
