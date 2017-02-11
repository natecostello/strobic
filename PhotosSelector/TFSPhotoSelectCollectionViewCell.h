//
//  TFSPhotoSelectCollectionViewCell.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/24/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "TFSSelectionIndicatorView.h"

@interface TFSPhotoSelectCollectionViewCell : UICollectionViewCell
@property (nonatomic, copy) NSString *representedAssetIdentifier;
@property (weak, nonatomic) IBOutlet UIImageView *thumbnailImage;
@property (weak, nonatomic) IBOutlet TFSSelectionIndicatorView *selectionView;

@end
