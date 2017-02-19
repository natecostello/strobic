//
//  TFSAuthorizationViewController.m
//  cqwnc
//
//  Created by Nathaniel Costello on 2/18/17.
//  Copyright © 2017 TunaFishSandwich. All rights reserved.
//

#import "TFSAuthorizationViewController.h"
#import "TFSStateTracker.h"
#import "TFSDemoLoader.h"


@import Photos;

@interface TFSAuthorizationViewController ()

@end

@implementation TFSAuthorizationViewController

- (instancetype)init
{
    self = [super init];
    
    if (self)
    {
        // setup for restoration
        self.restorationIdentifier = NSStringFromClass([self class]);
        self.restorationClass = [self class];
    }
    return self;
}

- (void)dealloc
{
    // Remove notifications
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(appplicationIsActive:)
                                                 name:UIApplicationDidBecomeActiveNotification
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(applicationEnteredForeground:)
                                                 name:UIApplicationWillEnterForegroundNotification
                                               object:nil];
}

- (void)viewWillAppear:(BOOL)animated
{
    //NSLog(@"%s", __PRETTY_FUNCTION__);
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    //NSLog(@"%s", __PRETTY_FUNCTION__);
    
    // Request access
    [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
        if (status == PHAuthorizationStatusAuthorized)
        {
            //Call setup demo if need be
            if ([TFSStateTracker stateTracker].demoHasBeenInstalled)
            {
                [self.presentingViewController dismissViewControllerAnimated:NO completion:^{}];
            } else {
                [self notifyUserOfDemoInstallation];
            }
        } else {
            [self requestAuthorizationWithRedirectionToSettings];
        }
    }];
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

#pragma mark - Notification Handling

- (void)appplicationIsActive:(NSNotification *)notification {
    //NSLog(@"%s", __PRETTY_FUNCTION__);
    //NSLog(@"Application Did Become Active");
}

- (void)applicationEnteredForeground:(NSNotification *)notification {
    //NSLog(@"%s", __PRETTY_FUNCTION__);
    //NSLog(@"Application Entered Foreground");
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status == PHAuthorizationStatusAuthorized)
    {
        //Try and notify user of demo installation
        //[self notifyUserOfDemoInstallation];
        
        [self.presentingViewController dismissViewControllerAnimated:NO completion:^{}];
        
    } else {
        [self requestAuthorizationWithRedirectionToSettings];
    }
    //if you have photo access then retire this view controller (un animated)
    //TODO: Delete if this notification is not needed (ie the applicationIsActive works)
}

#pragma mark - Photo's Authorization
- (void)requestAuthorizationWithRedirectionToSettings {
    //NSLog(@"%s", __PRETTY_FUNCTION__);
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status == PHAuthorizationStatusAuthorized)
    {
        //We have permission. Do whatever is needed
    }
    else
    {
        //No permission. Trying to normally request it
        [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
            if (status != PHAuthorizationStatusAuthorized)
            {
                //User don't give us permission. Showing alert with redirection to settings
                //Getting description string from info.plist file
                NSString *accessDescription = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"NSPhotoLibraryUsageDescription"];
                UIAlertController * alertController = [UIAlertController alertControllerWithTitle:accessDescription message:@"To grant access: Select 'Change Settings' and set Strobic access to Photos to 'On'" preferredStyle:UIAlertControllerStyleAlert];
                
                //NSLog(@"SettingsURL: %@", UIApplicationOpenSettingsURLString);
                UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"Change Settings" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]];
                }];
                [alertController addAction:settingsAction];
                
                [self presentViewController:alertController animated:YES completion:nil];
            }
        }];
    }
}

#pragma mark - Demo Notification
-(void)notifyUserOfDemoInstallation {
    //NSLog(@"%s", __PRETTY_FUNCTION__);
    
    //install demo album
    [TFSDemoLoader createAlbum];
    
    NSString *alertTitle = @"Strobic Demo Album";
    NSString *alertMessage = @"Strobic has installed a small album of photos suitable for generating action sequences.  These photos are intended to let you try the app immediately if you don't already have suitable photos or bursts.  The demo album can be deleted at any time using the Photos application.";
    
    UIAlertController * alertController = [UIAlertController alertControllerWithTitle:alertTitle message:alertMessage preferredStyle:UIAlertControllerStyleAlert];
    
    //NSLog(@"SettingsURL: %@", UIApplicationOpenSettingsURLString);
    UIAlertAction *dismissAction = [UIAlertAction actionWithTitle:@"Dismiss" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        //dismiss the authorization view controller
        [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
    }];
    
    [alertController addAction:dismissAction];
    
    [self presentViewController:alertController animated:YES completion:nil];
}

#pragma mark - ViewControllerRestoration methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    return [[self alloc] init];
}

@end
