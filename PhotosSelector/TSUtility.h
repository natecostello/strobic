//
//  TSUtility.h
//  SwiftStitch
//
//  Created by Nathaniel Costello on 4/23/16.
//  Copyright © 2016 ellipsis.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <CoreImage/CoreImage.h>
#import "TSSize.h"
#import "TSTranslationMatrix.h"
#import "TSImageCorners.h"

typedef enum {
    TSStateBegin,
    TSStateKeyImageAdded,
    TSStateImagesAdded,
    TSStatePreprocessingComplete,
    TSStateHomographiesComplete,
    TSStateCanvassingComplete,
    TSStateImageAverageComplete,
    TSStateImageDiffComplete,
    TSStateEnd
} TSState;

@interface TSUtility : NSObject

@property (nonatomic) TSState state;
@property (nonatomic) NSMutableArray *imagePaths;
@property (nonatomic) NSMutableArray *imageIndeces;
@property (nonatomic) NSString *keyImagePath;
@property (nonatomic) NSNumber *keyImageIndex;

// Experimental
@property (nonatomic) UIImage *keyImage;
@property (nonatomic) NSMutableArray *images;
@property (nonatomic) TSSize *keyImageSize;
@property (nonatomic) NSMutableArray *imagesSize;
@property (nonatomic) UIImage *ppKeyImage;
@property (nonatomic) NSMutableArray *ppImages;
@property (nonatomic) NSNumber *scaleFactor;
@property (nonatomic) NSMutableArray *homographies;
@property (nonatomic) TSSize *canvasSize;
@property (nonatomic) NSNumber *xOffset;
@property (nonatomic) NSNumber *yOffset;
@property (nonatomic) TSTranslationMatrix *transMatrix;
//@property (nonatomic) UIImage *keyImageCanvas;
//@property (nonatomic) NSMutableArray *imagesCanvas;
@property (nonatomic) CIImage *keyImageCanvasCI;
@property (nonatomic) NSMutableArray *imagesCanvasCI;
@property (nonatomic) CIImage *averageImageMuliplierCI;
@property (nonatomic) CIImage *averageImageCI;
@property (nonatomic) CIImage *maxDifferenceCI;


// CoreImage Experimental
@property (nonatomic) CIImage *keyImageCI;
@property (nonatomic) NSMutableArray *imagesCI;
@property (nonatomic) TSImageCorners *keyImageCorners;
@property (nonatomic) NSMutableArray *imagesCorners;
@property (nonatomic) NSMutableArray *warpedCorners;
@property (nonatomic) NSMutableArray *imagesWarpedCI;

//Testing
@property (nonatomic) UIImage *testImage;

- (void)setUpFileSystem;
- (void)addKeyImage:(UIImage *)keyImage withImageIndex:(int)keyImageIndex;
- (void)addImage:(UIImage *)image withImageIndex:(int)imageIndex;
- (void)setState:(TSState)state;

// Expiremental
- (void)addKeyUIImage:(UIImage *)keyImage;
- (void)addUIImage:(UIImage *)image;
- (void)preprocessImages;
- (void)computeHomographies;

- (void)computeCanvasSizeAndOffset;
- (void)computeTranslationMatrix;
- (void)canvasKeyImage;
- (void)canvasImages;
- (void)averageAllImages;
- (void)computeMaxDifferenceImage;

// CoreImage Experimental
- (void)addKeyCIImage:(CIImage *)keyImage;
- (void)addCIImage:(CIImage *)image;
- (void)computeWarpedCorners;
- (void)warpImages;

@end
