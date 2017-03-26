//
//  TFSStampViewController.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/31/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSStampViewController.h"
#import "TFSUtility.h"
#import "TFSUtilityProgressUser.h"
#import "TFSPhotoSelectCollectionViewCell.h"
#import "TFSPhotoStore.h"
#import "TFSStateTracker.h"
#import "TFSTutorial.h"

@interface TFSStampViewController () <UIScrollViewDelegate, TFSUtilityProgressUser, UICollectionViewDelegate, UICollectionViewDataSource, UINavigationControllerDelegate>

@property (weak, nonatomic) IBOutlet UIProgressView *progressBar;

@property (weak, nonatomic) IBOutlet UIImageView *stampImageView;
@property (weak, nonatomic) IBOutlet UIScrollView *stampScrollView;
@property (weak, nonatomic) IBOutlet UIToolbar *toolBar;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *cancelButton;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *refreshButton;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *doneButton;
@property (weak, nonatomic) IBOutlet UISlider *startTransSlider;
@property (weak, nonatomic) IBOutlet UISlider *endTransSlider;
@property (weak, nonatomic) IBOutlet UISlider *thresholdSlider;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionView;
@property (nonatomic) CGSize gridThumbnailSize;
@property (nonatomic) CIContext *ciContext;
@property (weak, nonatomic) IBOutlet UIView *thresholdView;
@property (weak, nonatomic) IBOutlet UIView *fadeOutView;
@property (weak, nonatomic) IBOutlet UIView *fadeInView;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *timeStampBarButton;

@property (nonatomic, strong) TFSTutorial *tutorial;
//Initial TFSUtility Parameters
@property (nonatomic) NSNumber *savedStartOpacity;
@property (nonatomic) NSNumber *savedEndOpacity;
@property (nonatomic) NSNumber *savedThreshold;
@property (nonatomic) NSArray *savedSelectedImageIndexes;
@end

@implementation TFSStampViewController

static NSString * const reuseIdentifier = @"PhotoSelectCell";
static NSString * const collectionViewRestorationIdentifierString = @"StampCollectionView";

#pragma mark - ViewController

// This is the designated initializer
- (instancetype)init
{
   //NSLog(@"TFSStampViewController init called");
    self = [super initWithNibName:@"TFSStampViewController" bundle:nil];
    
    if (self)
    {
        // Persistance
        self.restorationIdentifier = NSStringFromClass([self class]);
        self.restorationClass = [self class];
        
        //Set up ciContext
        NSDictionary *options = @{};
        self.ciContext = [CIContext contextWithOptions:options];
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
    // Do any additional setup after loading the view from its nib.
   //NSLog(@"TFSStampViewController viewDidLoad called");
    // Note: The below assignments had to happen in viewDidLoad to work
    self.progressBar.hidden = YES;
    self.stampScrollView.delegate = self;
    self.stampScrollView.maximumZoomScale = 10.0;
    self.stampScrollView.minimumZoomScale = 1.0;
    
    //set slider values
    self.startTransSlider.value = [[TFSUtility utility].startOpacity floatValue];
    self.endTransSlider.value = [[TFSUtility utility].endOpacity floatValue];
    self.thresholdSlider.value = [[TFSUtility utility].threshold floatValue];
    
    // Set up the collection view
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    
    // Load the cell Nib file
    UINib *nib = [UINib nibWithNibName:@"TFSPhotoSelectCollectionViewCell" bundle:nil];
    // Register the cell
    [self.collectionView registerNib:nib forCellWithReuseIdentifier:reuseIdentifier];
    // Do any additional setup after loading the view.
    self.collectionView.allowsMultipleSelection = YES;
    // CollectionView Persistance
    self.collectionView.restorationIdentifier = collectionViewRestorationIdentifierString;
    
    //Hidiing 3rd MysterySlider
    [self.thresholdSlider setHidden:YES];
    [self.thresholdView setHidden:YES];
    
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
   //NSLog(@"TFSStampViewController viewWillAppear called");
    
    //set self as progressUser to TFSUtility
    [TFSUtility utility].progressUser = self;
    
    // Determine the size of the thumbnails to request from TFSPhotoStore
    CGFloat scale = [UIScreen mainScreen].scale;
    CGSize cellSize = ((UICollectionViewFlowLayout *)self.collectionView.collectionViewLayout).itemSize;
    self.gridThumbnailSize = CGSizeMake(cellSize.width * scale, cellSize.height * scale);
    
    // Select all selected cells
    // Actually...don't want to do this
    NSArray *selectedIndexes = [TFSUtility utility].selectedImageIndexes;
    for (NSNumber *indexNSNum in selectedIndexes)
    {
        NSInteger index = [indexNSNum integerValue];
        NSIndexPath *indexPath = [NSIndexPath indexPathForItem:index inSection:0];
        [self.collectionView selectItemAtIndexPath:indexPath animated:NO scrollPosition:UICollectionViewScrollPositionNone];
    }
    
    // Save incoming Utility Parameters
    [self saveUtilityParameters];
    
    // Determine whether valid images are available or need to be recomputed
    if ([TFSUtility utility].validDisplayResolutionImage && [TFSUtility utility].validOutputResolutionImage)
    {
       //NSLog(@"validDisplayResolutionImage found in TFSStampVC viewWillAppear!");
        [self showImage];
    } else {
        // This branch should never happen
        [self timeStamp];
    }
    
    self.doneButton.enabled = NO;
    
    self.navigationController.navigationBar.hidden = YES;
    
    // Reinforce this setting to support restoration
    self.navigationController.delegate = self;
    
    //trying to solve problem of calls to cell for item prior to view will appear
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
    // Keep this code last in view Did Appear
    if ([TFSStateTracker stateTracker].inTutorialMode && [TFSStateTracker stateTracker].stampingVCTutorialNotComplete)
    {
        [self setupTooltipsForTutorial];
        [TFSStateTracker stateTracker].stampingVCTutorialNotComplete = NO;
    }
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
   //NSLog(@"TFSStampViewController viewWillDisappear called");
    self.stampImageView.image = nil;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    return UIInterfaceOrientationMaskPortrait;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation
{
   //NSLog(@"%s called", __PRETTY_FUNCTION__);
    return UIInterfaceOrientationPortrait;
}

#pragma mark - Navigation
- (void)insufficientImagesSelected
{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Select Additional Image"
                                                                   message:@"At least four images must be selected to proceed."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *defaultAction = [UIAlertAction actionWithTitle:@"OK"
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction * action) {}];
    
    [alert addAction:defaultAction];
    
    [self presentViewController:alert animated:YES completion:nil];
}
 

#pragma mark - Save and Restore TFSUtility Parameters
- (void)saveUtilityParameters
{
   //NSLog(@"TFSStampViewController saveUtilityParameters called");
    self.savedStartOpacity = [TFSUtility utility].startOpacity;
    self.savedEndOpacity = [TFSUtility utility].endOpacity;
    self.savedThreshold = [TFSUtility utility].threshold;
    self.savedSelectedImageIndexes = [TFSUtility utility].selectedImageIndexes;
}

- (BOOL)unchangedUtilityParameters
{
   //NSLog(@"TFSStampViewController unchangedUtilityParameters called");
    if (self.savedStartOpacity == [TFSUtility utility].startOpacity &&
        self.savedEndOpacity == [TFSUtility utility].endOpacity &&
        self.savedThreshold == [TFSUtility utility].threshold &&
        self.savedSelectedImageIndexes == [TFSUtility utility].selectedImageIndexes)
    {
       //NSLog(@"unchangedUtilityParameters is returning YES");
        return YES;
    }
    
   //NSLog(@"unchangedUtilityParameters is returning NO");
    return NO;
}

- (void)restoreUtilityParameters
{
   //NSLog(@"TFSStampViewController restoreUtilityParameters called");
    [TFSUtility utility].startOpacity = self.savedStartOpacity;
    [TFSUtility utility].endOpacity = self.savedEndOpacity;
    [TFSUtility utility].threshold = self.savedThreshold;
    
    NSArray *indexes = [TFSUtility utility].imageIndexes;
    for (NSNumber *index in indexes)
    {
        [[TFSUtility utility] deselectImageIndex:[index integerValue]];
    }
    
    for (NSNumber *index in self.savedSelectedImageIndexes)
    {
        [[TFSUtility utility] selectImageIndex:[index integerValue]];
    }
}

#pragma mark - ScrollViewDelegate Methods

- (UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView
{
    return self.stampImageView;
}


#pragma mark - Stamping

- (void)timeStamp
{
   //NSLog(@"TFSStampViewController timeStamp called");
    // Clear images
    self.stampImageView.image = nil;
    
    self.progressBar.hidden = NO;
    [self.progressBar setProgress:0.0];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        TFSUtility *utility = [TFSUtility utility];
        utility.startOpacity = [NSNumber numberWithFloat:self.startTransSlider.value];
        utility.endOpacity = [NSNumber numberWithFloat:self.endTransSlider.value];
        utility.threshold = [NSNumber numberWithFloat:self.thresholdSlider.value];
        utility.highContrastRegistration = YES;
        [utility createOutputResolutionImage];
    });
}

- (void)showImage
{
   //NSLog(@"TFSStampViewController showImage called");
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

- (void)showInvertedImage
{
   //NSLog(@"TFSStampViewController showInvertedImage called");
    @autoreleasepool {
        TFSUtility *utility = [TFSUtility utility];
        CIImage *ciImage = utility.displayResolutionImageInverted;
        CGRect extent = ciImage.extent;
        CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
        UIImage *uiImage = [UIImage imageWithCGImage:cgImage];
        self.stampImageView.image = uiImage;
        uiImage = nil;
        CGImageRelease(cgImage);
    }
}

#pragma mark - Button Actions

- (IBAction)cancelButtonPress:(id)sender
{
    // Restore TFSUtility Parameters to those saved upon VC Launch if changed
    // NOTE: Doesn't work if image is selected and deselected because TFSUTility has already invalidated its image.
    if (![self unchangedUtilityParameters])
    {
        [self restoreUtilityParameters];
    }
    // Pop back to previous VC
    //[self.navigationController popViewControllerAnimated:YES];
    [self.presentingViewController dismissViewControllerAnimated:YES completion:^{}];
}

- (IBAction)refreshButtonPress:(id)sender
{
    if ([TFSUtility utility].selectedImageIndexes.count < [[TFSUtility utility].minimumPhotoNumber integerValue])
    {
        [self insufficientImagesSelected];
        return;
    }
    self.cancelButton.enabled = NO;
    self.doneButton.enabled = NO;
    [self timeStamp];
}

- (IBAction)doneButtonPress:(id)sender
{
    //[self.navigationController popViewControllerAnimated:YES];
    [self.presentingViewController dismissViewControllerAnimated:YES completion:^{}];
    
}

- (IBAction)endTransSliderChange:(id)sender {
    self.doneButton.enabled = NO;
    [self showInvertedImage];
}

- (IBAction)startTransSliderChange:(id)sender {
    self.doneButton.enabled = NO;
    [self showInvertedImage];
}

- (IBAction)thresholdSliderChange:(id)sender {
    self.doneButton.enabled = NO;
    [self showInvertedImage];
}

#pragma mark - TFSUtilityProgressUser
- (void)progressAt: (float)percentComplete
{
    // This is needed since the message comes from a non-main thread
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.progressBar setProgress:percentComplete];
       //NSLog(@"Percent Complete: %f", percentComplete);
    });
}


//UNUSED
- (void)displayResolutionImageComplete
{
   //NSLog(@"TFSStampViewController displayResolutionImageComplete called");
}

//UNUSED
- (void)fullResolutionImageComplete
{
   //NSLog(@"TFSStampViewController fullResolutionImageComplete called");
}

- (void)outputResolutionImageComplete
{
   //NSLog(@"TFSStampViewController outputResolutionImageComplete called");
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showImage];
        self.doneButton.enabled = YES;
        self.cancelButton.enabled = YES;
    });
}

- (void)unrelatedImages
{
    // Return to main queue  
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
            [self.progressBar setProgress:0.0];
            
        } else {
            self.progressBar.hidden = NO;
            [self.progressBar setProgress:progress];
        }
        
       //NSLog(@"downloadProgressAt called");
        
        if (![TFSStateTracker stateTracker].userNotifiedOfDownload)
        {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Image Download Required."
                                                                           message:@"At least one selected image had requires iCloud download.  For faster performance use photos stored on local device."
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
        
       //NSLog(@"downloadError called");
        
        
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

#pragma mark - UIViewControllerRestoration protocol methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
   //NSLog(@"TFSStampViewController viewControllerWithRestorationIdentifierPath called");
    return [[self alloc] init];
}

#pragma mark - UICollectionViewDelegate

// Uncomment this method to specify if the specified item should be selected
- (BOOL)collectionView:(UICollectionView *)collectionView shouldSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
   //NSLog(@"TFSStampVC collectionView:shouldSelectItemAtIndexPath called");
    return YES;
}

- (BOOL)collectionView:(UICollectionView *)collectionView shouldDeselectItemAtIndexPath:(NSIndexPath *)indexPath
{
   //NSLog(@"TFSStampVC collectionView:shouldDeselectItemAtIndexPath called");
    return YES;
}


- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
   //NSLog(@"TFSStampVC collectionView:didSelectItemAtIndexPath called");
    NSInteger index = indexPath.item;
    [[TFSUtility utility] selectImageIndex:index];
    [self showInvertedImage];
    self.doneButton.enabled = NO;
}

- (void)collectionView:(UICollectionView *)collectionView didDeselectItemAtIndexPath:(NSIndexPath *)indexPath
{
   //NSLog(@"TFSStampVC collectionView:didDeselectItemAtIndexPath called");
    NSInteger index = indexPath.item;
    [[TFSUtility utility] deselectImageIndex:index];
    [self showInvertedImage];
    self.doneButton.enabled = NO;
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

#pragma mark - UICollectionViewDataSource

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
   //NSLog(@"TFSStampVC numberOfSectionsInCollectionView called");
    return 1;
}


- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
   //NSLog(@"TFSStampVC collectionView:numberOfItemsInSection called");
    return [TFSUtility utility].imageIndexes.count;
}


- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
   //NSLog(@"TFSStampVC collectionView:cellForItemAtIndexPath called - indexPath = %ld", (long)indexPath.item);
    
    if (self.gridThumbnailSize.height == 0 || self.gridThumbnailSize.width == 0)
    {
        // Determine the size of the thumbnails to request from TFSPhotoStore
        CGFloat scale = [UIScreen mainScreen].scale;
        CGSize cellSize = ((UICollectionViewFlowLayout *)self.collectionView.collectionViewLayout).itemSize;
        self.gridThumbnailSize = CGSizeMake(cellSize.width * scale, cellSize.height * scale);
    }
    
    TFSPhotoSelectCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:reuseIdentifier forIndexPath:indexPath];
    
    // Configure the cell
    NSInteger index = indexPath.item;
    //NOTE:  This is one instance were a photo is requested synchronously from the main thread and could hang if photo is remote.
    UIImage *thumbnail = [[TFSPhotoStore photoStore] thumbnailAtIndex:index thumbnailSize:self.gridThumbnailSize];
    cell.thumbnailImage.image = thumbnail;
    
    // May not be used but in case
    cell.representedAssetIdentifier = [NSString stringWithFormat:@"%ld", (long)index];
    
    return cell;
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
    [tooltipTextArray addObject:@"Tap to deselect or reselect source images.  A minimum of four source images is required."];
    [tooltipTextArray addObject:@"This slider will fade in the captured action from more to less transparent."];
    [tooltipTextArray addObject:@"This slider will fade out the captured action from less to more transparent."];
    [tooltipTextArray addObject:@"Use this button to reprocess the Strobic image after changing any settings."];
    
    // setup array of tool tip target view
    NSMutableArray *tooltipTargetArray = [[NSMutableArray alloc] init];
    [tooltipTargetArray addObject:[[self.collectionView visibleCells] firstObject]];
    [tooltipTargetArray addObject:self.fadeInView];
    [tooltipTargetArray addObject:self.fadeOutView];
    [tooltipTargetArray addObject:self.timeStampBarButton];
    
    
    
    
    // setup array of tool tip arrow direction
    NSMutableArray *tooltipArrowArray = [[NSMutableArray alloc] init];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    [tooltipArrowArray addObject:[NSNumber numberWithUnsignedInteger:tooltipArrowDirectionDown]];
    
    // call TFSTutorial
    self.tutorial = [[TFSTutorial alloc] init];
    [self.tutorial doTutorial:tooltipTextArray tooltipTargetArray:tooltipTargetArray tooltipArrowArray:tooltipArrowArray
        tooltipPresentingView:self.view];
}

@end
