//
//  TFSStampViewController.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/31/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSStampViewController.h"
#import "CVWrapper.h"
#import "TFSUtility.h"
#import "TFSUtilityProgressUser.h"
#import "TFSPhotoSelectCollectionViewCell.h"
#import "TFSPhotoStore.h"

@interface TFSStampViewController () <UIScrollViewDelegate, TFSUtilityProgressUser, UICollectionViewDelegate, UICollectionViewDataSource>

@property (weak, nonatomic) IBOutlet UIProgressView *progressBar;

@property (weak, nonatomic) IBOutlet UIImageView *stampImageView;
@property (weak, nonatomic) IBOutlet UIScrollView *stampScrollView;
@property (weak, nonatomic) IBOutlet UIToolbar *toolBar;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *actionButton;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *refreshButton;
@property (weak, nonatomic) IBOutlet UISlider *startTransSlider;
@property (weak, nonatomic) IBOutlet UISlider *endTransSlider;
@property (weak, nonatomic) IBOutlet UISlider *thresholdSlider;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionView;
@property (nonatomic) CGSize gridThumbnailSize;
@property (nonatomic) CIContext *ciContext;

@end

@implementation TFSStampViewController

static NSString * const reuseIdentifier = @"PhotoSelectCell";
static NSString * const collectionViewRestorationIdentifierString = @"StampCollectionView";

#pragma mark - ViewController

// This is the designated initializer
- (instancetype)init
{
    self = [super initWithNibName:@"TFSStampViewController" bundle:nil];
    
    if (self)
    {
        // Persistance
        self.restorationIdentifier = NSStringFromClass([self class]);
        self.restorationClass = [self class];
        
        //Set up ciContext
        NSDictionary *options = @{};
        self.ciContext = [CIContext contextWithOptions:options];
        
        //Expirement with EAGL
        //EAGLContext *myEAGLContext = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES2];
        //NSDictionary *options = @{ kCIContextWorkingColorSpace : [NSNull null] };
        //NSDictionary *options = @{};
        //self.ciContext = [CIContext contextWithEAGLContext:myEAGLContext options:options];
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
    // Note: The below assignments had to happen in viewDidLoad to work
    self.progressBar.hidden = YES;
    self.stampScrollView.delegate = self;
    self.stampScrollView.maximumZoomScale = 10.0;
    self.stampScrollView.minimumZoomScale = 1.0;
    
    //inactivate the action button initially
    self.actionButton.enabled = NO;
    
    //set self as progressUser to TFSUtility
    [TFSUtility utility].progressUser = self;
    
    //set slider values
    self.startTransSlider.value = [[TFSUtility utility].startOpacity floatValue];
    self.endTransSlider.value = [[TFSUtility utility].endOpacity floatValue];
    self.thresholdSlider.value = [[TFSUtility utility].threshold floatValue];
    
    // Set up the collection view
    //TODO: Make sure this is not a strong cycle (should not be since collection view is weak)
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
    
}

- (void)viewWillAppear:(BOOL)animated
{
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
//    long cellCount = [self collectionView:self.collectionView numberOfItemsInSection:0];
//    for (int i = 0; i < cellCount; i++)
//    {
//        NSIndexPath *indexPath = [NSIndexPath indexPathForItem:i inSection:0];
//        NSLog(@"Initial Default Selection in viewDidLoad, indexPath index= %ld, item= %ld", (long)indexPath.section, (long)indexPath.item);
//        [self.collectionView selectItemAtIndexPath:indexPath animated:NO scrollPosition:UICollectionViewScrollPositionNone];
//        [self collectionView:self.collectionView didSelectItemAtIndexPath:indexPath];
//    }
    
    
    // Determine whether valid images are available or need to be recomputed
    if ([TFSUtility utility].validDisplayResolutionImage && [TFSUtility utility].validOutputResolutionImage)
    {
        NSLog(@"validDisplayResolutionImage found in TFSStampVC viewWillAppear!");
        [self showImage];
        self.actionButton.enabled = YES;
    } else {
        [self timeStamp2];
    }
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

// TODO: Figure out if this is the correct place for the call to stamp
- (void)viewDidAppear:(BOOL)animated
{
    //[self timeStamp];
    //[self timeStamp2];
}

// TODO: Figure out if this is the correct place to get rid of references to images
- (void)viewWillDisappear:(BOOL)animated
{
    self.stampImageView.image = nil;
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
//TODO: Eliminate this unused code
- (void)timeStamp
{
    self.progressBar.hidden = NO;
    [self.progressBar setProgress:0.0];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        UIImage *stampedImage = [CVWrapper processWithPhotoStoreTSNoPersistence];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            self.stampImageView.image = stampedImage;
            NSLog(@"Success?");
            self.progressBar.hidden = YES;
            
            //Activate the action button
            self.actionButton.enabled = YES;
            
        });
        
    });
}

- (void)timeStamp2
{
    //TODO: A test to check retain counts (retain count is generally 3)
//    if (self.stampImageView.image)
//    {
//        CFIndex count = CFGetRetainCount(self.stampImageView.image.CGImage);
//        NSLog(@"retain count on cgImage inside timeStamp2= %ld", count);
//    }
    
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
        
        //[utility createDisplayResolutionImage];
        
        //Then do full res
        //[utility createFullResolutionImage];
        
        //Use output resolution Image
        [utility createOutputResolutionImage];
        
//        dispatch_async(dispatch_get_main_queue(), ^{
//            CIImage *ciImage = utility.displayResolutionImage;
//            CGRect extent = ciImage.extent;
//            CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
//            self.stampImageView.image = [[UIImage alloc] initWithCGImage:cgImage];
//            
//            NSLog(@"Success?");
//            [self.activityIndicator stopAnimating];
//            //Activate the action button
//            self.actionButton.enabled = YES;
//            
//        });
        
    });
}

- (void)showImage
{
    //TODO: Hunting leak
    @autoreleasepool {
        //self.stampImageView.image = [TFSUtility utility].displayResolutionImage;
        
        TFSUtility *utility = [TFSUtility utility];
        CIImage *ciImage = utility.displayResolutionImage;
        CGRect extent = ciImage.extent;
        CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
        //CFIndex count = CFGetRetainCount(cgImage);
        //NSLog(@"retain count on cgImage in show image after cgImage creation= %ld", count);
        
        //self.stampImageView.image = [UIImage imageWithCGImage:cgImage];
        //TODO: Testing for leaks
        //TODO: Clean up testing code
        UIImage *test = [UIImage imageWithCGImage:cgImage];
        //count = CFGetRetainCount(cgImage);
        //NSLog(@"retain count on cgImage in show image after assignment to test= %ld", count);
        
        self.stampImageView.image = test;
        
        //count = CFGetRetainCount(cgImage);
        //NSLog(@"retain count on cgImage in show image after assignment to imageView= %ld", count);
        
        test = nil;
        //count = CFGetRetainCount(cgImage);
        //NSLog(@"retain count on cgImage in show image after nil assignment for test= %ld", count);
        CGImageRelease(cgImage);
        //count = CFGetRetainCount(self.stampImageView.image.CGImage);
        //NSLog(@"retain count on cgImage in show image after cgImage release= %ld", count);
        
        self.progressBar.hidden = YES;
    }
}

#pragma mark - Button Actions

- (IBAction)actionButtonPress:(id)sender
{
    @autoreleasepool {
        //UIImage *uiImage = [TFSUtility utility].fullResolutionImage;
        TFSUtility *utility = [TFSUtility utility];
        //CIImage *ciImage = utility.fullResolutionImage;
        CIImage *ciImage = utility.outputResolutionImage;
        
        CGRect extent = ciImage.extent;
        CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
        UIImage *uiImage = [UIImage imageWithCGImage:cgImage];
        CGImageRelease(cgImage);
        UIActivityViewController *activityVC = [[UIActivityViewController alloc] initWithActivityItems:@[uiImage] applicationActivities:nil];
        [self.navigationController presentViewController:activityVC animated:YES completion:^{
            //
        }];
        //TODO: nil uiImage?
    }
    
}

//TODO: This will ultimately be actuated by something other than a toolbarButton (like a button over the image view)
- (IBAction)refreshButtonPress:(id)sender
{
    //TODO: This should be moved to a responder of any slider or selection change.
    self.actionButton.enabled = NO;
    
    //TODO: This will ultimately be context based on whether selected images have changed or just trans/thresh
    
    //If changes in selected images do this
    
    //If only changes to opacity and threshold:
    self.progressBar.hidden = NO;
    [self.progressBar setProgress:0.0];
    [self timeStamp2];
}

#pragma mark - TFSUtilityProgressUser
- (void)progressAt: (float)percentComplete
{
    // This is needed since the message comes from a non-main thread
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.progressBar setProgress:percentComplete];
        NSLog(@"Percent Complete: %f", percentComplete);
    });
}


//TODO: Move/Eliminate unused code
- (void)displayResolutionImageComplete
{
    NSLog(@"TFSStampViewController displayResolutionImageComplete called");
    // This is needed since the message comes from a non-main thread
    //dispatch_async(dispatch_get_main_queue(), ^{
        //[self showDisplayResolutionImage];
    //});
}

//TODO: Move unused code
- (void)fullResolutionImageComplete
{
    // This may speed up responsiveness (it did!)
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showImage];
        self.actionButton.enabled = YES;
    });
}

- (void)outputResolutionImageComplete
{
    NSLog(@"TFSStampViewController outputResolutionImageComplete called");
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showImage];
        self.actionButton.enabled = YES;
    });
}

- (void)unrelatedImages
{
    // Return to main queue  
    dispatch_async(dispatch_get_main_queue(), ^{
        
        NSLog(@"At least one selected image had insufficient relation to others.  Ensure that all selected images are part of the same sequence.");
        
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

#pragma mark - UIViewControllerRestoration protocol methods
+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    return [[self alloc] init];
}

#pragma mark - UICollectionViewDelegate

// Uncomment this method to specify if the specified item should be selected
- (BOOL)collectionView:(UICollectionView *)collectionView shouldSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    NSLog(@"TFSStampVC collectionView:shouldSelectItemAtIndexPath called");
    return YES;
}

- (BOOL)collectionView:(UICollectionView *)collectionView shouldDeselectItemAtIndexPath:(NSIndexPath *)indexPath
{
    NSLog(@"TFSStampVC collectionView:shouldDeselectItemAtIndexPath called");
    return YES;
}


- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    NSLog(@"TFSStampVC collectionView:didSelectItemAtIndexPath called");
    NSInteger index = indexPath.item;
    [[TFSUtility utility] selectImageIndex:index];
}

- (void)collectionView:(UICollectionView *)collectionView didDeselectItemAtIndexPath:(NSIndexPath *)indexPath
{
    NSLog(@"TFSStampVC collectionView:didDeselectItemAtIndexPath called");
    NSInteger index = indexPath.item;
    [[TFSUtility utility] deselectImageIndex:index];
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
    NSLog(@"TFSStampVC numberOfSectionsInCollectionView called");
    return 1;
}


- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    NSLog(@"TFSStampVC collectionView:numberOfItemsInSection called");
    return [TFSUtility utility].imageIndexes.count;
}


- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    NSLog(@"TFSStampVC collectionView:cellForItemAtIndexPath called - indexPath = %ld", (long)indexPath.item);
    
    TFSPhotoSelectCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:reuseIdentifier forIndexPath:indexPath];
    
    // Configure the cell
    NSInteger index = indexPath.item;
    UIImage *thumbnail = [[TFSPhotoStore photoStore] thumbnailAtIndex:index thumbnailSize:self.gridThumbnailSize];
    
    cell.thumbnailImage.image = thumbnail;
    
    // May not be used but in case
    cell.representedAssetIdentifier = [NSString stringWithFormat:@"%ld", (long)index];
    
    return cell;
}

@end
