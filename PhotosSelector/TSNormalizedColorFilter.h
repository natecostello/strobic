//
//  TSNormalizedColorFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/28/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSNormalizedColorFilter : CIFilter

@property (nonatomic) CIImage *inputImage;

@end
