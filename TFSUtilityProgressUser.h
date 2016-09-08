//
//  TFSUtilityProgressUser.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/31/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol TFSUtilityProgressUser <NSObject>

- (void)displayResolutionProgressAt: (float)percentComplete;
- (void)fullResolutionProgressAt: (float)percentComplete;
- (void)displayResolutionImageComplete;
- (void)fullResolutionImageComplete;

@end
