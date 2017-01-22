//
//  TSAndMaskFilter.h
//  cqwnc
//
//  Created by Nathaniel Costello on 1/22/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSAndMaskFilter : CIFilter

@property (nonatomic) CIImage *firstMask;
@property (nonatomic) CIImage *secondMask;

@end
