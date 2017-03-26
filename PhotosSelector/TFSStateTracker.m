//
//  TFSStateTracker.m
//  cqwnc
//
//  Created by Nathaniel Costello on 2/12/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSStateTracker.h"

@implementation TFSStateTracker

//TODO: make this an enum perhaps?
static int demoHasBeenInstalledIndex = 0; //TODO: remove no longer used
static int userNotifiedOfDownloadIndex = 1;
static int demoImageLocalIDsByFileNameIndex = 2;
static int demoAssetLocalIDsIndex = 3;
static int inTutorialModeIndex = 4;
static int isFirstRunIndex = 5;
static int photoSelectVCTutorialNotCompleteIndex = 6;
static int displayVCTutorialNotCompleteIndex = 7;
static int stampingVCTutorialNotCompleteIndex = 8;

static int stateCount = 9;  // must always reflect the count of a properly populated state array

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
        _demoImageFileNames =  @[@"0.jpg",
                                 @"1.jpg",
                                 @"2.jpg",
                                 @"3.jpg",
                                 @"4.jpg",
                                 @"5.jpg",
                                 @"6.jpg",
                                 @"7.jpg",
                                 @"8.jpg",
                                 @"9.jpg",
                                 @"10.jpg",
                                 @"11.jpg",
                                 @"12.jpg",
                                 @"13.jpg",
                                 @"14.jpg",
                                 @"15.jpg",
                                 @"16.jpg",
                                 @"17.jpg"];
        
        _timeByFileName = @{@"0.jpg" : [NSNumber numberWithInteger:0],
                            @"1.jpg" : [NSNumber numberWithInteger:1],
                            @"2.jpg" : [NSNumber numberWithInteger:2],
                            @"3.jpg" : [NSNumber numberWithInteger:3],
                            @"4.jpg" : [NSNumber numberWithInteger:4],
                            @"5.jpg" : [NSNumber numberWithInteger:5],
                            @"6.jpg" : [NSNumber numberWithInteger:6],
                            @"7.jpg" : [NSNumber numberWithInteger:7],
                            @"8.jpg" : [NSNumber numberWithInteger:8],
                            @"9.jpg" : [NSNumber numberWithInteger:9],
                            @"10.jpg" : [NSNumber numberWithInteger:10],
                            @"11.jpg" : [NSNumber numberWithInteger:11],
                            @"12.jpg" : [NSNumber numberWithInteger:12],
                            @"13.jpg" : [NSNumber numberWithInteger:13],
                            @"14.jpg" : [NSNumber numberWithInteger:14],
                            @"15.jpg" : [NSNumber numberWithInteger:15],
                            @"16.jpg" : [NSNumber numberWithInteger:16],
                            @"17.jpg" : [NSNumber numberWithInteger:17]};
        
        NSArray *state = [self restoreState];
        
        if (state)
        {
           //NSLog(@"initializing TFSStateTracker from archive");
            _demoHasBeenInstalled = [state[demoHasBeenInstalledIndex] boolValue]; //TODO: remove no longer used
            _userNotifiedOfDownload = [state[userNotifiedOfDownloadIndex] boolValue];
            _demoImageLocalIDsByFileName = state[demoImageLocalIDsByFileNameIndex];
            _demoAssetLocalIDs = state[demoAssetLocalIDsIndex];
            _inTutorialMode = [state[inTutorialModeIndex] boolValue];
            _isFirstRun = [state[isFirstRunIndex] boolValue];
            _photoSelectVCTutorialNotComplete = [state[photoSelectVCTutorialNotCompleteIndex] boolValue];
            _displayVCTutorialNotComplete = [state[displayVCTutorialNotCompleteIndex] boolValue];
            _stampingVCTutorialNotComplete = [state[stampingVCTutorialNotCompleteIndex] boolValue];
            
            
           //NSLog(@"self.demoHasBeenInstalled = %hhu", self.demoHasBeenInstalled); //TODO: remove no longer used
           //NSLog(@"self.userNotifiedOfDownload = %hhu", self.userNotifiedOfDownload);
           //NSLog(@"self.demoImageLocalIDsByFileName = %@", self.demoImageLocalIDsByFileName);
           //NSLog(@"self.demoAssetLocalIDs = %@", self.demoAssetLocalIDs);
           //NSLog(@"self.inTutorialMode = %hhu", self.inTutorialMode);
           //NSLog(@"self.isFirstRun = %hhu", self.isFirstRun);
           //NSLog(@"self.photoSelectVCTutorialNotComplete = %hhu", self.photoSelectVCTutorialNotComplete);
           //NSLog(@"self.displayVCTutorialNotComplete = %hhu", self.displayVCTutorialNotComplete);
           //NSLog(@"self.stampingVCTutorialNotComplete = %hhu", self.stampingVCTutorialNotComplete);
            
            
        } else {
           //NSLog(@"initializing TFSStateTracker fresh");
            _demoHasBeenInstalled = NO; //TODO: remove no longer used
            _userNotifiedOfDownload = NO;
            _demoImageLocalIDsByFileName = [[NSMutableDictionary alloc] init];
            _demoAssetLocalIDs = [[NSMutableArray alloc] init];
            _inTutorialMode = NO;
            _isFirstRun = YES;
            _photoSelectVCTutorialNotComplete = YES;
            _displayVCTutorialNotComplete = YES;
            _stampingVCTutorialNotComplete = YES;
        }
    }
    return self;
}


#pragma mark - Archiving

- (NSArray *)restoreState
{
   //NSLog(@"TFSStateTracker restoreState called");
    NSString *path = [self stateTrackerStateArchivePath];
    
    NSArray *state = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
   //NSLog(@"TFSStateTracker restoreState: unarchived state NSArray = %@", state);
    
    // Not sure if this is really necessary.  I think it defaults to nil of it can't pull anything from NSKeyedUnarchiver
    if (!state)
    {
        return nil;
    }
    else
    {
        // This is needed if saved state variables change over updates to force a fresh state
        if ([state count] == stateCount)
        {
            return state;
        } else {
            return nil;
        }
    }
}

- (BOOL)saveState
{
   //NSLog(@"TFSStateTracker saveState called");
   //NSLog(@"self.demoHasBeenInstalled = %hhu", self.demoHasBeenInstalled); //TODO: remove no longer used
   //NSLog(@"self.userNotifiedOfDownload = %hhu", self.userNotifiedOfDownload);
    
    NSArray *state = @[[NSNumber numberWithBool:self.demoHasBeenInstalled],
                       [NSNumber numberWithBool:self.userNotifiedOfDownload],
                       self.demoImageLocalIDsByFileName,
                       self.demoAssetLocalIDs,
                       [NSNumber numberWithBool:self.inTutorialMode],
                       [NSNumber numberWithBool:self.isFirstRun],
                       [NSNumber numberWithBool:self.photoSelectVCTutorialNotComplete],
                       [NSNumber numberWithBool:self.displayVCTutorialNotComplete],
                       [NSNumber numberWithBool:self.stampingVCTutorialNotComplete]];
    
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

