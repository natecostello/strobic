//
//  TFSDemoLoader.h
//  cqwnc
//
//  Created by Nathaniel Costello on 2/12/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <Foundation/Foundation.h>
@import Photos;

@interface TFSDemoLoader : NSObject

typedef void(^completionHandler)(Boolean);

+ (void)createDemoAlbum:(completionHandler)completionBlock;
+ (void)createAlbum;
+ (PHAssetCollection *)retrieveDemoCollection;
@end
