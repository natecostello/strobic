//
//  TFSStateTracker.h
//  cqwnc
//
//  Created by Nathaniel Costello on 2/12/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface TFSStateTracker : NSObject

@property (nonatomic) Boolean demoHasBeenInstalled;
@property (nonatomic) Boolean userNotifiedOfDownload;
@property (nonatomic, copy) NSString *demoAlbumLocalID;
@property (nonatomic, copy) NSArray *demoAssetLocalIDs;
@property (nonatomic) Boolean inTutorialMode;
@property (nonatomic) Boolean photoSelectVCTutorialNotComplete;
@property (nonatomic) Boolean displayVCTutorialNotComplete;
@property (nonatomic) Boolean stampingVCTutorialNotComplete;
@property (nonatomic, copy) NSArray *demoImageFileNames;
@property (nonatomic) NSMutableDictionary *demoImageLocalIDsByFileName;
@property (nonatomic, copy) NSDictionary *timeByFileName;

+ (instancetype)stateTracker;

- (BOOL)saveState; //archiving function

@end
