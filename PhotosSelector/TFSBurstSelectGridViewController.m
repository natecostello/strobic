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


@import Photos;

@interface TFSBurstSelectGridViewController () <PHPhotoLibraryChangeObserver>

@property (nonatomic, strong) PHCachingImageManager *imageManager;
@property CGRect previousPreheatRect;


@end

@implementation TFSBurstSelectGridViewController

static NSString * const reuseIdentifier = @"BurstSelectCell";
static CGSize assetGridThumbnailSize;

#pragma mark - ViewController

// This is the designated initializer
- (instancetype)init
{
    self = [super initWithNibName:@"TFSBurstSelectGridViewController" bundle:nil];
    
    if (self)
    {
        //Persitance
        self.restorationIdentifier = NSStringFromClass([self class]);
        self.restorationClass = [self class];
        
        // Maybe some stuff here
        self.imageManager = [[PHCachingImageManager alloc] init];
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
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    // Determine the size of the thumbnails to request from the PHCachingImageManager
    CGFloat scale = [UIScreen mainScreen].scale;
    CGSize cellSize = ((UICollectionViewFlowLayout *)self.collectionViewLayout).itemSize;
    assetGridThumbnailSize = CGSizeMake(cellSize.width * scale, cellSize.height * scale);
    
    //Check to see if there is a visible index Path, if not, then go to the bottom
    NSIndexPath *topPath = [[self.collectionView indexPathsForVisibleItems] firstObject];
    if (!topPath)
    {
        NSUInteger lastItemNumber = [self collectionView:self.collectionView numberOfItemsInSection:0] - 1;
        NSIndexPath *lastPath = [NSIndexPath indexPathForItem:lastItemNumber inSection:0];
        [self.collectionView scrollToItemAtIndexPath:lastPath atScrollPosition:UICollectionViewScrollPositionTop animated:NO];
    }
    
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    // Begin caching assets in and around collection view's visible rect.
    [self updateCachedAssets];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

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
                                 targetSize:assetGridThumbnailSize
                                contentMode:PHImageContentModeAspectFill
                                    options:nil
                              resultHandler:^(UIImage *result, NSDictionary *info) {
                                  // Set the cell's thumbnail image if it's still showing the same asset.
                                  if ([cell.representedAssetIdentifier isEqualToString:asset.localIdentifier]) {
                                      cell.thumbnailImage.image = result;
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
    
    [self.navigationController pushViewController:photoSelectGVC animated:YES];
    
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
    
    /*
     Check if the collection view is showing an area that is significantly
     different to the last preheated area.
     */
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

//TODO: Add photo library change functions and register this class as a listerner


#pragma mark - UIViewControllerRestoration methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    return [[self alloc] init];
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    NSArray *localIdentifierStrings = [self convertAssetFetchResultToArrayOfStrings:self.burstFetchResult];
    [coder encodeObject:localIdentifierStrings forKey:@"burstFetchResultStrings"];
    
    [super encodeRestorableStateWithCoder:coder];
    
    NSLog(@"restorabe state of TFSBurstSelectGVC encoded");
}

- (void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    NSArray *localIdentifierStrings = [coder decodeObjectForKey:@"burstFetchResultStrings"];
    self.burstFetchResult = [self convertArrayOfStringsToAssetFetchResult:localIdentifierStrings];
    
    [super decodeRestorableStateWithCoder:coder];
    
    NSLog(@"restorabe state of TFSBurstSelectGVC decoded");
}

- (NSArray *)convertAssetFetchResultToArrayOfStrings:(PHFetchResult *)fetchResult
{
    // Create an NSArray of PHAsset localIdentifier strings
    NSMutableArray *assetIdentifiers = [[NSMutableArray alloc] init];
    for (PHAsset *asset in fetchResult)
    {
        [assetIdentifiers addObject:asset.localIdentifier];
    }
    
    return [assetIdentifiers copy];
}

- (PHFetchResult *)convertArrayOfStringsToAssetFetchResult:(NSArray *)arrayOfStrings
{
    return [PHAsset fetchAssetsWithLocalIdentifiers:arrayOfStrings options:nil];
}
@end
