//
//  TSTranslationMatrix.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 4/27/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSTranslationMatrix.h"

@implementation TSTranslationMatrix

- (NSString *)description
{
    return [NSString stringWithFormat:
            @"TSTranslationMatrix:\n"\
            "m00 is %5.20f\n"\
            "m01 is %5.20f\n"\
            "m02 is %5.20f\n"\
            "m10 is %5.20f\n"\
            "m11 is %5.20f\n"\
            "m12 is %5.20f\n"\
            "m20 is %5.20f\n"\
            "m21 is %5.20f\n"\
            "m22 is %5.20f\n",
            [self.m00 doubleValue],
            [self.m01 doubleValue],
            [self.m02 doubleValue],
            [self.m10 doubleValue],
            [self.m11 doubleValue],
            [self.m12 doubleValue],
            [self.m20 doubleValue],
            [self.m21 doubleValue],
            [self.m22 doubleValue]];
}
@end
