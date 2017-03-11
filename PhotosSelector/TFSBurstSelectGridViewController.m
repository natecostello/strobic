//
//  TFSBurstSelectGridViewController.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/18/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSBurstSelectGridViewController.h"
#import "TFSBurstSelectCollectionViewCell.h"
#import "TFSPhotoSelectGridViewController.h"
#import "NSIndexSet+Convenience.h"
#import "UICollectionView+Convenience.h"
#import <MessageUI/MessageUI.h>


@import Photos;

@interface TFSBurstSelectGridViewController () <PHPhotoLibraryChangeObserver, UINavigationControllerDelegate, UICollectionViewDelegateFlowLayout, MFMailComposeViewControllerDelegate>

@property (nonatomic, strong) PHCachingImageManager *imageManager;
@property CGRect previousPreheatRect;
@property CGSize assetGridSize;
@property CGSize assetGridThumbnailSize;
@property CGFloat collectionViewSpacing;
@property PHImageRequestOptions *requestOptions;
@end

@implementation TFSBurstSelectGridViewController

static NSString * const reuseIdentifier = @"BurstSelectCell";
static NSString * const restorationIdentifierString = @"BurstSelectCollectionView";

#pragma mark - ViewController

// This is the designated initializer
- (instancetype)init
{
    NSLog(@"TFSBurstSelectGVC init called");
    self = [super initWithNibName:@"TFSBurstSelectGridViewController" bundle:nil];
    
    if (self)
    {
        //Persitance
        self.restorationIdentifier = NSStringFromClass([self class]);
        self.restorationClass = [self class];
        
        // Maybe some stuff here
        self.imageManager = [[PHCachingImageManager alloc] init];
        
        // Register for photo library changes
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
    NSLog(@"TFSBurstSelectGVC viewDidLoad called");
    // Uncomment the following line to preserve selection between presentations
    // self.clearsSelectionOnViewWillAppear = NO;
    
    // Register cell classes
    //[self.collectionView registerClass:[UICollectionViewCell class] forCellWithReuseIdentifier:reuseIdentifier];
    //[self.collectionView registerClass:[TFSBurstSelectCollectionViewCell class] forCellWithReuseIdentifier:reuseIdentifier];
    
    //Load teh cell Nib file
    UINib *nib = [UINib nibWithNibName:@"TFSBurstSelectCollectionViewCell" bundle:nil];
    
    //Register the cell
    [self.collectionView registerNib:nib forCellWithReuseIdentifier:reuseIdentifier];
    
    // Do any additional setup after loading the view.
    
    // Persistance
    self.collectionView.restorationIdentifier = restorationIdentifierString;
    
    // Determine the size of the thumbnails
    
    // Set the item spacing property
    self.collectionViewSpacing = 1.0;
    
    CGSize screenSize = [TFSBurstSelectGridViewController screenSizeOrientationIndependent];
    NSLog(@"screenSize.width = %f", screenSize.width);
    NSLog(@"screenSize.height = %f", screenSize.height);
    
    CGFloat scale = [UIScreen mainScreen].scale;
    CGFloat screenWidth = screenSize.width;
    CGFloat numColumns = 3.0;
    CGFloat cellWidth = (screenWidth - (numColumns * self.collectionViewSpacing))/numColumns;
    self.assetGridSize = CGSizeMake(cellWidth, cellWidth);
    self.assetGridThumbnailSize = CGSizeMake(cellWidth * scale, cellWidth * scale);
    
    // Set the image fetch options
    self.requestOptions = [[PHImageRequestOptions alloc] init];
    self.requestOptions.deliveryMode = PHImageRequestOptionsDeliveryModeOpportunistic;
    
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    NSLog(@"TFSBurstSelectGVC viewWillAppear called");
    
    // Set the item spacing property
    //self.collectionViewSpacing = 2.0;
    
    // Determine the size of the thumbnails to request from the PHCachingImageManager
    //CGFloat scale = [UIScreen mainScreen].scale;
    //CGRect screenRect = [[UIScreen mainScreen] bounds];
    //CGFloat screenWidth = screenRect.size.width;
    //CGFloat numColumns = 3.0;
    //CGFloat cellWidth = (screenWidth - (numColumns * self.collectionViewSpacing))/numColumns;
    //self.assetGridSize = CGSizeMake(cellWidth, cellWidth);
    //self.assetGridThumbnailSize = CGSizeMake(cellWidth * scale, cellWidth * scale);
    
    //Set up tool bar
    [self.navigationController setToolbarHidden:NO animated:NO]; //Hide the navigation controller toolbar
    
    //CGFloat toolbarHeight = 44;
    
    
    //UIToolbar *toolbar = [[UIToolbar alloc] initWithFrame:CGRectMake(0, self.view.bounds.size.height-toolbarHeight, self.view.bounds.size.width, toolbarHeight)];
    //toolbar.tintColor = self.navigationController.navigationBar.tintColor;
    //toolbar.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
    
    // instantiate spacer and button
    UIBarButtonItem *flexSpacer = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    UIBarButtonItem *emailButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(emailDeveloper:)];
    
    [self setToolbarItems:@[flexSpacer, emailButton] animated:NO];
    
    //toolbar.items = @[flexSpacer, emailButton, flexSpacer];
    //NSLog(@"Toolbar width = %f", toolbar.frame.size.width);
    //NSLog(@"flexSpacer width = %f", flexSpacer.width);
    
    //[self.view addSubview:toolbar];
    //NSLog(@"Subviews = %@", self.view.subviews);
    
    //Set collection view to account for tool bar
    //self.collectionView.contentInset = UIEdgeInsetsMake(0.0, 0.0, toolbarHeight, 0.0);
    
    
    // Set title
    self.title = self.burstCollection.localizedTitle;
    
    // Reinforce this setting to support restoration
    self.navigationController.delegate = self;
    
    //Check to see if there is a visible index Path, if not, then go to the bottom
    NSIndexPath *topPath = [[self.collectionView indexPathsForVisibleItems] firstObject];
    if (!topPath)
    {
        if ([self.collectionView numberOfItemsInSection:0] > 0)
        {
            NSLog(@"Number of items in collectionView = %li", [self.collectionView numberOfItemsInSection:0]);
            NSUInteger lastItemNumber = [self collectionView:self.collectionView numberOfItemsInSection:0] - 1;
            NSIndexPath *lastPath = [NSIndexPath indexPathForItem:lastItemNumber inSection:0];
            NSLog(@"Path for last item = %@", lastPath);
            [self.collectionView scrollToItemAtIndexPath:lastPath atScrollPosition:UICollectionViewScrollPositionTop animated:NO];
        }
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    NSLog(@"TFSBurstSelectGVC viewDidAppear called");
    // Begin caching assets in and around collection view's visible rect.
    //[self updateCachedAssets];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


#pragma mark - Navigation
 
+ (CGSize)screenSizeOrientationIndependent {
    CGSize screenSize = [UIScreen mainScreen].bounds.size;
    return CGSizeMake(MIN(screenSize.width, screenSize.height), MAX(screenSize.width, screenSize.height));
}


#pragma mark <UICollectionViewDataSource>

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}


- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.burstFetchResult.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    TFSBurstSelectCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:reuseIdentifier forIndexPath:indexPath];
    
    // Configure the cell
    PHAsset *asset = self.burstFetchResult[indexPath.item];
    cell.representedAssetIdentifier = asset.localIdentifier;
    
    // Request an image for the asset from the PHCachingImageManager.
    [self.imageManager requestImageForAsset:asset
                                 targetSize:self.assetGridThumbnailSize
                                contentMode:PHImageContentModeAspectFill
                                    options:nil
                              resultHandler:^(UIImage *result, NSDictionary *info) {
                                  // Set the cell's thumbnail image if it's still showing the same asset.
                                  if ([cell.representedAssetIdentifier isEqualToString:asset.localIdentifier]) {
                                      cell.thumbnailImage.image = result;
                                      [cell setNeedsLayout];
                                  }
                              }];
    return cell;
}


-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    PHFetchOptions *options = [[PHFetchOptions alloc] init];
    options.includeAllBurstAssets = YES;
    options.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
    
    PHAsset *asset = self.burstFetchResult[indexPath.item];
    
    PHFetchResult *selectedBurstFetch = [PHAsset fetchAssetsWithBurstIdentifier:asset.burstIdentifier options:options];
    
    TFSPhotoSelectGridViewController *photoSelectGVC = [[TFSPhotoSelectGridViewController alloc] init];
    
    photoSelectGVC.assetsFetchResults = selectedBurstFetch;
    photoSelectGVC.assetCollection = self.burstCollection;
    photoSelectGVC.burstAsset = asset;
    
    //add title
    photoSelectGVC.title = self.burstCollection.localizedTitle;
    
    [self.navigationController pushViewController:photoSelectGVC animated:YES];
    
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    return UIInterfaceOrientationMaskPortrait;
}

#pragma mark <UICollectionViewDelegate>

/*
// Uncomment this method to specify if the specified item should be highlighted during tracking
- (BOOL)collectionView:(UICollectionView *)collectionView shouldHighlightItemAtIndexPath:(NSIndexPath *)indexPath {
	return YES;
}
*/

/*
// Uncomment this method to specify if the specified item should be selected
- (BOOL)collectionView:(UICollectionView *)collectionView shouldSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}
*/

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
    
    //Check if the collection view is showing an area that is significantly
    //different to the last preheated area.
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
                                            targetSize:assetGridThumbnailSize
                                           contentMode:PHImageContentModeAspectFill
                                               options:nil];
        [self.imageManager stopCachingImagesForAssets:assetsToStopCaching
                                           targetSize:assetGridThumbnailSize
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
        PHAsset *asset = self.burstFetchResult[indexPath.item];
        [assets addObject:asset];
    }
    
    return assets;
}
*/

#pragma mark - PHPhotoLibraryChangeObserver
- (void)photoLibraryDidChange:(PHChange *)changeInstance {
    NSLog(@"TFSBurstSelectGVC photoLibraryDidChange called");
    // Check if there are changes to the assets we are showing.
    PHFetchResultChangeDetails *collectionChanges = [changeInstance changeDetailsForFetchResult:self.burstFetchResult];
    if (collectionChanges == nil) {
        NSLog(@"collectionChanges is nil");
        return;
    }
    
    /*
     Change notifications may be made on a background queue. Re-dispatch to the
     main queue before acting on the change as we'll be updating the UI.
     */
    dispatch_async(dispatch_get_main_queue(), ^{
        // Get the new fetch result.
        self.burstFetchResult = [collectionChanges fetchResultAfterChanges];
        
        // Check to see if any fetched assets remain if not, pop back
        if (self.burstFetchResult.count < 1)
        {
            NSLog(@"User or Application has deleted all of the assets contained in this fetch, and is almost an asshat.  Popping back one view controller");
            [self.navigationController popViewControllerAnimated:NO];
        }
        
        UICollectionView *collectionView = self.collectionView;
        
        if (![collectionChanges hasIncrementalChanges] || [collectionChanges hasMoves]) {
            // Reload the collection view if the incremental diffs are not available
            [collectionView reloadData];
            NSLog(@"collectionChanges is not nil, but not has incremental changes -> reloadData called");
            
        } else {
            /*
             Tell the collection view to animate insertions and deletions if we
             have incremental diffs.
             */
            [collectionView performBatchUpdates:^{
                NSIndexSet *removedIndexes = [collectionChanges removedIndexes];
                if ([removedIndexes count] > 0) {
                    [collectionView deleteItemsAtIndexPaths:[removedIndexes aapl_indexPathsFromIndexesWithSection:0]];
                    NSLog(@"deleting items");
                    NSLog(@"UICollectionViewSelectedIndexPaths %@", [self.collectionView indexPathsForSelectedItems]);
                }
                
                NSIndexSet *insertedIndexes = [collectionChanges insertedIndexes];
                if ([insertedIndexes count] > 0) {
                    [collectionView insertItemsAtIndexPaths:[insertedIndexes aapl_indexPathsFromIndexesWithSection:0]];
                    NSLog(@"inserting items");
                    NSLog(@"UICollectionViewSelectedIndexPaths %@", [self.collectionView indexPathsForSelectedItems]);
                }
                
                NSIndexSet *changedIndexes = [collectionChanges changedIndexes];
                if ([changedIndexes count] > 0) {
                    [collectionView reloadItemsAtIndexPaths:[changedIndexes aapl_indexPathsFromIndexesWithSection:0]];
                    NSLog(@"reloading items");
                    NSLog(@"UICollectionViewSelectedIndexPaths %@", [self.collectionView indexPathsForSelectedItems]);
                }
            } completion:NULL];
        }
        [collectionView reloadData];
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

#pragma mark - UICollectionViewDelegateFlowLayout
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    return self.assetGridSize;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section
{
    return self.collectionViewSpacing;
}

- (CGFloat) collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section
{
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
    
    NSString *messageBody = [NSString stringWithFormat:@"Running %@ on a %@.\n\n  [please attach any relevent photos]", osVersion, deviceType];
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

#pragma mark - UIViewControllerRestoration methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    NSLog(@"TFSBurstSelectGVC viewControllerWithRestorationIdentifierPath called");
    return [[self alloc] init];
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    
    NSLog(@"TFSBurstSelectGVC encodeRestorableStateWithCoder called");
    
    // encode assetCollection
    NSString *assetCollectionLocalID = [self.burstCollection localIdentifier];
    [coder encodeObject:assetCollectionLocalID forKey:@"assetCollectionLocalID"];
    
    // encode collectionView content offset
    CGPoint contentOffset = [self.collectionView contentOffset];
    NSValue *contentOffsetValue = [NSValue valueWithCGPoint:contentOffset];
    [coder encodeObject:contentOffsetValue forKey:@"contentOffset"];
    
    NSLog(@"restorabe state of TFSBurstSelectGVC encoded");
}

- (void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
    
    NSLog(@"TFSBurstSelectGVC decodeRestorableStateWithCoder called");
    
    // decode assetCollection
    NSString *assetCollectionLocalID = [coder decodeObjectForKey:@"assetCollectionLocalID"];
    PHFetchResult *assetCollectionFetchResult = [PHAssetCollection fetchAssetCollectionsWithLocalIdentifiers:@[assetCollectionLocalID] options:nil];
    if (assetCollectionFetchResult.count < 1)
    {
        NSLog(@"No burstCollection was fetched in decodeRestorable...  We have a problem.");
        // Popping to root VC
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.navigationController popToRootViewControllerAnimated:NO];
        });
    }
    self.burstCollection = [assetCollectionFetchResult firstObject];
    
    // recreate burstFetchResult
    PHFetchOptions *fetchOptions = [[PHFetchOptions alloc] init];
    fetchOptions.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
    
    self.burstFetchResult = [PHAsset fetchAssetsInAssetCollection:self.burstCollection options:fetchOptions];
    
    // decode collectionView content offset
    NSLog(@"setting CollectionView Content Offset");
    NSValue *contentOffsetValue = [coder decodeObjectForKey:@"contentOffset"];
    CGPoint contentOffset = [contentOffsetValue CGPointValue];
    [self.collectionView setContentOffset:contentOffset animated:NO];
    
    NSLog(@"restorabe state of TFSBurstSelectGVC decoded");
}

@end
