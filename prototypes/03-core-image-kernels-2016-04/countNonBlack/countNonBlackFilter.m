//
//  countNonBlackFilter.m
//  countNonBlack
//
//  Created by Nathaniel Costello on 4/16/16.
//  Copyright © 2016 TunafishSandwich. All rights reserved.
//

#import "countNonBlackFilter.h"
#import <Foundation/Foundation.h>
#import <ApplicationServices/ApplicationServices.h>

@implementation countNonBlackFilter

static CIKernel *_countNonBlackFilterKernel = nil;

- (instancetype)init
{
    if(!_countNonBlackFilterKernel) {
		NSBundle    *bundle = [NSBundle bundleForClass:NSClassFromString(@"countNonBlackFilter")];
		NSStringEncoding encoding = NSUTF8StringEncoding;
		NSError     *error = nil;
		NSString    *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"countNonBlackFilterKernel" ofType:@"cikernel"] encoding:encoding error:&error];
		NSArray     *kernels = [CIKernel kernelsWithString:code];

		_countNonBlackFilterKernel = kernels[0];
    }
    return [super init];
}

// called when setting up for fragment program and also calls fragment program
- (CIImage *)outputImage
{
    CISampler *src;
    CISampler *mult;
    
    if (multTable)
    {
        mult = [CISampler samplerWithImage:multTable];
    } else {
        //mult = [CISampler samplerWithImage:[CIImage emptyImage]];
        mult = [CISampler samplerWithImage:[CIImage imageWithColor:[CIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1.0]]];
    }
    
    // Create a sampler from the input image because a kernel routine takes
    // a sampler, not an image, as input
    src = [CISampler samplerWithImage:inputImage];
    // Use the apply: method on the CIFilter object
    return [self apply:_countNonBlackFilterKernel, src, mult, nil];
}

@end
