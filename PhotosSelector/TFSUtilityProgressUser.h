//
//  TFSUtilityProgressUser.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/31/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol TFSUtilityProgressUser <NSObject>

- (void)progressAt: (float)progress;
- (void)displayResolutionImageComplete;
- (void)fullResolutionImageComplete;
- (void)outputResolutionImageComplete;
- (void)unrelatedImages;
- (void)downloadProgressAt: (float)progress;
- (void)downloadError: (NSError *)error;
- (void)processingError: (NSError *)error;
@end
