//
//  TSAddImages.h
//  SwiftStitch
//
//  Created by Nathaniel Costello on 5/1/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import <CoreImage/CoreImage.h>

@interface TSAddImagesFilter : CIFilter

@property (nonatomic) CIImage *inputImage;
@property (nonatomic) CIImage *inputAdditiveImage;

@end
