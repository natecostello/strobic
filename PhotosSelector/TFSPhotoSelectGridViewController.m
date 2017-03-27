//
//  TFSPhotoSelectGridViewController.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/18/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSPhotoSelectGridViewController.h"
#import "TFSPhotoSelectCollectionViewCell.h"
#import "NSIndexSet+Convenience.h"
#import "UICollectionView+Convenience.h"
#import "TFSStampViewController.h"
#import "TFSDisplayViewController.h"
#import "TFSPhotoStore.h"
#import "TFSUtility.h"
#import "TFSTimeStampBarButton.h"
#import <MessageUI/MessageUI.h>
#import "TFSStateTracker.h"
#import "TFSTutorial.h"
#import "TFSDemoLoader.h"

@interface TFSPhotoSelectGridViewController () <PHPhotoLibraryChangeObserver, UIDataSourceModelAssociation, UINavigationControllerDelegate, UICollectionViewDelegateFlowLayout, MFMailComposeViewControllerDelegate>

@property (nonatomic, strong) PHCachingImageManager *imageManager;
@property CGRect previousPreheatRect;
@property (nonatomic, strong) NSMutableArray *selectedPHAssets;
@property CGSize assetGridSize;
@property CGSize assetGridThumbnailSize;
@property CGFloat collectionViewSpacing;
@property PHImageRequestOptions *requestOptions;
@property (nonatomic, strong) UIBarButtonItem *emailButton;
@property (nonatomic, strong) UIBarButtonItem *timeStampBarButton;
@property (nonatomic, strong) TFSTutorial *tutorial;

@end

@implementation TFSPhotoSelectGridViewController

static NSString * const reuseIdentifier = @"PhotoSelectCell";
static NSString * const restorationIdentifierString = @"PhotoSelectCollectionView";
//static CGSize assetGridThumbnailSize;

#pragma mark - ViewController


// This is the designated initializer
- (instancetype)init
{
    self = [super initWithNibName:@"TFSPhotoSelectGridViewController" bundle:nil];
   //NSLog(@"TFSPhotoSelectGVC init called");
    
    if (self)
    {
        // Persistance
        self.restorationIdentifier = NSStringFromClass([self class]);
        self.restorationClass = [self class];
        
        self.imageManager = [[PHCachingImageManager alloc] init];
        self.selectedPHAssets = [[NSMutableArray alloc] init];
        
        [[PHPhotoLibrary sharedPhotoLibrary] registerChangeObserver:self];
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
   //NSLog(@"TFSPhotoSelectGVC viewDidLoad called");
    
    
    // Uncomment the following line to preserve selection between presentations
    // self.clearsSelectionOnViewWillAppear = NO;
    
    
    //Load the cell Nib file
    UINib *nib = [UINib nibWithNibName:@"TFSPhotoSelectCollectionViewCell" bundle:nil];
    
    //Register the cell
    [self.collectionView registerNib:nib forCellWithReuseIdentifier:reuseIdentifier];
    
    // Do any additional setup after loading the view.
    self.collectionView.allowsMultipleSelection = YES;
    
    // Persistance
    self.collectionView.restorationIdentifier = restorationIdentifierString;
    
    // Select all cells by default
    // Actually...don't want to do this
    /*
    long cellCount = [self collectionView:self.collectionView numberOfItemsInSection:0];
    for (int i = 0; i < cellCount; i++)
    {
        NSIndexPath *indexPath = [NSIndexPath indexPathForItem:i inSection:0];
       //NSLog(@"Initial Default Selection in viewDidLoad, indexPath index= %ld, item= %ld", (long)indexPath.section, (long)indexPath.item);
        [self.collectionView selectItemAtIndexPath:indexPath animated:NO scrollPosition:UICollectionViewScrollPositionNone];
        [self collectionView:self.collectionView didSelectItemAtIndexPath:indexPath];
    }
    */
    
    // Determine the size of the thumbnails
    
    // Set the item spacing property
    self.collectionViewSpacing = 1.0;
    
    CGSize screenSize = [TFSPhotoSelectGridViewController screenSizeOrientationIndependent];
   //NSLog(@"screenSize.width = %f", screenSize.width);
   //NSLog(@"screenSize.height = %f", screenSize.height);
    
    CGFloat scale = [UIScreen mainScreen].scale;
    CGFloat screenWidth = screenSize.width;
    CGFloat numColumns = 3.0;
    CGFloat cellWidth = (screenWidth - (numColumns * self.collectionViewSpacing))/numColumns;
    self.assetGridSize = CGSizeMake(cellWidth, cellWidth);
   //NSLog(@"AssetGridSize is = %f by %f", self.assetGridSize.height, self.assetGridSize.width);
    self.assetGridThumbnailSize = CGSizeMake(cellWidth * scale, cellWidth * scale);
   //NSLog(@"AssetGridThumbnailSize is = %f by %f", self.assetGridThumbnailSize.height, self.assetGridThumbnailSize.width);
    // Set the image fetch options
    self.requestOptions = [[PHImageRequestOptions alloc] init];
    self.requestOptions.deliveryMode = PHImageRequestOptionsDeliveryModeOpportunistic;
    
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
   //NSLog(@"TFSPhotoSelectGVC viewWillAppear called");
    
    // Set the item spacing property
    //self.collectionViewSpacing = 2.0;
    
    // Determine the size of the thumbnails to request from the PHCachingImageManager
//    CGFloat scale = [UIScreen mainScreen].scale;
//    CGRect screenRect = [[UIScreen mainScreen] bounds];
//    CGFloat screenWidth = screenRect.size.width;
//    CGFloat numColumns = 3.0;
//    CGFloat cellWidth = (screenWidth - (numColumns * self.collectionViewSpacing))/numColumns;
//    self.assetGridSize = CGSizeMake(cellWidth, cellWidth);
//    self.assetGridThumbnailSize = CGSizeMake(cellWidth * scale, cellWidth * scale);
    
    
   //NSLog(@"Number of assets: %lu", (unsigned long)self.assetsFetchResults.count);
   //NSLog(@"Number of selected items is %ld", (unsigned long)self.selectedPHAssets.count);
    
    //Set up tool bar
    [self.navigationController setToolbarHidden:NO animated:NO]; //Don't Hide the navigation controller toolbar
    
    //CGFloat toolbarHeight = 44;
    //UIToolbar *toolbar = [[UIToolbar alloc] initWithFrame:CGRectMake(0, self.view.bounds.size.height-toolbarHeight, self.view.frame.size.width, toolbarHeight)];
    //toolbar.tintColor = self.navigationController.navigationBar.tintColor;
    //toolbar.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
    //[self.view addSubview:toolbar];
    
    //Set collectionview to account for tool bar
    //self.collectionView.contentInset = UIEdgeInsetsMake(0.0, 0.0, toolbarHeight, 0.0);
    
    // instantiate spacer and button
    UIBarButtonItem *flexSpacer = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    TFSTimeStampBarButton *timeStampButton = [[TFSTimeStampBarButton alloc] initWithFrame:CGRectMake(0, 0, 45, 45)];
    [timeStampButton addTarget:self action:@selector(pushDisplayViewController) forControlEvents:UIControlEventTouchUpInside];
    self.timeStampBarButton = [[UIBarButtonItem alloc] initWithCustomView:timeStampButton];
    self.emailButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(emailDeveloper:)];
    [self setToolbarItems:@[flexSpacer, self.timeStampBarButton, flexSpacer, self.emailButton] animated:NO];
    
    //Set title
    self.title = self.assetCollection.localizedTitle;
    
    // Reinforce this setting to support restoration
    self.navigationController.delegate = self;
    
    //Check to see if there is a visible index Path, if not, then go to the bottom
    NSIndexPath *topPath = [[self.collectionView indexPathsForVisibleItems] firstObject];
    if (!topPath)
    {
        if ([self.collectionView numberOfItemsInSection:0] > 0)
        {
            NSUInteger lastItemNumber = [self collectionView:self.collectionView numberOfItemsInSection:0] - 1;
            NSIndexPath *lastPath = [NSIndexPath indexPathForItem:lastItemNumber inSection:0];
            [self.collectionView scrollToItemAtIndexPath:lastPath atScrollPosition:UICollectionViewScrollPositionTop animated:NO];
        }
    }
   //NSLog(@"Top Visible Index Path is %@", topPath);
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
    // Keep this code last in view Did Appear
    if ([TFSStateTracker stateTracker].inTutorialMode && [TFSStateTracker stateTracker].photoSelectVCTutorialNotComplete)
    {
        [self setupTooltipsForTutorial];
        [TFSStateTracker stateTracker].photoSelectVCTutorialNotComplete = NO;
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

#pragma mark - Navigation
- (void)pushDisplayViewController
{
   //NSLog(@"TFSPhotoSelectGVC pushDisplayViewController called");
    
    // Ensure that thier are a sufficient number of photos selected
    if (self.selectedPHAssets.count < [[TFSUtility utility].minimumPhotoNumber integerValue])
    {
        [self insufficientImagesSelected];
        return;
    }
    
    // setAssets in photoStore
    TFSPhotoStore *photoStore = [TFSPhotoStore photoStore];
    [photoStore setPHAssets:self.selectedPHAssets];
    
    // setup and push the displayVC
    TFSDisplayViewController *displayVC = [[TFSDisplayViewController alloc] init];
    [self.navigationController pushViewController:displayVC animated:YES];
}

- (void)insufficientImagesSelected
{
   //NSLog(@"InsufficientImagesSelected:");
   //NSLog(@"%@",self.selectedPHAssets);
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Select Additional Image"
                                                                   message:@"At least four images must be selected to proceed."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *defaultAction = [UIAlertAction actionWithTitle:@"OK"
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction * action) {}];
    
    [alert addAction:defaultAction];
    
    [self presentViewController:alert animated:YES completion:nil];
}


+ (CGSize)screenSizeOrientationIndependent {
    CGSize screenSize = [UIScreen mainScreen].bounds.size;
    return CGSizeMake(MIN(screenSize.width, screenSize.height), MAX(screenSize.width, screenSize.height));
}

#pragma mark <UICollectionViewDataSource>

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
   //NSLog(@"TFSPhotoSelectGVC numberOfSectionsInCollectionView called");
    
    return 1;
}


- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
   //NSLog(@"TFSPhotoSelectGVC collectionView:numberOfItemsInSection called");
    
    return self.assetsFetchResults.count;
}


- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
   //NSLog(@"TFSPhotoSelectGVC collectionView:cellForItemAtIndexPath called - indexPath = %ld", (long)indexPath.item);
    
    TFSPhotoSelectCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:reuseIdentifier forIndexPath:indexPath];
    
    // Configure the cell
    PHAsset *asset = self.assetsFetchResults[indexPath.item];
   //NSLog(@"Asset creation date = %@", asset.creationDate);
    
    cell.representedAssetIdentifier = asset.localIdentifier;
    
    // Request an image for the asset from the PHCachingImageManager.
    [self.imageManager requestImageForAsset:asset
                                 targetSize:self.assetGridThumbnailSize
                                contentMode:PHImageContentModeAspectFill
                                    options:self.requestOptions
                              resultHandler:^(UIImage *result, NSDictionary *info) {
                                 //NSLog(@"Cell Asset ID = %@ Asset ID = %@ infoDict = %@", cell.representedAssetIdentifier, asset.localIdentifier, info);
                                  
                                  // Set the cell's thumbnail image if it's still showing the same asset.
                                  if ([cell.representedAssetIdentifier isEqualToString:asset.localIdentifier]) {
                                      cell.thumbnailImage.image = result;
                                      //[cell setNeedsLayout];
                                  }
                              }];
    
    
    return cell;
}

#pragma mark <UIDataSourceModelAssociation>

- (NSString *)modelIdentifierForElementAtIndexPath:(NSIndexPath *)idx inView:(UIView *)view
{
   //NSLog(@"TFSPhotoSelectGVC modelIdentifierForElementAtIndexPath called");
   //NSLog(@"indexPath = %@", idx);
    
    NSString *modelIdentifier = nil;
    if (idx && view)
    {
        PHAsset *asset = self.assetsFetchResults[idx.item];
        modelIdentifier =  asset.localIdentifier;
    }
    return modelIdentifier;
}

- (NSIndexPath *)indexPathForElementWithModelIdentifier:(NSString *)identifier inView:(UIView *)view
{
   //NSLog(@"TFSPhotoSelectGVC indexPathForElementWithModelIdentifier called");
    
    NSIndexPath *indexPath = nil;
    
    if (identifier && view)
    {
        // If these are burst assets, we must ensure we get all of them
        PHFetchOptions *options = [[PHFetchOptions alloc] init];
        options.includeAllBurstAssets = YES;
        PHFetchResult *fetchResult = [PHAsset fetchAssetsWithLocalIdentifiers:@[identifier]
                                                                      options:options];
        
        // If fetchResult count is zero the nothing was fetched so indexPath should be returned nil
        if (fetchResult.count == 0)
            return indexPath;
        
       //NSLog(@"FetchResult = %@", fetchResult);
       //NSLog(@"FetchResult Count = %lu", (unsigned long)fetchResult.count);
        
        //PHAsset *asset = [fetchResult firstObject];
        PHAsset *asset = fetchResult[0];
        
        if ([self.assetsFetchResults containsObject:asset])
        {
            NSUInteger item = [self.assetsFetchResults indexOfObject:asset];
            NSUInteger section = 0;
            indexPath = [NSIndexPath indexPathForItem:item inSection:section];
           //NSLog(@"indexPath = %@", indexPath);
        }
    }
    return indexPath;
}

#pragma mark <UICollectionViewDelegate>

// Uncomment this method to specify if the specified item should be selected
- (BOOL)collectionView:(UICollectionView *)collectionView shouldSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
   //NSLog(@"TFSPhotoSelectGVC collectionView:shouldSelectItemAtIndexPath called");
    return YES;
}

- (BOOL)collectionView:(UICollectionView *)collectionView shouldDeselectItemAtIndexPath:(NSIndexPath *)indexPath
{
   //NSLog(@"TFSPhotoSelectGVC collectionView:shouldDeselectItemAtIndexPath called");
    return YES;
}


- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
   //NSLog(@"TFSPhotoSelectGVC collectionView:didSelectItemAtIndexPath called");
    PHAsset *asset = self.assetsFetchResults[indexPath.item];
    [self.selectedPHAssets addObject:asset];
}

- (void)collectionView:(UICollectionView *)collectionView didDeselectItemAtIndexPath:(NSIndexPath *)indexPath
{
   //NSLog(@"TFSPhotoSelectGVC collectionView:didDeselectItemAtIndexPath called");
    PHAsset *asset = self.assetsFetchResults[indexPath.item];
    [self.selectedPHAssets removeObject:asset];
}


// Uncomment this method to specify if the specified item should be highlighted during tracking
- (BOOL)collectionView:(UICollectionView *)collectionView shouldHighlightItemAtIndexPath:(NSIndexPath *)indexPath {
	return YES;
}

- (void)collectionView:(UICollectionView *)collectionView didHighlightItemAtIndexPath:(NSIndexPath *)indexPath
{
}

- (void)collectionView:(UICollectionView *)collectionView didUnhighlightItemAtIndexPath:(NSIndexPath *)indexPath
{
}


/*
// Uncomment these methods to specify if an action menu should be displayed for the specified item, and react to actions performed on the item
- (BOOL)collectionView:(UICollectionView *)collectionView shouldShowMenuForItemAtIndexPath:(NSIndexPath *)indexPath {
	return NO;
}

- (BOOL)collectionView:(UICollectionView *)collectionView canPerformAction:(SEL)action forItemAtIndexPath:(NSIndexPath *)indexPath withSender:(id)sender {
	return NO;
}

- (void)collectionView:(UICollectionView *)collectionView performAction:(SEL)action forItemAtIndexPath:(NSIndexPath *)indexPath withSender:(id)sender {
	
}
*/

#pragma mark - Asset Caching

/*
- (void)resetCachedAssets {
    [self.imageManager stopCachingImagesForAllAssets];
    self.previousPreheatRect = CGRectZero;
}

- (void)updateCachedAssets {
    BOOL isViewVisible = [self isViewLoaded] && [[self view] window] != nil;
    if (!isViewVisible) { return; }
    
    // The preheat window is twice the height of the visible rect.
    CGRect preheatRect = self.collectionView.bounds;
    preheatRect = CGRectInset(preheatRect, 0.0f, -0.5f * CGRectGetHeight(preheatRect));
    
    // Check if the collection view is showing an area that is significantly
    // different to the last preheated area.
    CGFloat delta = ABS(CGRectGetMidY(preheatRect) - CGRectGetMidY(self.previousPreheatRect));
    if (delta > CGRectGetHeight(self.collectionView.bounds) / 3.0f) {
        
        // Compute the assets to start caching and to stop caching.
        NSMutableArray *addedIndexPaths = [NSMutableArray array];
        NSMutableArray *removedIndexPaths = [NSMutableArray array];
        
        [self computeDifferenceBetweenRect:self.previousPreheatRect andRect:preheatRect removedHandler:^(CGRect removedRect) {
            NSArray *indexPaths = [self.collectionView aapl_indexPathsForElementsInRect:removedRect];
            [removedIndexPaths addObjectsFromArray:indexPaths];
        } addedHandler:^(CGRect addedRect) {
            NSArray *indexPaths = [self.collectionView aapl_indexPathsForElementsInRect:addedRect];
            [addedIndexPaths addObjectsFromArray:indexPaths];
        }];
        
        NSArray *assetsToStartCaching = [self assetsAtIndexPaths:addedIndexPaths];
        NSArray *assetsToStopCaching = [self assetsAtIndexPaths:removedIndexPaths];
        
        // Update the assets the PHCachingImageManager is caching.
        [self.imageManager startCachingImagesForAssets:assetsToStartCaching
                                            targetSize:self.assetGridThumbnailSize
                                           contentMode:PHImageContentModeAspectFill
                                               options:nil];
        [self.imageManager stopCachingImagesForAssets:assetsToStopCaching
                                           targetSize:self.assetGridThumbnailSize
                                          contentMode:PHImageContentModeAspectFill
                                              options:nil];
        
        // Store the preheat rect to compare against in the future.
        self.previousPreheatRect = preheatRect;
    }
}

- (void)computeDifferenceBetweenRect:(CGRect)oldRect andRect:(CGRect)newRect removedHandler:(void (^)(CGRect removedRect))removedHandler addedHandler:(void (^)(CGRect addedRect))addedHandler {
    if (CGRectIntersectsRect(newRect, oldRect)) {
        CGFloat oldMaxY = CGRectGetMaxY(oldRect);
        CGFloat oldMinY = CGRectGetMinY(oldRect);
        CGFloat newMaxY = CGRectGetMaxY(newRect);
        CGFloat newMinY = CGRectGetMinY(newRect);
        
        if (newMaxY > oldMaxY) {
            CGRect rectToAdd = CGRectMake(newRect.origin.x, oldMaxY, newRect.size.width, (newMaxY - oldMaxY));
            addedHandler(rectToAdd);
        }
        
        if (oldMinY > newMinY) {
            CGRect rectToAdd = CGRectMake(newRect.origin.x, newMinY, newRect.size.width, (oldMinY - newMinY));
            addedHandler(rectToAdd);
        }
        
        if (newMaxY < oldMaxY) {
            CGRect rectToRemove = CGRectMake(newRect.origin.x, newMaxY, newRect.size.width, (oldMaxY - newMaxY));
            removedHandler(rectToRemove);
        }
        
        if (oldMinY < newMinY) {
            CGRect rectToRemove = CGRectMake(newRect.origin.x, oldMinY, newRect.size.width, (newMinY - oldMinY));
            removedHandler(rectToRemove);
        }
    } else {
        addedHandler(newRect);
        removedHandler(oldRect);
    }
}

- (NSArray *)assetsAtIndexPaths:(NSArray *)indexPaths {
    if (indexPaths.count == 0) { return nil; }
    
    NSMutableArray *assets = [NSMutableArray arrayWithCapacity:indexPaths.count];
    for (NSIndexPath *indexPath in indexPaths) {
        PHAsset *asset = self.assetsFetchResults[indexPath.item];
        [assets addObject:asset];
    }
    
    return assets;
}
*/

#pragma mark - PHPhotoLibraryChangeObserver
- (void)photoLibraryDidChange:(PHChange *)changeInstance {
   //NSLog(@"TFSPhotoSelectGVC photoLibraryDidChange called");
    
    // Check if there are changes to the assets we are showing.
    PHFetchResultChangeDetails *fetchResultChanges = [changeInstance changeDetailsForFetchResult:self.assetsFetchResults];
    PHObjectChangeDetails *collectionChanges = [changeInstance changeDetailsForObject:self.assetCollection];
    
    if (fetchResultChanges == nil) {
       //NSLog(@"fetchResultChanges is nil");
       //NSLog(@"TFSPSGVC photoLibraryDidChange PHFetchResultChangeDetails = %@", fetchResultChanges);
       //NSLog(@"TFSPSGVC photoLibraryDidChange assetCollection ChangeDetails = %@", collectionChanges);
        return;
    }
    
   //NSLog(@"TFSPSGVC photoLibraryDidChange PHFetchResultChangeDetails = %@", fetchResultChanges);
    
   //NSLog(@"TFSPSGVC photoLibraryDidChange assetCollection ChangeDetails = %@", collectionChanges);
    
    /*
     Change notifications may be made on a background queue. Re-dispatch to the
     main queue before acting on the change as we'll be updating the UI.
     */
    dispatch_async(dispatch_get_main_queue(), ^{
        // Get the new fetch result.
        self.assetsFetchResults = [fetchResultChanges fetchResultAfterChanges];
        
        // TODO: update self.assetCollection with changes also
        
       //NSLog(@"self.assetsFetchResults = %@", self.assetsFetchResults);
       //NSLog(@"self.assetsFetchResults.count = %lu", (unsigned long)self.assetsFetchResults.count);
        
        // Check to see if selectedImages have been deleted.
        if ([self invalidSelectedAssets])
        {
            // Pop back a view controller
           //NSLog(@"User or Application has deleted one of the selected assets, and is an asshat.  Popping back to root view controller");
            [self.navigationController popToRootViewControllerAnimated:NO];
            return;
        }
        
        // Check to see if any fetched assets remain if not, pop back
        // Note...this is mainly applicable to bursts
        if (self.assetsFetchResults.count < 1)
        {
           //NSLog(@"User or Application has deleted all of the assets contained in this fetch, and is almost an asshat.  Popping back one view controller");
            [self.navigationController popViewControllerAnimated:NO];
        }
        
        // Special check to see if burst has been "broken up"
        if (self.burstAsset)
        {
           //NSLog(@"Inside TFSPSGVC photoLibararyDidChange inside special check to see if burst has been broken up");
            // if self.burstAsset != nil then we are dealing with bursts
            // get all the bursts in the burst collection
            PHFetchResult *burstCollectionFetch = [PHAsset fetchAssetsInAssetCollection:self.assetCollection options:nil];
           //NSLog(@"burstCollectionFetch : %@", burstCollectionFetch);
           //NSLog(@"self.assetCollection : %@", self.assetCollection);
            // grab any of the remaining items in assetFetchResults
            //PHAsset *testAsset = [self.assetsFetchResults firstObject];
            PHAsset *testAsset;
            for (PHAsset *asset in self.assetsFetchResults)
            {
                if (asset.representsBurst)
                {
                    testAsset = asset;
                }
            }
           //NSLog(@"testAsset : %@", testAsset);
            
            if (!testAsset)
            {
               //NSLog(@"For whatever reason, non of the members of this burst represent the burst.  Popping back to root view controller");
                [self.navigationController popToRootViewControllerAnimated:NO];
            }
            
            // Make sure the remaining assets are still found in the burst collection  //NOTE: THIS WILL FAIL UNLESS THE TEST ASSET is the REPRESENTATIVE BURST
            if (![burstCollectionFetch containsObject:testAsset])
            {
               //NSLog(@"User or application has broken up the selected burst.  Popping back to root view controller");
               //NSLog(@"Specifically: burstCollectionFetch does not containsObject testAsset");
               //NSLog(@"But First, we gonna iterate through all and check manually:");
                for (PHAsset *asset in burstCollectionFetch)
                {
                   //NSLog(@"burstCollectionFetch Asset.LocalID = %@ testAsset.LocalID = %@", asset.localIdentifier, testAsset.localIdentifier);
                   //NSLog(@"burstCollectionFetch Asset.BurstID = %@ testAsset.BurstID = %@", asset.burstIdentifier, testAsset.burstIdentifier);
                   //NSLog(@".....");
                }
                [self.navigationController popToRootViewControllerAnimated:NO];
                return;
            }
        }
        
        UICollectionView *collectionView = self.collectionView;
        
        if (![fetchResultChanges hasIncrementalChanges] || [fetchResultChanges hasMoves]) {
            // Reload the collection view if the incremental diffs are not available
            [collectionView reloadData];
           //NSLog(@"fetchResultChanges is not nil, but not has incremental changes -> reloadData called");
            
        } else {
            /*
             Tell the collection view to animate insertions and deletions if we
             have incremental diffs.
             */
            [collectionView performBatchUpdates:^{
                NSIndexSet *removedIndexes = [fetchResultChanges removedIndexes];
                if ([removedIndexes count] > 0) {
                    [collectionView deleteItemsAtIndexPaths:[removedIndexes aapl_indexPathsFromIndexesWithSection:0]];
                   //NSLog(@"deleting items");
                   //NSLog(@"UICollectionViewSelectedIndexPaths %@", [self.collectionView indexPathsForSelectedItems]);
                }
                
                NSIndexSet *insertedIndexes = [fetchResultChanges insertedIndexes];
                if ([insertedIndexes count] > 0) {
                    [collectionView insertItemsAtIndexPaths:[insertedIndexes aapl_indexPathsFromIndexesWithSection:0]];
                   //NSLog(@"inserting items");
                   //NSLog(@"UICollectionViewSelectedIndexPaths %@", [self.collectionView indexPathsForSelectedItems]);
                }
                
                NSIndexSet *changedIndexes = [fetchResultChanges changedIndexes];
                if ([changedIndexes count] > 0) {
                    [collectionView reloadItemsAtIndexPaths:[changedIndexes aapl_indexPathsFromIndexesWithSection:0]];
                   //NSLog(@"reloading items");
                   //NSLog(@"UICollectionViewSelectedIndexPaths %@", [self.collectionView indexPathsForSelectedItems]);
                }
            } completion:NULL];
        }
        
        //TODO: I think call to purgeInvalidSelectedAssets can be deleted.
        [self purgeInvalidSelectedAssets];
        [collectionView reloadData];
        [self reselectSelectedAssets];
        
    });
}

- (void)purgeInvalidSelectedAssets
{
   //NSLog(@"TFSPhotoSelectGVC purgeInvalidSelectedAssets called");
    
    NSMutableArray *selectedPHAssetsCopy = [self.selectedPHAssets copy];
    for (PHAsset *asset in selectedPHAssetsCopy)
    {
        if (![self.assetsFetchResults containsObject:asset])
        {
            [self.selectedPHAssets removeObject:asset];
        }
    }
    
   //NSLog(@"UICollectionViewSelectedIndexPaths %@", [self.collectionView indexPathsForSelectedItems]);
}

- (Boolean)invalidSelectedAssets
{
   //NSLog(@"TFSPhotoSelectGVC invalidSelectedAssets called");
   //NSLog(@"self.selectedPHAssets.count = %lu", (unsigned long)[self.selectedPHAssets count]);
    
    for (PHAsset *asset in self.selectedPHAssets)
    {
        if (![self.assetsFetchResults containsObject:asset])
        {
           //NSLog(@"invalidSelectedAsset identified.  Returning YES");
            return YES;
        }
       //NSLog(@"invalidSelectedAsset not identified.");
    }
    return NO;
}

- (void)reselectSelectedAssets
{
   //NSLog(@"TFSPhotoSelectGVC reselectSelectedAssets called");
    
    for (PHAsset *asset in self.selectedPHAssets)
    {
        NSUInteger item = [self.assetsFetchResults indexOfObject:asset];
        NSUInteger section = 0;
        NSIndexPath *indexPath = [NSIndexPath indexPathForItem:item inSection:section];
        [self.collectionView selectItemAtIndexPath:indexPath animated:NO scrollPosition:UICollectionViewScrollPositionNone];
       //NSLog(@"indexPath = %@", indexPath);
    }
    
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
        navigationController.delegate = vc;
    }
}

- (UIInterfaceOrientation)navigationControllerPreferredInterfaceOrientationForPresentation:(UINavigationController *)navigationController
{
    return [self preferredInterfaceOrientationForPresentation];
}

#pragma mark - UICollectionViewDelegateFlowLayout
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    //NSLog(@"TFSPhotoSelectGVC sizeForItemAtIndexPath called");
    return self.assetGridSize;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section
{
   //NSLog(@"TFSPhotoSelectGVC minimumInteritemSpacingForSectionAtIndex called");
    return self.collectionViewSpacing;
}

- (CGFloat) collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section
{
   //NSLog(@"TFSPhotoSelectGVC minimumLineSpacingForSectionAtIndex called");
    return self.collectionViewSpacing;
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
       //NSLog(@"Mail services are not available.");
        return;
    }
    // Present mail view controller on screen
    [self presentViewController:mc animated:YES completion:NULL];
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

#pragma mark - UIViewControllerRestoration
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
   //NSLog(@"TFSPhotoSelectGVC viewControllerWithResotrationIdentifierPath called");
    return [[self alloc] init];
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    
   //NSLog(@"TFSPhotoSelectGVC encodeRestorableStateWithCoder called");
    
    // encode assetCollection
    NSString *assetCollectionLocalID = [self.assetCollection localIdentifier];
   //NSLog(@"assetCollectionLocalID = %@", assetCollectionLocalID);
    
    [coder encodeObject:assetCollectionLocalID forKey:@"assetCollectionLocalID"];
    
    // encode burstAsset
    NSString *burstAssetLocalID = [self.burstAsset localIdentifier];
    [coder encodeObject:burstAssetLocalID forKey:@"burstAssetLocalID"];
    
    // encode gridThumbnailSize
    //[coder encodeCGSize:self.assetGridThumbnailSize forKey:@"assetGridThumbnailSize"];
    
    // encode selected PHAssets
    NSArray *selectedLocalIdentifierStrings = [self convertArrayOfAssetsToArrayOfIdentifierStrings:self.selectedPHAssets];
    
    [coder encodeObject:selectedLocalIdentifierStrings forKey:@"selectedAssetStrings"];
    
    // encode collectionView content offset
    CGPoint contentOffset = [self.collectionView contentOffset];
    NSValue *contentOffsetValue = [NSValue valueWithCGPoint:contentOffset];
    [coder encodeObject:contentOffsetValue forKey:@"contentOffset"];
}

- (void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
    
   //NSLog(@"TFSPhotoSelectGVC decodeRestorableStateWithCoder called");
    
    //if inTutorialMode
    if ([TFSStateTracker stateTracker].inTutorialMode)
    {
        //set value for self.assetCollection
        PHAssetCollection *demoCollection = [TFSDemoLoader retrieveDemoCollection];
        self.assetCollection = demoCollection;
        
        //set value for self.assetFetchResults
        PHFetchOptions *fetchOptions = [PHFetchOptions new];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
        PHFetchResult *demoFetchResult = [PHAsset fetchAssetsWithLocalIdentifiers:[[TFSStateTracker stateTracker].demoAssetLocalIDs copy] options:fetchOptions];
        self.assetsFetchResults = demoFetchResult;
        
        //set value for self.selectedAssets
        NSArray *selectedLocalIdentifierStrings = [coder decodeObjectForKey:@"selectedAssetStrings"];
        
        self.selectedPHAssets = [[self convertArrayOfIdentifierStringsToArrayOfAssets:selectedLocalIdentifierStrings] mutableCopy];
        
        // Check that all selectedAssetStrings are still valid selections (ie haven't been deleted)
        // Has to be done this way, because invalid strings won't ever result in a PHAsset in self.selectedPHAssets
        // so a call to [self invalidSelectedAssets] will not catch it
        
        if ([self.selectedPHAssets count] != [selectedLocalIdentifierStrings count])
        {
           //NSLog(@"decodeRestorableState:");
           //NSLog(@"User or Application has deleted one of the selected assets, and is an asshat.  Popping back to root view controller");
            
            // Getting main thread since this is a UI thing and I think decodeRestorable... is called on non-main thread.
            // Doing this got rid of a console message:
            //"http://stackoverflow.com/questions/6809593/unbalanced-calls-to-begin-end-appearance-transitions-for-firstviewcontroller-0"
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.navigationController popToRootViewControllerAnimated:NO];
            });
            return;
        }
        
       //NSLog(@"self.assetsFetchResults = %@", self.assetsFetchResults);
        
        // decode collectionView content offset
       //NSLog(@"setting CollectionView Content Offset");
        NSValue *contentOffsetValue = [coder decodeObjectForKey:@"contentOffset"];
        CGPoint contentOffset = [contentOffsetValue CGPointValue];
        [self.collectionView setContentOffset:contentOffset animated:NO];
        
        //last
        return;
    }
    
    // decode assetCollection
    NSString *assetCollectionLocalID = [coder decodeObjectForKey:@"assetCollectionLocalID"];
   //NSLog(@"assetCollectionLocalID = %@", assetCollectionLocalID);
    
    PHFetchResult *assetCollectionFetchResult = [PHAssetCollection fetchAssetCollectionsWithLocalIdentifiers:@[assetCollectionLocalID] options:nil];
    
    if (assetCollectionFetchResult.count < 1)
    {
       //NSLog(@"No assetCollection was fetched in decodeRestorable...  We have a problem.");
        // Popping to root VC
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.navigationController popToRootViewControllerAnimated:NO];
        });
    }
    self.assetCollection = [assetCollectionFetchResult firstObject];
    
    // decode burstAsset and assetFetchResults
    NSString *burstAssetLocalID = [coder decodeObjectForKey:@"burstAssetLocalID"];
   //NSLog(@"decoded burstAssetLocalID = %@", burstAssetLocalID);
    
    if (burstAssetLocalID)
    {
        // treat as burst
       //NSLog(@"Treating as a burst");
        
        PHFetchOptions *options = [[PHFetchOptions alloc] init];
        options.includeAllBurstAssets = YES;
        options.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
        
        PHFetchResult *burstAssetFetchResult = [PHAsset fetchAssetsWithLocalIdentifiers:@[burstAssetLocalID] options:options];
        
        if (burstAssetFetchResult.count < 1)
        {
           //NSLog(@"No burstAsset was fetched in decodeRestorable... we have a problem.");
            // Popping to previous VC
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.navigationController popToRootViewControllerAnimated:NO];
                //[self.navigationController popViewControllerAnimated:NO];
            });
            return;
        }
        self.burstAsset = [burstAssetFetchResult firstObject];
       //NSLog(@"self.burstAsset = %@", self.burstAsset);
        
        // verify asset is has not been removed from the burst collection
        PHFetchResult *burstFetchResult = [PHAsset fetchAssetsInAssetCollection:self.assetCollection options:nil];
        if (![burstFetchResult containsObject:self.burstAsset])
        {
           //NSLog(@"burstCollection no longer contains selected burstAsset... we have a problem");
            // Poppoing to root VC
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.navigationController popToRootViewControllerAnimated:NO];
                //[self.navigationController popViewControllerAnimated:NO];
            });
            return;
        }
        
        self.assetsFetchResults = [PHAsset fetchAssetsWithBurstIdentifier:self.burstAsset.burstIdentifier options:options];
       //NSLog(@"self.assetsFetchResults = %@", self.assetsFetchResults);
        
    }
    else
    {
        // treat as not burst
       //NSLog(@"Treating as NOT a burst");
        
        PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
        fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
        NSPredicate *excludeBurstPredicate = [NSPredicate predicateWithFormat:@"burstIdentifier == nil"];
        fetchOptions.predicate = excludeBurstPredicate;
        
        self.assetsFetchResults = [PHAsset fetchAssetsInAssetCollection:self.assetCollection options:fetchOptions];
    }
    
    NSArray *selectedLocalIdentifierStrings = [coder decodeObjectForKey:@"selectedAssetStrings"];
    
    self.selectedPHAssets = [[self convertArrayOfIdentifierStringsToArrayOfAssets:selectedLocalIdentifierStrings] mutableCopy];
    
    // Check that all selectedAssetStrings are still valid selections (ie haven't been deleted)
    // Has to be done this way, because invalid strings won't ever result in a PHAsset in self.selectedPHAssets
    // so a call to [self invalidSelectedAssets] will not catch it
    
    if ([self.selectedPHAssets count] != [selectedLocalIdentifierStrings count])
    {
       //NSLog(@"decodeRestorableState:");
       //NSLog(@"User or Application has deleted one of the selected assets, and is an asshat.  Popping back to root view controller");
        
        // Getting main thread since this is a UI thing and I think decodeRestorable... is called on non-main thread.
        // Doing this got rid of a console message:
        //"http://stackoverflow.com/questions/6809593/unbalanced-calls-to-begin-end-appearance-transitions-for-firstviewcontroller-0"
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.navigationController popToRootViewControllerAnimated:NO];
        });
        return;
    }
    
   //NSLog(@"self.assetsFetchResults = %@", self.assetsFetchResults);
    
    // decode collectionView content offset
   //NSLog(@"setting CollectionView Content Offset");
    NSValue *contentOffsetValue = [coder decodeObjectForKey:@"contentOffset"];
    CGPoint contentOffset = [contentOffsetValue CGPointValue];
    [self.collectionView setContentOffset:contentOffset animated:NO];
}

- (NSArray *)convertArrayOfAssetsToArrayOfIdentifierStrings:(NSArray *)arrayOfAssets
{
   //NSLog(@"TFSPhotoSelectGVC convertArrayOfAssetsToArrayOfIdentifierStrings called");
    
    // Create an NSArray of PHAsset localIdentifier strings
    NSMutableArray *assetIdentifiers = [[NSMutableArray alloc] init];
    for (PHAsset *asset in arrayOfAssets)
    {
        [assetIdentifiers addObject:asset.localIdentifier];
    }
    
    return [assetIdentifiers copy];
}

- (NSArray *)convertArrayOfIdentifierStringsToArrayOfAssets:(NSArray *)arrayOfStrings
{
   //NSLog(@"TFSPhotoSelectGVC convertArrayOfIdentifierStringsToArrayOfAssets called");
    
    NSMutableArray *assets = [[NSMutableArray alloc] init];
    
    // If these are burst assets, we must ensure we get all of them
    PHFetchOptions *options = [[PHFetchOptions alloc] init];
    options.includeAllBurstAssets = YES;
    
    PHFetchResult *fetchResult = [PHAsset fetchAssetsWithLocalIdentifiers:arrayOfStrings options:options];
    
   //NSLog(@"count of arrayOfIdentifierStrings = %lu", (unsigned long)[arrayOfStrings count]);
   //NSLog(@"count of resulting fetchResult = %lu", (unsigned long)[fetchResult count]);
    
    for (PHAsset *asset in fetchResult)
    {
        [assets addObject:asset];
    }
    
    return [assets copy];
}

#pragma mark - Tutorial Releated

- (void)setupTooltipsForTutorial
{
   //NSLog(@"%s", __PRETTY_FUNCTION__);
    
    //Grab a visible cell - For some reason using an index path would not put the tool tip anywhere but the upper right corner.
    //I'm not sure how deterministic this method is.
    //NSSortDescriptor *sort = [NSSortDescriptor sortDescriptorWithKey:@"item" ascending:YES];
    //NSArray *sortedVisibleIndexPaths = [[self.collectionView indexPathsForVisibleItems] sortedArrayUsingDescriptors:@[sort]];
    //UICollectionViewCell *targetCell = [self collectionView:self.collectionView cellForItemAtIndexPath:[sortedVisibleIndexPaths objectAtIndex:10]];
    UICollectionViewCell *targetCell = [[self.collectionView visibleCells] objectAtIndex:3];
    
   //NSLog(@"Target cell = %@", targetCell);
    
    // setup array of text for tool tips
    NSMutableArray *tooltipTextArray = [[NSMutableArray alloc] init];
    [tooltipTextArray addObject:@"Use this button to email the developer directly with any feedback or questions."];
    [tooltipTextArray addObject:@"Tap source images to select them for processing.  Select at least four source images. The more the merrier!"];
    [tooltipTextArray addObject:@"This button will process the selected images to produce a Strobic image."];
    
    // setup array of tool tip target view
    NSMutableArray *tooltipTargetArray = [[NSMutableArray alloc] init];
    [tooltipTargetArray addObject:self.emailButton];
    [tooltipTargetArray addObject:targetCell];
    [tooltipTargetArray addObject:self.timeStampBarButton];
    
    // setup array of tool tip arrow direction
    NSMutableArray *tooltipArrowArray = [[NSMutableArray alloc] init];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionUp]];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    
    // call TFSTutorial
    self.tutorial = [[TFSTutorial alloc] init];
    [self.tutorial doTutorial:tooltipTextArray tooltipTargetArray:tooltipTargetArray tooltipArrowArray:tooltipArrowArray
        tooltipPresentingView:self.navigationController.view];
}

@end
