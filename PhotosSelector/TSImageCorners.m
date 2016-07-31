//
//  TSImageCorners.m
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/5/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import "TSImageCorners.h"

@implementation TSImageCorners

- (NSString *)description
{
    return [NSString stringWithFormat:
            @"TSImageCorners:\n"\
            "TopLeft is %@\n"\
            "TopRight is %@\n"\
            "BottomLeft is %@\n"\
            "BottomRight is %@\n",
            self.topLeft,
            self.topRight,
            self.bottomLeft,
            self.bottomRight];
}

@end
