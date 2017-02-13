//
//  TFSStateTracker.m
//  cqwnc
//
//  Created by Nathaniel Costello on 2/12/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSStateTracker.h"

@implementation TFSStateTracker


+ (instancetype)stateTracker
{
    static TFSStateTracker *tracker;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        tracker = [[self alloc] initPrivate];
    });
    
    return tracker;
}

- (instancetype)init
{
    [NSException raise:@"Singleton" format:@"Use +[TFSStateTracker stateTracker]"];
    return nil;
}

- (instancetype)initPrivate
{
    self = [super init];
    
    if (self)
    {
        _demoHasBeenInstalled = [self restoreDemoHasBeenInstalled];
        if (_demoHasBeenInstalled)
        {
            NSLog(@"initializing TFSStateTracker.demoHasBeenInstalled from archive");
            NSLog(@"self.demoHasBeenInstalled = %hhu", self.demoHasBeenInstalled);
        }
        
        if (!_demoHasBeenInstalled)
        {
            NSLog(@"initializing TFSStateTracker.demoHasBeenInstalled fresh");
            _demoHasBeenInstalled = NO;
        }
        
        _userNotifiedOfDownload = [self restoreUserNotifiedOfDownload];
        if (_userNotifiedOfDownload)
        {
            NSLog(@"initializing TFSStateTracker.userNotifiedOfDownload from archive");
            NSLog(@"self.userNotifiedOfDownload = %hhu", self.userNotifiedOfDownload);
        }
        
        if (!_userNotifiedOfDownload)
        {
            NSLog(@"initializing TFSStateTracker.userNotifiedOfDownload fresh");
            _userNotifiedOfDownload = NO;
        }
    }
    return self;
}

- (Boolean)restoreDemoHasBeenInstalled
{
    return YES;
}

- (Boolean)restoreUserNotifiedOfDownload
{
    return YES;
}

@end

