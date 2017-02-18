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

@import Photos;

@interface TFSPhotoSourceViewController () <PHPhotoLibraryChangeObserver>

//@property (nonatomic, strong) PHFetchResult *burstsFetch;
//@property (nonatomic, strong) PHFetchResult *cameraRollFetch;

@property (nonatomic, strong) NSArray *sectionFetchResults;
@property (nonatomic, strong) NSArray *sectionLocalizedTitles;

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
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status != PHAuthorizationStatusAuthorized)
    {
        // Get status using AuthorizationViewController
        TFSAuthorizationViewController *avc = [[TFSAuthorizationViewController alloc] init];
        [self.navigationController presentViewController:avc animated:NO completion:nil];
        return;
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
    // Prompt for Photo's authorization if you don't have it.
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status != PHAuthorizationStatusAuthorized)
    {
        NSLog(@"Not Authorized");
        [self requestAuthorizationWithRedirectionToSettings];
        return;
    }
    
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

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

#pragma mark - Photo's Authorization
- (void)requestAuthorizationWithRedirectionToSettings {
    dispatch_async(dispatch_get_main_queue(), ^{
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
                    
                    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil];
                    [alertController addAction:cancelAction];
                    
                    NSLog(@"SettingsURL: %@", UIApplicationOpenSettingsURLString);
                    UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"Change Settings" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]];
                    }];
                    [alertController addAction:settingsAction];
                    
                    [[UIApplication sharedApplication].keyWindow.rootViewController presentViewController:alertController animated:YES completion:nil];
                }
            }];
        }
    });
}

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

#pragma mark - ViewControllerRestoration methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    return [[self alloc] init];
}
@end
