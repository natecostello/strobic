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

@interface TFSStampViewController () <UIScrollViewDelegate, TFSUtilityProgressUser>

@property (weak, nonatomic) IBOutlet UIProgressView *progressBar;

@property (weak, nonatomic) IBOutlet UIImageView *stampImageView;
@property (weak, nonatomic) IBOutlet UIScrollView *stampScrollView;
@property (weak, nonatomic) IBOutlet UIToolbar *toolBar;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *actionButton;
@property (weak, nonatomic) IBOutlet UIBarButtonItem *refreshButton;
@property (weak, nonatomic) IBOutlet UISlider *startTransSlider;
@property (weak, nonatomic) IBOutlet UISlider *endTransSlider;
@property (weak, nonatomic) IBOutlet UISlider *thresholdSlider;

@property (nonatomic) CIContext *ciContext;

@end

@implementation TFSStampViewController

#pragma mark - ViewController

// This is the designated initializer
- (instancetype)init
{
    self = [super initWithNibName:@"TFSStampViewController" bundle:nil];
    
    if (self)
    {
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
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

// TODO: Figure out if this is the correct place for the call to stamp
- (void)viewDidAppear:(BOOL)animated
{
    //[self timeStamp];
    [self timeStamp2];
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
    self.progressBar.hidden = NO;
    [self.progressBar setProgress:0.0];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        TFSUtility *utility = [TFSUtility utility];
        utility.startOpacity = [NSNumber numberWithFloat:self.startTransSlider.value];
        utility.endOpacity = [NSNumber numberWithFloat:self.endTransSlider.value];
        utility.threshold = [NSNumber numberWithFloat:self.thresholdSlider.value];
        utility.highContrastRegistration = YES;
        
        [utility computeWarpedCorners];
        [utility averageAllImagesForDisplayResolution];
        [utility computeMaxDifferenceForDisplayResolution];
        
        //Then do full res
        [utility averageAllImagesForFullResolution];
        [utility computeMaxDifferenceForFullResolution];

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

- (void)showDisplayResolutionImage
{
//    CIImage *ciImage = [TFSUtility utility].displayResolutionImage;
//    CGRect extent = ciImage.extent;
//    CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
//    self.stampImageView.image = [[UIImage alloc] initWithCGImage:cgImage];
    self.stampImageView.image = [TFSUtility utility].displayResolutionImage;
    
//    NSLog(@"Success?");
    self.progressBar.hidden = YES;
}

#pragma mark - Button Actions

- (IBAction)actionButtonPress:(id)sender
{
    
    //UIImage *image = self.stampImageView.image;
//    CIImage *ciImage = [TFSUtility utility].fullResolutionImage;
//    CGRect extent = ciImage.extent;
//    CGImageRef cgImage = [self.ciContext createCGImage:ciImage fromRect:extent];
//    UIImage *uiImage = [[UIImage alloc] initWithCGImage:cgImage];
    UIImage *uiImage = [TFSUtility utility].fullResolutionImage;
    
    UIActivityViewController *activityVC = [[UIActivityViewController alloc] initWithActivityItems:@[uiImage] applicationActivities:nil];
    
    
    [self.navigationController presentViewController:activityVC animated:YES completion:^{
        //
    }];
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
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        TFSUtility *utility = [TFSUtility utility];
        utility.startOpacity = [NSNumber numberWithFloat:self.startTransSlider.value];
        utility.endOpacity = [NSNumber numberWithFloat:self.endTransSlider.value];
        utility.threshold = [NSNumber numberWithFloat:self.thresholdSlider.value];
        
        [utility computeMaxDifferenceForDisplayResolution];
        
        //Then do full res
        [utility computeMaxDifferenceForFullResolution];

        
    });
    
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

- (void)displayResolutionImageComplete
{
    // This is needed since the message comes from a non-main thread
    dispatch_async(dispatch_get_main_queue(), ^{
        [self showDisplayResolutionImage];
    });
}

- (void)fullResolutionImageComplete
{
    // This may speed up responsiveness (it did!)
    dispatch_async(dispatch_get_main_queue(), ^{
        self.actionButton.enabled = YES;
    });
    
}

@end
