/*
 TFSPhotoSourceViewController.m
 PhotosSelector
 
 Created by Nathaniel Costello on 7/18/16.
 Copyright © 2016 TunaFishSandwich. All rights reserved.
 
 Abstract:
 This class provides a table of options for selection of existing photos.  It presents a table with burst photos and the camera roll as a selection option.  Perhaps later it will make sense to include other sources like user albums.
 
*/

#import "TFSPhotoSourceViewController.h"
#import "TFSBurstSelectGridViewController.h"
#import "TFSPhotoSelectGridViewController.h"
#import "TFSAuthorizationViewController.h"
#import <MessageUI/MessageUI.h>
#import "TFSDemoLoader.h"
#import "TFSStateTracker.h"
#import "TFSTutorial.h"

@import Photos;

@interface TFSPhotoSourceViewController () <PHPhotoLibraryChangeObserver, MFMailComposeViewControllerDelegate>

//@property (nonatomic, strong) PHFetchResult *burstsFetch;
//@property (nonatomic, strong) PHFetchResult *cameraRollFetch;

@property (nonatomic, strong) NSArray *sectionFetchResults;
@property (nonatomic, strong) NSArray *sectionLocalizedTitles;

@property (nonatomic, copy) void (^completionBlock) (Boolean);
@property (nonatomic, strong) UIView *loadingView;
@property (nonatomic, strong) UIView *backgroundLoadingView;
@property (nonatomic, strong) UIActivityIndicatorView *spinner;
@property (nonatomic, strong) UILabel *loadingLabel;

@property (nonatomic, strong) UIBarButtonItem *emailButton;
@property (nonatomic, strong) UIBarButtonItem *tutorialButton;

@property (nonatomic, strong) TFSTutorial *tutorial;

@end

@implementation TFSPhotoSourceViewController

static NSString * const cellReuseIdentifier = @"UITableViewCell";
static int smartAlbumIndex = 0;
static int userAlbumIndex = 1;
static int burstRow = 0;

#pragma mark - ViewController

// This is the designated initializer
- (instancetype)init
{
    self = [super initWithStyle:UITableViewStylePlain];
    
    if (self)
    {
        // setup for restoration
        self.restorationIdentifier = NSStringFromClass([self class]);
        self.restorationClass = [self class];
        
        // Get rid of tableView lines
        self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        
    }
    
    return self;
}

- (void)loadModel
{
    // setup photo fetches
    
    // only static images are desired, but that will be a later view controller's
    // fetch option
    PHFetchResult *bursts = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeSmartAlbum
                                                                     subtype:PHAssetCollectionSubtypeSmartAlbumBursts
                                                                     options:nil];
    
    PHFetchResult *cameraRoll = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeSmartAlbum
                                                                         subtype:PHAssetCollectionSubtypeSmartAlbumUserLibrary
                                                                         options:nil];
    
    PHFetchResult *recentlyAdded = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeSmartAlbum
                                                                            subtype:PHAssetCollectionSubtypeSmartAlbumRecentlyAdded
                                                                            options:nil];
    
    PHFetchResult *favorites = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeSmartAlbum
                                                                        subtype:PHAssetCollectionSubtypeSmartAlbumFavorites
                                                                        options:nil];
    
    NSArray *smartAlbums = @[bursts, cameraRoll, recentlyAdded, favorites];
    
    // debug
    NSLog(@"in initializer, smartAlbums = %@", smartAlbums);
    
    PHFetchResult *topLevelUserCollections = [PHCollectionList fetchTopLevelUserCollectionsWithOptions:nil];
    
    self.sectionFetchResults = @[smartAlbums, topLevelUserCollections];
    self.sectionLocalizedTitles = @[NSLocalizedString(@"Smart Albums", @""), NSLocalizedString(@"Albums", @"")];
    
    [[PHPhotoLibrary sharedPhotoLibrary] registerChangeObserver:self];
    
}

- (void)dealloc
{
    // Dynamic type related dealloc
    //[[NSNotificationCenter defaultCenter] removeObserver:self];
    
    // Photos related dealloc
    [[PHPhotoLibrary sharedPhotoLibrary] unregisterChangeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    // Register table cell for reuse
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:cellReuseIdentifier];
    
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
    
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)viewWillAppear:(BOOL)animated
{
    NSLog(@"%s", __PRETTY_FUNCTION__);
    
    // Anytime we pop to this View Controller, we end the tutorial/demo
    [TFSStateTracker stateTracker].inTutorialMode = NO;
    [TFSStateTracker stateTracker].photoSelectVCTutorialNotComplete = NO;
    [TFSStateTracker stateTracker].displayVCTutorialNotComplete = NO;
    [TFSStateTracker stateTracker].stampingVCTutorialNotComplete = NO;
    
    
    // Prior to calling super (which will start calling tableview methods
    // it needs to check for accesss and either request it or load the model
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status == PHAuthorizationStatusAuthorized)
    {
        [self loadModel];
    }
    [super viewWillAppear:animated];
    self.navigationController.delegate = self;
    self.title = @"Strobic";
    
    //Different then all the other views?
    [self.navigationController setToolbarHidden:NO animated:NO];
    
    //Set up tool bar
    //CGFloat toolbarHeight = 44;
    
    //UIToolbar *toolbar = [[UIToolbar alloc] initWithFrame:CGRectMake(0, self.view.bounds.size.height-toolbarHeight, self.view.bounds.size.width, toolbarHeight)];
    //toolbar.tintColor = self.navigationController.navigationBar.tintColor;
    //toolbar.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
    //[self.view addSubview:toolbar];
    
    //Set collection view to account for tool bar
    //self.tableView.contentInset = UIEdgeInsetsMake(0.0, 0.0, toolbarHeight, 0.0);
    
    // instantiate spacer and button
    UIBarButtonItem *flexSpacer = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    self.emailButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(emailDeveloper:)];
    //TODO: Replace with a proper tutorial icon
    self.tutorialButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemPlay target:self action:@selector(launchTutorial:)];
    //toolbar.items = @[flexSpacer, emailButton];
    //self.navigationController.toolbar.items = @[flexSpacer, emailButton];
    //[self.navigationController setToolbarItems:@[flexSpacer, emailButton] animated:NO];
    [self setToolbarItems:@[self.tutorialButton, flexSpacer, self.emailButton] animated:NO];
    
}

- (void)viewDidAppear:(BOOL)animated
{
    NSLog(@"%s", __PRETTY_FUNCTION__);
    [super viewDidAppear:animated];
    
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    NSLog(@"Status = %ld, StatusAuthorized = %ld", (long)status, (long)PHAuthorizationStatusAuthorized);
    if (status != PHAuthorizationStatusAuthorized)
    {
        NSLog(@"Based on status not authorized, launching authorization view controller");
        // Get status using AuthorizationViewController
        TFSAuthorizationViewController *avc = [[TFSAuthorizationViewController alloc] init];
        [self.navigationController presentViewController:avc animated:NO completion:nil];
        return;
    }
    
    //Keep this code LAST in viewDidAppear
    if ([TFSStateTracker stateTracker].isFirstRun)
    {
        //set up first run popups
        [self setupTooltipsForInitialRun];
        //[TFSStateTracker stateTracker].isFirstRun = NO;
    }
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    return UIInterfaceOrientationMaskPortrait;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    NSLog(@"%s", __PRETTY_FUNCTION__);
    return self.sectionFetchResults.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSLog(@"%s", __PRETTY_FUNCTION__);
    PHFetchResult *fetchResult = self.sectionFetchResults[section];
    return fetchResult.count;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    // Reuse or create an instance of UITableViewCell
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellReuseIdentifier forIndexPath:indexPath];
    
    // Configure the cell
    PHCollection *collection;
    if (indexPath.section == smartAlbumIndex)
    {
        NSArray *smartAlbums = self.sectionFetchResults[indexPath.section];
        PHFetchResult *smartAlbumFetchResult = smartAlbums[indexPath.row];
        collection = [smartAlbumFetchResult firstObject];
        NSLog(@"Class type of collection is %@", NSStringFromClass([collection class]));
        
    } else {
        PHFetchResult *userAlbumFetchResult = self.sectionFetchResults[indexPath.section];
        collection = userAlbumFetchResult[indexPath.row];
        NSLog(@"Class type of collection is %@", NSStringFromClass([collection class]));
    }
    cell.textLabel.text = collection.localizedTitle;
    cell.textLabel.textAlignment = NSTextAlignmentCenter;
    
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    return self.sectionLocalizedTitles[section];
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section
{
    UITableViewHeaderFooterView *header = (UITableViewHeaderFooterView *)view;
    header.textLabel.textAlignment = NSTextAlignmentCenter;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    // If smart album is bursts
    if (indexPath.section == smartAlbumIndex && indexPath.row == burstRow)
    {
        //PHFetchResult *burstFetchResult = self.sectionFetchResults[indexPath.section][indexPath.row];
        PHFetchResult *burstFetchResult = nil;
        PHAssetCollection *burstCollection = nil;
        NSArray *fetchResult = self.sectionFetchResults[indexPath.section];
        burstCollection = fetchResult[indexPath.row][0]; //TODO: Figure out what this zero is
        
        PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
        
        burstFetchResult = [PHAsset fetchAssetsInAssetCollection:burstCollection options:fetchOptions];
        
        TFSBurstSelectGridViewController *burstSelectGVC = [[TFSBurstSelectGridViewController alloc] init];
        burstSelectGVC.burstFetchResult = burstFetchResult;
        burstSelectGVC.burstCollection = burstCollection;
        
        
        [self.navigationController pushViewController:burstSelectGVC animated:YES];
    }
    
    // If smart album but not bursts
    else if (indexPath.section == smartAlbumIndex && indexPath.row != burstRow)
    {
        NSArray *smartAlbums = self.sectionFetchResults[indexPath.section];
        PHFetchResult *smartAlbumFetchResult = smartAlbums[indexPath.row];
        PHAssetCollection *smartAlbumCollection = [smartAlbumFetchResult firstObject];
        
        PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
        NSPredicate *excludeBurstPredicate = [NSPredicate predicateWithFormat:@"burstIdentifier == nil"];
        fetchOptions.predicate = excludeBurstPredicate;
        
        PHFetchResult *smartAlbumAssetFetchResult = [PHAsset fetchAssetsInAssetCollection:smartAlbumCollection
                                                                                  options:fetchOptions];
        
        TFSPhotoSelectGridViewController *photoSelectGVC = [[TFSPhotoSelectGridViewController alloc] init];
        photoSelectGVC.assetsFetchResults = smartAlbumAssetFetchResult;
        photoSelectGVC.assetCollection = smartAlbumCollection;
        
        [self.navigationController pushViewController:photoSelectGVC animated:YES];
    }
    
    // If user album
    if (indexPath.section == userAlbumIndex)
    {
        PHFetchResult *topLevelUserCollectionsFetchResult = self.sectionFetchResults[indexPath.section];
        PHAssetCollection *topLevelUserCollection = [topLevelUserCollectionsFetchResult objectAtIndex:indexPath.row];
        
        PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
        NSPredicate *excludeBurstPredicate = [NSPredicate predicateWithFormat:@"burstIdentifier == nil"];
        fetchOptions.predicate = excludeBurstPredicate;
        
        PHFetchResult *topLevelUserCollectionsAssetFetchResult = [PHAsset fetchAssetsInAssetCollection:topLevelUserCollection
                                                                                               options:fetchOptions];
        
        TFSPhotoSelectGridViewController *photoSelectGVC = [[TFSPhotoSelectGridViewController alloc] init];
        photoSelectGVC.assetsFetchResults = topLevelUserCollectionsAssetFetchResult;
        photoSelectGVC.assetCollection = topLevelUserCollection;
        [self.navigationController pushViewController:photoSelectGVC animated:YES];
    }
}

/*
// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    // Return NO if you do not want the specified item to be editable.
    return YES;
}
*/

/*
// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
    } else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }   
}
*/

/*
// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath {
}
*/

/*
// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath {
    // Return NO if you do not want the item to be re-orderable.
    return YES;
}
*/


#pragma mark - PHPhotoLibraryChangeObserver

- (void)photoLibraryDidChange:(PHChange *)changeInstance {
    NSLog(@"in PhotoSourceViewController photoLibraryDidChange");
    /*
     Change notifications may be made on a background queue. Re-dispatch to the
     main queue before acting on the change as we'll be updating the UI.
     */
    dispatch_async(dispatch_get_main_queue(), ^{
        
        // Rewrite to work with the new array structure
        NSMutableArray *updatedSmartAlbumFetchResults = [self.sectionFetchResults[smartAlbumIndex] mutableCopy];
        PHFetchResult *updatedTopLevelUserCollections = self.sectionFetchResults[userAlbumIndex];
        
        __block BOOL reloadRequired = NO;
        
        // Check and update smart albums
        [self.sectionFetchResults[smartAlbumIndex] enumerateObjectsUsingBlock:^(PHFetchResult *collectionsFetchResult, NSUInteger index, BOOL *stop) {
            PHFetchResultChangeDetails *changeDetails = [changeInstance changeDetailsForFetchResult:collectionsFetchResult];
            
            if (changeDetails != nil) {
                [updatedSmartAlbumFetchResults replaceObjectAtIndex:index withObject:[changeDetails fetchResultAfterChanges]];
                reloadRequired = YES;
            }
        }];
        
        // Check and update top level user collections
        PHFetchResultChangeDetails *changeDetails = [changeInstance changeDetailsForFetchResult:self.sectionFetchResults[userAlbumIndex]];
        
        if (changeDetails != nil) {
            updatedTopLevelUserCollections = [changeDetails fetchResultAfterChanges];
            reloadRequired = YES;
        }
        
        // update section fetch results if needed
        if (reloadRequired) {
            self.sectionFetchResults = @[[updatedSmartAlbumFetchResults copy], updatedTopLevelUserCollections];
            [self.tableView reloadData];
        }
        
    });
}

#pragma mark - UINavigationControllerDelegate

- (UIInterfaceOrientationMask)navigationControllerSupportedInterfaceOrientations:(UINavigationController *)navigationController
{
    return [self supportedInterfaceOrientations];
}

- (void)navigationController:(UINavigationController *)navigationController willShowViewController:(UIViewController *)viewController animated:(BOOL)animated
{
    NSLog(@"%s called", __PRETTY_FUNCTION__);
    if ([viewController.class conformsToProtocol:@protocol(UINavigationControllerDelegate)])
    {
        NSLog(@"viewController to be shown does conform to UINavigationControllerDelegate");
        UIViewController <UINavigationControllerDelegate> *vc = (UIViewController <UINavigationControllerDelegate> *)viewController;
        navigationController.delegate = vc;
    }
}

- (UIInterfaceOrientation)navigationControllerPreferredInterfaceOrientationForPresentation:(UINavigationController *)navigationController
{
    return [self preferredInterfaceOrientationForPresentation];
}

#pragma mark - email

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
        NSLog(@"Mail services are not available.");
        return;
    }
    // Present mail view controller on screen
    [self presentViewController:mc animated:YES completion:NULL];
}

#pragma mark - TutorialRelated Items

- (IBAction)launchTutorial:(id)sender
{
    NSLog(@"%s", __PRETTY_FUNCTION__);
    
    // Setup the completion block to run after the demoPhotos are installed.
    //Fix warning about retention cycle
    __weak typeof(self) weakSelf = self;
    self.completionBlock = ^ (Boolean success){
        NSLog(@"Completion Block Test");
        __strong typeof(self) strongSelf = weakSelf;
        //NSLog(@"[self class] = %@", NSStringFromClass([self class]));
        if (success)
        {
            NSLog(@"caller to completion block successful");
            //call next step of tutorial
            [strongSelf continueTutorial];
        } else
        {
            NSLog(@"caller to completion block unsuccessful");
            //inform of error
        }
    };
    
    
    [TFSDemoLoader createDemoAssets:self.completionBlock];
    [self setTutorialLoadingScreen];
    //[self.navigationController pushViewController:photoSelectGVC animated:YES];
}

- (void)tutorialFailed
{
    //popup to notify user
}

- (void)continueTutorial
{
    NSLog(@"%s", __PRETTY_FUNCTION__);
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [self unsetTutorialLoadingScreen];
        
        // Note that this is tutorial via state tracker
        [TFSStateTracker stateTracker].inTutorialMode = YES;
        
        // Reset all the view controller tutorial booleans to reflect not complete
        [TFSStateTracker stateTracker].photoSelectVCTutorialNotComplete = YES;
        [TFSStateTracker stateTracker].displayVCTutorialNotComplete = YES;
        [TFSStateTracker stateTracker].stampingVCTutorialNotComplete = YES;
        
        
        //PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
        PHFetchOptions *fetchOptions = [PHFetchOptions new];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
        
        
        PHAssetCollection *demoCollection = [TFSDemoLoader retrieveDemoCollection];
        NSLog(@"demoCollection = %@", demoCollection);
        
        //IOS Bug?  using fetchAssetsInAssetCollection produces a type PHManualFetchResult which appears to ignore the fetch options and has count = 0.
        //PHFetchResult *demoFetchResult = [PHAsset fetchAssetsInAssetCollection:demoCollection options:fetchOptions];
        PHFetchResult *demoFetchResult = [PHAsset fetchAssetsWithLocalIdentifiers:[[TFSStateTracker stateTracker].demoAssetLocalIDs copy] options:fetchOptions];
        NSLog(@"demoFetchResult = %@", demoFetchResult);
        
        TFSPhotoSelectGridViewController *photoSelectGVC = [[TFSPhotoSelectGridViewController alloc] init];
        photoSelectGVC.assetsFetchResults = demoFetchResult;
        
        photoSelectGVC.assetCollection = demoCollection;
        [self.navigationController pushViewController:photoSelectGVC animated:YES];
    });
}

- (void)setTutorialLoadingScreen
{
    // Set the background loading view up
    self.backgroundLoadingView = [[UIView alloc] initWithFrame:self.tableView.frame];
    self.backgroundLoadingView.backgroundColor = self.tableView.backgroundColor;
    
    // Set the loading view up
    CGFloat width = 200;
    CGFloat height = 30;
    CGFloat x = (self.tableView.frame.size.width/2) - width/2;
    CGFloat y = (self.tableView.frame.size.height/2) - height/2 - self.navigationController.navigationBar.frame.size.height - self.navigationController.toolbar.frame.size.height;
    self.loadingView = [[UIView alloc] initWithFrame:CGRectMake(x, y, width, height)];
    
    // Set loading text
    self.loadingLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 170, 30)];
    self.loadingLabel.textAlignment = NSTextAlignmentRight;
    self.loadingLabel.text = @"Tutorial Loading...";
    self.loadingLabel.textColor = [UIColor grayColor];
    [self.loadingLabel setHidden:NO];
    
    // Set spinner
    self.spinner = [[UIActivityIndicatorView alloc] initWithFrame:CGRectMake(0, 0, 30, 30)];
    self.spinner.activityIndicatorViewStyle = UIActivityIndicatorViewStyleGray;
    [self.spinner setHidden:NO];
    [self.spinner startAnimating];
    
    // Add text and spinner to view
    [self.loadingView addSubview:self.spinner];
    [self.loadingView addSubview:self.loadingLabel];
    
    // Add loading view to background view
    [self.backgroundLoadingView addSubview:self.loadingView];
    
    // Add background loading view to table view
    [self.tableView addSubview:self.backgroundLoadingView];
    
    //disable buttons
    [self.emailButton setEnabled:NO];
    [self.tutorialButton setEnabled:NO];
}

- (void)unsetTutorialLoadingScreen
{
    [self.spinner stopAnimating];
    [self.spinner setHidden:YES];
    [self.loadingLabel setHidden:YES];
    [self.backgroundLoadingView removeFromSuperview];
    
    //enable buttons
    [self.emailButton setEnabled:YES];
    [self.tutorialButton setEnabled:YES];
}

- (void)setupTooltipsForInitialRun
{
    NSLog(@"%s", __PRETTY_FUNCTION__);
    
    // setup array of text for tool tips
    NSMutableArray *tooltipTextArray = [[NSMutableArray alloc] init];
    [tooltipTextArray addObject:@"This button will launch a tutorial."];
    [tooltipTextArray addObject:@"Use this button to email the developer directly with any feedback or questions"];
    
    // setup array of tool tip target view
    NSMutableArray *tooltipTargetArray = [[NSMutableArray alloc] init];
    [tooltipTargetArray addObject:self.tutorialButton];
    [tooltipTargetArray addObject:self.emailButton];
    
    // setup array of tool tip arrow direction
    NSMutableArray *tooltipArrowArray = [[NSMutableArray alloc] init];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    
    // call TFSTutorial
    self.tutorial = [[TFSTutorial alloc] init];
    [self.tutorial doTutorial:tooltipTextArray tooltipTargetArray:tooltipTargetArray tooltipArrowArray:tooltipArrowArray
        tooltipPresentingView:self.navigationController.view];
    
}

#pragma mark - MFMailComposeViewControllerDelegate

- (void) mailComposeController:(MFMailComposeViewController *)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError *)error
{
    switch (result)
    {
        case MFMailComposeResultCancelled:
            NSLog(@"Mail cancelled");
            break;
        case MFMailComposeResultSaved:
            NSLog(@"Mail saved");
            break;
        case MFMailComposeResultSent:
            NSLog(@"Mail sent");
            break;
        case MFMailComposeResultFailed:
            NSLog(@"Mail sent failure: %@", [error localizedDescription]);
            break;
        default:
            break;
    }
    
    // Close the Mail Interface
    [self dismissViewControllerAnimated:YES completion:NULL];
}

#pragma mark - ViewControllerRestoration methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    return [[self alloc] init];
}
@end
