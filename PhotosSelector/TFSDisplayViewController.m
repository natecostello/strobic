//
//  TFSDisplayViewController.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 12/4/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSDisplayViewController.h"
#import "TFSUtility.h"
#import "TFSUtilityProgressUser.h"
#import "TFSStampViewController.h"
#import "TFSStateTracker.h"
#import <MessageUI/MessageUI.h>
#import "TFSTutorial.h"


@interface TFSDisplayViewController () <UIScrollViewDelegate, TFSUtilityProgressUser, UINavigationControllerDelegate, MFMailComposeViewControllerDelegate>

@property (weak, nonatomic) IBOutlet UIProgressView *downloadProgressBar;
@property (weak, nonatomic) IBOutlet UIProgressView *progressBar;
@property (weak, nonatomic) IBOutlet UIImageView *stampImageView;
@property (weak, nonatomic) IBOutlet UIScrollView *stampScrollView;
@property (nonatomic) UIBarButtonItem *actionButton;
@property (nonatomic) UIBarButtonItem *emailButton;
@property Boolean userNotifiedOfDownload;

@property (nonatomic) CIContext *ciContext;

@property (nonatomic, strong) TFSTutorial *tutorial;

@end

@implementation TFSDisplayViewController


#pragma mark - ViewController

// This is the designated initializer
- (instancetype)init
{
   //NSLog(@"TFSDisplayViewController init called");
    self = [super initWithNibName:@"TFSDisplayViewController" bundle:nil];
    
    if (self)
    {
        // Persistance
        self.restorationIdentifier = NSStringFromClass([self class]);
        self.restorationClass = [self class];
        
        //Set up ciContext
        NSDictionary *options = @{};
        self.ciContext = [CIContext contextWithOptions:options];
        
        // Initialize Download Notification
        self.userNotifiedOfDownload = NO;
    }
    return self;
}


- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    NSAssert(NO, @"Initialize with -init");
    return nil;
}


- (void)viewDidLoad {
    [super viewDidLoad];
    
   //NSLog(@"TFSDisplayViewController viewDidLoad called");
    // Do any additional setup after loading the view from its nib.
    // Note: The assignments below had to happend in viewDidLoad to work
    self.progressBar.hidden = YES;
    self.downloadProgressBar.hidden = YES;
    self.stampScrollView.delegate = self;
    self.stampScrollView.maximumZoomScale = 10.0;
    self.stampScrollView.minimumZoomScale = 1;
    //inactivate the action button initially
    self.actionButton.enabled = NO;
    
    // Setup a gesture recognizer to hide/show toolbar and nav bar on taps
    UITapGestureRecognizer *tapRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(respondToTapGesture)];
    tapRecognizer.numberOfTapsRequired = 1;
    
    [self.view addGestureRecognizer:tapRecognizer];
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
   //NSLog(@"TFSDisplayViewController viewWillAppear called");
    
    // set self as progressUser to TFSUtility
    [TFSUtility utility].progressUser = self;
    
    // Create a new bar button item for editing
    // Previously had this in init (see TFSPSGCB).  Trying it here
    UINavigationItem *navItem = self.navigationItem;
    UIBarButtonItem *timeStampButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:self action:@selector(pushStampViewController)];
    navItem.rightBarButtonItem = timeStampButton;
    navItem.rightBarButtonItem.enabled = NO;
    
    self.automaticallyAdjustsScrollViewInsets = NO;
    
    // Set up lower toolbar
    UIBarButtonItem *flexSpacer = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    self.emailButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(emailDeveloper:)];
    self.actionButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAction target:self action:@selector(actionButtonPress:)];
    [self setToolbarItems:@[self.actionButton, flexSpacer, self.emailButton] animated:NO];
    
    
    // Start with nav and toolbar visible
    self.navigationController.navigationBar.hidden = NO;
    [self.navigationController setToolbarHidden:NO animated:NO]; //UnHide the navigation controller toolbar
    
    // Still want to reinforce this here for restoration purposes.
    self.navigationController.delegate = self;
    
    if ([TFSUtility utility].validDisplayResolutionImage && [TFSUtility utility].validOutputResolutionImage)
    {
       //NSLog(@"validDisplayResolutionImage found in TFSDisplayVC viewWillAppear");
        [self showImage];
        self.actionButton.enabled = YES;
        self.emailButton.enabled = YES;
        self.navigationItem.rightBarButtonItem.enabled = YES;
    } else {
       //NSLog(@"validDisplayResolutionImage NOT found in TFSDisplayVC viewWillAppear");
        self.actionButton.enabled = NO;
        self.emailButton.enabled = NO;
        self.navigationItem.rightBarButtonItem.enabled = NO;
        [self timeStamp];
    }
    
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
    // Keep this code last in view Did Appear
    if ([TFSStateTracker stateTracker].inTutorialMode && [TFSStateTracker stateTracker].displayVCTutorialNotComplete)
    {
        [self setupTooltipsForTutorial];
        [TFSStateTracker stateTracker].displayVCTutorialNotComplete = NO;
    }
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
   //NSLog(@"TFSDisplayViewController viewWillDisappear called");
    self.stampImageView.image = nil;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
   //NSLog(@"%s called", __PRETTY_FUNCTION__);
    return UIInterfaceOrientationMaskAllButUpsideDown;
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

#pragma mark - ScrollViewDelegate Methods
- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView
{
    return self.stampImageView;
}

#pragma mark - Stamping
- (void)timeStamp
{
   //NSLog(@"TFSDisplayViewController timeStamp called");
    // Clear images
    self.stampImageView.image = nil;
    
    self.progressBar.hidden = NO;
    [self.progressBar setProgress:0.0];
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        //TODO: Make highContrastRegistration default in TFSUtility
        [TFSUtility utility].highContrastRegistration = YES;
        [[TFSUtility utility] createOutputResolutionImage];
    });
}


- (void)showImage
{
   //NSLog(@"TFSDisplayViewController showImage called");
    @autoreleasepool {
        TFSUtility *utility = [TFSUtility utility];
        CIImage *ciImage = utility.displayResolutionImage;
        CGRect extent = ciImage.extent;
        CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
        UIImage *uiImage = [UIImage imageWithCGImage:cgImage];
        self.stampImageView.image = uiImage;
        uiImage = nil;
        CGImageRelease(cgImage);
        
        self.progressBar.hidden = YES;
    }
}

#pragma mark - Button Actions

- (IBAction)actionButtonPress:(id)sender
{
    @autoreleasepool {
        TFSUtility *utility = [TFSUtility utility];
        CIImage *ciImage = utility.outputResolutionImage;
        CGRect extent = ciImage.extent;
        CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
        UIImage *uiImage = [UIImage imageWithCGImage:cgImage];
        CGImageRelease(cgImage);
        UIActivityViewController *activityVC = [[UIActivityViewController alloc] initWithActivityItems:@[uiImage] applicationActivities:nil];
        [self.navigationController presentViewController:activityVC animated:YES completion:^{}];
        uiImage = nil;
    }
}

//TODO: Single this up in a single utility class
- (IBAction)emailDeveloper:(id)sender
{
    // Email Subject
    NSString *emailTitle = @"Strobic Feedback";
    // Email Content
    NSString *osVersion = [UIDevice currentDevice].systemVersion;
    NSString *deviceType = [[UIDevice currentDevice] model];
    
    NSString *messageBody = [NSString stringWithFormat:@"Running %@ on a %@.\n\n    ", osVersion, deviceType];
    // To address
    NSArray *toRecipents = [NSArray arrayWithObject:@"EMAIL_REMOVED"];
    
    MFMailComposeViewController *mc = [[MFMailComposeViewController alloc] init];
    mc.mailComposeDelegate = self;
    [mc setSubject:emailTitle];
    [mc setMessageBody:messageBody isHTML:NO];
    [mc setToRecipients:toRecipents];
    
    if (![MFMailComposeViewController canSendMail]) {
       //NSLog(@"Mail services are not available.");
        return;
    }
    // Present mail view controller on screen
    [self presentViewController:mc animated:YES completion:NULL];
}

- (void)pushStampViewController
{
   //NSLog(@"TFSDisplayViewController pushStampViewController called");
    // Push the (edit) stampViewController
    TFSStampViewController *stampVC = [[TFSStampViewController alloc] init];
    //[self.navigationController pushViewController:stampVC animated:YES];
    [self.navigationController presentViewController:stampVC animated:YES completion:^{}];
}


#pragma mark - TFSUtilityProgressUser

- (void)progressAt:(float)progress
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.progressBar setProgress:progress];
       //NSLog(@"Percent Complete: %f", progress);
    });
}

- (void)displayResolutionImageComplete
{
   //NSLog(@"TFSDisplayViewController displayResolutionImageComplete called");
}

- (void)fullResolutionImageComplete
{
   //NSLog(@"TFSDisplayViewController fullResolutionImageComplete called");
}

- (void)outputResolutionImageComplete
{
   //NSLog(@"TFSDisplayViewController outputResolutionImageComplete called");
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showImage];
        self.actionButton.enabled = YES;
        self.navigationItem.rightBarButtonItem.enabled = YES;
        self.emailButton.enabled = YES;
    });
}

- (void)unrelatedImages
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
       //NSLog(@"At least one selected image had insufficient relation to others.  Ensure that all selected images are part of the same sequence.");
        
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Unrelated Images"
                                                                       message:@"At least one selected image had insufficient relation to others.  Ensure that all selected images are part of the same sequence."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *defaultAction = [UIAlertAction actionWithTitle:@"OK"
                                                                style:UIAlertActionStyleDefault
                                                              handler:^(UIAlertAction * action) {
                                                                  [[self navigationController] popViewControllerAnimated:YES];
                                                              }];
        
        [alert addAction:defaultAction];
        
        [self presentViewController:alert animated:YES completion:nil];
    });
}

- (void)downloadProgressAt:(float)progress
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        if (progress > 99.9)
        {
            self.downloadProgressBar.hidden = YES;
            [self.downloadProgressBar setProgress:0.0];
            
        } else {
            self.downloadProgressBar.hidden = NO;
            [self.downloadProgressBar setProgress:progress];
        }
        
       //NSLog(@"TFSDisplayViewController downloadProgressAt called");
        
        if ((![TFSStateTracker stateTracker].userNotifiedOfDownload) && (progress > 0.2)) //TODO: Find a better way to avoid simultaneous presentation of UIAlertControllers (HACK)
        {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Image Download Required."
                                                                           message:@"At least one selected image requires iCloud download.  For faster performance use photos stored on local device."
                                                                    preferredStyle:UIAlertControllerStyleAlert];
            
            UIAlertAction *defaultAction = [UIAlertAction actionWithTitle:@"OK"
                                                                    style:UIAlertActionStyleDefault
                                                                  handler:^(UIAlertAction * action) { }];
            
            [alert addAction:defaultAction];
            
            [self presentViewController:alert animated:YES completion:nil];
            [TFSStateTracker stateTracker].userNotifiedOfDownload = YES;
        }
    });
}

- (void)downloadError:(NSError *)error
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
       //NSLog(@"TFSDisplayViewController downloadError called");
        
        
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Image Download Error."
                                                                       message:@"The selected images could not be downloaded.  Please ensure your internet connection is available."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *defaultAction = [UIAlertAction actionWithTitle:@"OK"
                                                                style:UIAlertActionStyleDefault
                                                              handler:^(UIAlertAction * action) {
                                                                  [self.navigationController popToRootViewControllerAnimated:YES];
                                                              }];
        
        [alert addAction:defaultAction];
        
        [self presentViewController:alert animated:YES completion:nil];
        
    });
}

#pragma mark - MFMailComposeViewControllerDelegate

- (void) mailComposeController:(MFMailComposeViewController *)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError *)error
{
    switch (result)
    {
        case MFMailComposeResultCancelled:
           //NSLog(@"Mail cancelled");
            break;
        case MFMailComposeResultSaved:
           //NSLog(@"Mail saved");
            break;
        case MFMailComposeResultSent:
           //NSLog(@"Mail sent");
            break;
        case MFMailComposeResultFailed:
           //NSLog(@"Mail sent failure: %@", [error localizedDescription]);
            break;
        default:
            break;
    }
    
    // Close the Mail Interface
    [self dismissViewControllerAnimated:YES completion:NULL];
}



#pragma mark - UIViewControllerRestoration protocol methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
   //NSLog(@"TFSDisplayViewController viewControllerWithRestorationIdentifierPath called");
    return [[self alloc] init];
}

#pragma mark - GestureResponses
- (void)respondToTapGesture
{
   //NSLog(@"Tap Registered");
    self.navigationController.navigationBar.hidden = !self.navigationController.navigationBar.hidden;
    self.navigationController.toolbar.hidden = !self.navigationController.toolbar.hidden;
    //self.toolBar.hidden = !self.toolBar.hidden;
}

#pragma mark - UINavigationControllerDelegate

- (UIInterfaceOrientationMask)navigationControllerSupportedInterfaceOrientations:(UINavigationController *)navigationController
{
    return [self supportedInterfaceOrientations];
}

- (void)navigationController:(UINavigationController *)navigationController willShowViewController:(UIViewController *)viewController animated:(BOOL)animated
{
   //NSLog(@"%s called", __PRETTY_FUNCTION__);
    if ([viewController.class conformsToProtocol:@protocol(UINavigationControllerDelegate)])
    {
       //NSLog(@"viewController to be shown does conform to UINavigationControllerDelegate");
        UIViewController <UINavigationControllerDelegate> *vc = (UIViewController <UINavigationControllerDelegate> *)viewController;
       //NSLog(@"[viewController navCSupportedInterfaceOrientations] = %lu", (unsigned long)[vc navigationControllerSupportedInterfaceOrientations:navigationController]);
        
        navigationController.delegate = vc;
    }
}

- (UIInterfaceOrientation)navigationControllerPreferredInterfaceOrientationForPresentation:(UINavigationController *)navigationController
{
    return [self preferredInterfaceOrientationForPresentation];
}

#pragma mark - Tutorial Releated

- (void)setupTooltipsForTutorial
{
   //NSLog(@"%s", __PRETTY_FUNCTION__);
    
    
    // setup array of text for tool tips
    NSMutableArray *tooltipTextArray = [[NSMutableArray alloc] init];
    [tooltipTextArray addObject:@"This button will allow changing transparency and source images."];
    [tooltipTextArray addObject:@"This button will bring up options to save or share the Strobic image."];
    
    // setup array of tool tip target view
    NSMutableArray *tooltipTargetArray = [[NSMutableArray alloc] init];
    [tooltipTargetArray addObject:self.navigationItem.rightBarButtonItem];
    [tooltipTargetArray addObject:self.actionButton];
    
    // setup array of tool tip arrow direction
    NSMutableArray *tooltipArrowArray = [[NSMutableArray alloc] init];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionUp]];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    
    // call TFSTutorial
    self.tutorial = [[TFSTutorial alloc] init];
    [self.tutorial doTutorial:tooltipTextArray tooltipTargetArray:tooltipTargetArray tooltipArrowArray:tooltipArrowArray
        tooltipPresentingView:self.navigationController.view];
}

@end
