//
//  countNonBlackFilter.h
//  countNonBlack
//
//  Created by Nathaniel Costello on 4/16/16.
//  Copyright © 2016 TunafishSandwich. All rights reserved.
//

#import <QuartzCore/QuartzCore.h>

@interface countNonBlackFilter : CIFilter {
    CIImage      *inputImage;
    CIImage      *multTable;
}

@end
