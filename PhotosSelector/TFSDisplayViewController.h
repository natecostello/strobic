//
//  TFSDisplayViewController.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 12/4/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "TFSUtilityProgressUser.h"

@interface TFSDisplayViewController : UIViewController <UIViewControllerRestoration>

@property (weak) id <TFSUtilityProgressUser> progressUser;

@end
