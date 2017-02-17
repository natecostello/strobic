//
//  TFSStateTracker.m
//  cqwnc
//
//  Created by Nathaniel Costello on 2/12/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSStateTracker.h"

@implementation TFSStateTracker

static int demoHasBeenInstalledIndex = 0;
static int userNotifiedOfDownladIndex = 1;
static int demoAlbumLocalIdentifierIndex = 2;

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
        NSArray *state = [self restoreState];
        
        if (state)
        {
            NSLog(@"initializing TFSStateTracker from archive");
            _demoHasBeenInstalled = [state[demoHasBeenInstalledIndex] boolValue];
            _userNotifiedOfDownload = [state[userNotifiedOfDownladIndex] boolValue];
            _demoAlbumLocalIdentifier = state[demoHasBeenInstalledIndex];
            
            NSLog(@"self.demoHasBeenInstalled = %hhu", self.demoHasBeenInstalled);
            NSLog(@"self.userNotifiedOfDownload = %hhu", self.userNotifiedOfDownload);
            NSLog(@"self.demoAlbumLocalIdentifier = %@", self.demoAlbumLocalIdentifier);
            
        } else {
            NSLog(@"initializing TFSStateTracker fresh");
            _demoHasBeenInstalled = NO;
            _userNotifiedOfDownload = NO;
            _demoAlbumLocalIdentifier = nil;
        }
    }
    return self;
}


#pragma mark - Archiving

- (NSArray *)restoreState
{
    NSLog(@"TFSStateTracker restoreState called");
    NSString *path = [self stateTrackerStateArchivePath];
    
    NSArray *state = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
    NSLog(@"TFSStateTracker restoreState: unarchived state NSArray = %@", state);
    
    // Not sure if this is really necessary.  I think it defaults to nil of it can't pull anything from NSKeyedUnarchiver
    if (!state)
    {
        return nil;
    }
    else
    {
        return state;
    }
}

- (BOOL)saveState
{
    NSLog(@"TFSStateTracker saveState called");
    NSLog(@"self.demoHasBeenInstalled = %hhu", self.demoHasBeenInstalled);
    NSLog(@"self.userNotifiedOfDownload = %hhu", self.userNotifiedOfDownload);
    NSLog(@"self.demoAlbumLocalIdentifier = %@", self.demoAlbumLocalIdentifier);
    
    NSArray *state = @[[NSNumber numberWithBool:self.demoHasBeenInstalled], [NSNumber numberWithBool:self.userNotifiedOfDownload], self.demoAlbumLocalIdentifier];
    
    NSString *path = [self stateTrackerStateArchivePath];
    
    //Returns YES on success
    return [NSKeyedArchiver archiveRootObject:state toFile:path];
    return true;
}

- (NSString *)stateTrackerStateArchivePath
{
    NSArray *documentDirectories = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    
    NSString *documentDirectory = [documentDirectories firstObject];
    
    return [documentDirectory stringByAppendingPathComponent:@"stateTrackerState.archive"];
}

@end

