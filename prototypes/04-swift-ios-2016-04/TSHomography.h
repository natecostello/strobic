//
//  TSHomography.h
//  SwiftStitch
//
//  Created by Nathaniel Costello on 4/24/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface TSHomography : NSObject

@property (nonatomic) NSNumber *m00;
@property (nonatomic) NSNumber *m01;
@property (nonatomic) NSNumber *m02;
@property (nonatomic) NSNumber *m10;
@property (nonatomic) NSNumber *m11;
@property (nonatomic) NSNumber *m12;
@property (nonatomic) NSNumber *m20;
@property (nonatomic) NSNumber *m21;
@property (nonatomic) NSNumber *m22;

@end
