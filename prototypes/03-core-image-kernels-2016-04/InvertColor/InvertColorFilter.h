//
//  InvertColorFilter.h
//  InvertColor
//
//  Created by Nathaniel Costello on 4/16/16.
//  Copyright © 2016 TunafishSandwich. All rights reserved.
//

#import <QuartzCore/QuartzCore.h>

@interface InvertColorFilter : CIFilter {
    CIImage      *inputImage;
}

@end
