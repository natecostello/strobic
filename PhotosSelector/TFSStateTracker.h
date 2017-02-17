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
@property (nonatomic) NSString *demoAlbumLocalIdentifier;

+ (instancetype)stateTracker;

- (BOOL)saveState; //archiving function

@end
