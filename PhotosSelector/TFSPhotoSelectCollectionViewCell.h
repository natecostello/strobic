//
//  TFSPhotoSelectCollectionViewCell.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/24/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface TFSPhotoSelectCollectionViewCell : UICollectionViewCell
@property (weak, nonatomic) NSString *representedAssetIdentifier;
@property (weak, nonatomic) IBOutlet UIImageView *thumbnailImage;
@property (weak, nonatomic) IBOutlet UILabel *selectedLabel;

@end
