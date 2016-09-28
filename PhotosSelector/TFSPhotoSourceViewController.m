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
static int cameraRollRow = 1;
static int recentlyAddedRow = 2;
static int favoritesRow = 3;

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
        
        // setup for dynamic type
        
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
    
    return self;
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

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return self.sectionFetchResults.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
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
        //TODO: Clean this up when working on user albums
        PHFetchResult *userAlbumFetchResult = self.sectionFetchResults[indexPath.section];
        collection = userAlbumFetchResult[indexPath.row];
        NSLog(@"Class type of collection is %@", NSStringFromClass([collection class]));
    }
    cell.textLabel.text = collection.localizedTitle;
    
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    return self.sectionLocalizedTitles[section];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    //TODO: Set the title of the GridViewController
    //TODO: List in decending order by date
    
    // TODO: I'm thinking that I should break out bursts from the other sections since that results in different behavior than all other smart albums
    if (indexPath.section == smartAlbumIndex && indexPath.row == burstRow)
    {
        //PHFetchResult *burstFetchResult = self.sectionFetchResults[indexPath.section][indexPath.row];
        PHFetchResult *burstFetchResult = nil;
        PHAssetCollection *burstCollection = nil;
        NSArray *fetchResult = self.sectionFetchResults[indexPath.section];
        burstCollection = fetchResult[indexPath.row][0]; //TODO: Figure out what this zero is
        
        PHFetchOptions *descendingSortOption = [[PHFetchOptions alloc] init];
        descendingSortOption.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:NO]];
        
        burstFetchResult = [PHAsset fetchAssetsInAssetCollection:burstCollection options:descendingSortOption];
        
        TFSBurstSelectGridViewController *burstSelectGVC = [[TFSBurstSelectGridViewController alloc] init];
        burstSelectGVC.burstFetchResult = burstFetchResult;
        //burstSelectGVC.burstCollection = burstCollection;
        
        [self.navigationController pushViewController:burstSelectGVC animated:YES];
        //TODO: Set up burst select grid view controller
    
    }
    
    // If smart album but not burst
    else if (indexPath.section == smartAlbumIndex && indexPath.row != burstRow)
    {
        NSArray *smartAlbums = self.sectionFetchResults[indexPath.section];
        PHFetchResult *smartAlbumFetchResult = smartAlbums[indexPath.row];
        PHAssetCollection *smartAlbumCollection = [smartAlbumFetchResult firstObject];
        
        PHFetchOptions *descendingSortOption = [[PHFetchOptions alloc] init];
        descendingSortOption.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:NO]];
        NSPredicate *excludeBurstPredicate = [NSPredicate predicateWithFormat:@"burstIdentifier == nil"];
        descendingSortOption.predicate = excludeBurstPredicate;
        
        PHFetchResult *smartAlbumAssetFetchResult = [PHAsset fetchAssetsInAssetCollection:smartAlbumCollection
                                                                                  options:descendingSortOption];
        
        TFSPhotoSelectGridViewController *photoSelectGVC = [[TFSPhotoSelectGridViewController alloc] init];
        photoSelectGVC.assetsFetchResults = smartAlbumAssetFetchResult;
        [self.navigationController pushViewController:photoSelectGVC animated:YES];
        
        //TODO: Setup cameraRoll option (below is just cook booking)
        /*
        if (indexPath.row == cameraRollRow)
        {
            PHFetchResult *cameraRollFetchResult = nil;
            PHAssetCollection *cameraRollCollection = nil;
            NSArray *smartAlbums = self.sectionFetchResults[indexPath.section];
            cameraRollFetchResult = smartAlbums[indexPath.row];
            NSLog(@"cameraRollFetchResult count : %lu", cameraRollFetchResult.count);
            
            cameraRollCollection = [cameraRollFetchResult firstObject];
            
            NSLog(@"cameraRollCollection estimated count : %lu", (unsigned long)cameraRollCollection.estimatedAssetCount);
            //cameraRollFetchResult = [PHAsset fetchKeyAssetsInAssetCollection:cameraRollCollection options:nil];
            PHFetchResult *cameraRollAssetFetchResult = [PHAsset fetchAssetsInAssetCollection:cameraRollCollection options:nil];
            TFSPhotoSelectGridViewController *photoSelectGVC = [[TFSPhotoSelectGridViewController alloc] init];
            
            photoSelectGVC.assetsFetchResults = cameraRollAssetFetchResult;
            [self.navigationController pushViewController:photoSelectGVC animated:YES];
            
            
            //TODO: Set up photo select grid view controller
            return;
            
        }
        */
        //TODO: Set up photo select grid view controller
        return;
    }
    // TODO: if album
    if (indexPath.section == userAlbumIndex)
    {
        //TODO: Set up photo select grid view controller
        PHFetchResult *topLevelUserCollectionsFetchResult = self.sectionFetchResults[indexPath.section];
        PHAssetCollection *topLevelUserCollection = [topLevelUserCollectionsFetchResult objectAtIndex:indexPath.row];
        
        PHFetchOptions *descendingSortOption = [[PHFetchOptions alloc] init];
        descendingSortOption.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:NO]];
        NSPredicate *excludeBurstPredicate = [NSPredicate predicateWithFormat:@"burstIdentifier == nil"];
        descendingSortOption.predicate = excludeBurstPredicate;
        
        PHFetchResult *topLevelUserCollectionsAssetFetchResult = [PHAsset fetchAssetsInAssetCollection:topLevelUserCollection
                                                                                               options:descendingSortOption];
        
        TFSPhotoSelectGridViewController *photoSelectGVC = [[TFSPhotoSelectGridViewController alloc] init];
        photoSelectGVC.assetsFetchResults = topLevelUserCollectionsAssetFetchResult;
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

#pragma mark - ViewControllerRestoration methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    return [[self alloc] init];
}
@end
