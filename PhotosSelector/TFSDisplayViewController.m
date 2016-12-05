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

@interface TFSDisplayViewController () <UIScrollViewDelegate, TFSUtilityProgressUser>

@property (weak, nonatomic) IBOutlet UIProgressView *progressBar;
@property (weak, nonatomic) IBOutlet UIImageView *stampImageView;
@property (weak, nonatomic) IBOutlet UIToolbar *toolBar;
@property (weak, nonatomic) UIBarButtonItem *actionButton;

@property (nonatomic) CIContext *ciContext;

@end

@implementation TFSDisplayViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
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

@end
