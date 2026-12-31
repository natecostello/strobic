//
//  InvertColorFilter.m
//  InvertColor
//
//  Created by Nathaniel Costello on 4/16/16.
//  Copyright © 2016 TunafishSandwich. All rights reserved.
//

#import "InvertColorFilter.h"
#import <Foundation/Foundation.h>
#import <ApplicationServices/ApplicationServices.h>

@implementation InvertColorFilter

static CIKernel *_InvertColorFilterKernel = nil;

- (instancetype)init
{
    if(!_InvertColorFilterKernel) {
		NSBundle    *bundle = [NSBundle bundleForClass:NSClassFromString(@"InvertColorFilter")];
		NSStringEncoding encoding = NSUTF8StringEncoding;
		NSError     *error = nil;
		NSString    *code = [NSString stringWithContentsOfFile:[bundle pathForResource:@"InvertColorFilterKernel" ofType:@"cikernel"] encoding:encoding error:&error];
		NSArray     *kernels = [CIKernel kernelsWithString:code];

		_InvertColorFilterKernel = kernels[0];
    }
    return [super init];
}



// called when setting up for fragment program and also calls fragment program
- (CIImage *)outputImage
{
    CISampler *src;
    // Create a sampler from the input image because a kernel routine takes
    // a sampler, not an image, as input
    src = [CISampler samplerWithImage:inputImage];
    // Use the apply: method on the CIFilter object
    return [self apply:_InvertColorFilterKernel, src, nil];
}

@end
