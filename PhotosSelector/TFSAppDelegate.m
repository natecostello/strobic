//
//  AppDelegate.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/18/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSAppDelegate.h"
#import "TFSPhotoSourceViewController.h"
#import "TFSPhotoStore.h"
#import "TFSUtility.h"
#import "TFSStateTracker.h"
#import <Fabric/Fabric.h>
#import <Crashlytics/Crashlytics.h>

@interface TFSAppDelegate ()

@end

@implementation TFSAppDelegate

 - (BOOL)application:(UIApplication *)application willFinishLaunchingWithOptions:(NSDictionary *)launchOptions
 {
    //NSLog(@"TFSAppDelegate willFinishLaunchingWithOptions called");
     self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
     self.window.backgroundColor = [UIColor whiteColor];
     
     //Initialize our singletons
     [TFSPhotoStore photoStore];
     [TFSUtility utility];
     
     return YES;
 }
 

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
   //NSLog(@"TFSAppDelegate didFinishLaunchingWithOptions called");
    [Fabric with:@[[Crashlytics class]]];
    // If state restoration did not occur, set up VC hierarchy
    if (!self.window.rootViewController)
    {
        TFSPhotoSourceViewController *photoSourceViewController = [[TFSPhotoSourceViewController alloc] init];
        photoSourceViewController.title = @"Albums";
        
        // Create an instance of a UINavigationController
        UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:photoSourceViewController];
        
        // Set the tint color of the navigation bar
        navController.navigationBar.tintColor = [UIColor darkTextColor];
        navController.toolbar.tintColor = [UIColor darkTextColor];
        
        //Persistance: Give the navigation controller a restoration identifier
        navController.restorationIdentifier = NSStringFromClass([navController class]);
        
        // Set the navController delegate
        //navController.delegate = photoSourceViewController;
        
        // Place the navigation controller's view in the the window hierarchy
        self.window.rootViewController = navController;
    }
    
    //Initialize our singletons
    //[TFSPhotoStore photoStore];
    //[TFSUtility utility];
    
    
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
   //NSLog(@"TFSAppDelegate applicationWillResignActive called");
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
   //NSLog(@"TFSAppDelegate applicationDidEnterBackground called");
    
    
    BOOL success = [[TFSPhotoStore photoStore] saveAssets];
    if (success) {
       //NSLog(@"Saved all of the photoStore things");
    }
    else
    {
       //NSLog(@"Failed to save photoStore");
    }
    success = [[TFSUtility utility] saveUtilityParameters];
    if (success) {
       //NSLog(@"Saved all of the utility things");
        
    }
    else
    {
       //NSLog(@"Failed to save utility");
    }
    
    success = [[TFSStateTracker stateTracker] saveState];
    if (success) {
       //NSLog(@"Saved state");
    }
    else
    {
       //NSLog(@"Failed to save state");
    }
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
   //NSLog(@"TFSAppDelegate applicationWillEnterForeground called");
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
   //NSLog(@"TFSAppDelegate applicationDidBecomeActive called");
}

- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
   //NSLog(@"TFSAppDelegate applicationWillTerminate called");
}

- (BOOL)application:(UIApplication *)application shouldSaveApplicationState:(NSCoder *)coder
{
   //NSLog(@"TFSAppDelegate shouldSaveApplicationState called");
    return YES;
}

- (BOOL)application:(UIApplication *)application shouldRestoreApplicationState:(NSCoder *)coder
{
   //NSLog(@"TFSAppDelegate shouldRestoreApplicationState called");
    return YES;
}

#pragma mark - Persistance related method
- (UIViewController *)application:(UIApplication *)application viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
   //NSLog(@"TFSAppDelegate viewControllerWithRestorationIdentifierPath called");
    
    // Create a new navigation controller
    UINavigationController *vc = [[UINavigationController alloc] init];
    vc.navigationBar.tintColor = [UIColor darkTextColor];
    vc.toolbar.tintColor = [UIColor darkTextColor];
    // The last object in the path array is the restoration itentifier
    // for this view controller
    vc.restorationIdentifier = [identifierComponents lastObject];
    
    // We only have one navigation controller so this is the root VC
    self.window.rootViewController = vc;
    
    return vc;
}
@end
