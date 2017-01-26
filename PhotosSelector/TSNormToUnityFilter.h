//
//  TSNormToUnityFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/25/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSNormToUnityFilter : CIFilter

@property (nonatomic) CIImage *inputImage;

@end
