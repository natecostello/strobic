//
//  TFSBurstSelectCollectionViewCell.h
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/20/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface TFSBurstSelectCollectionViewCell : UICollectionViewCell
@property (weak, nonatomic) NSString *representedAssetIdentifier;
@property (weak, nonatomic) IBOutlet UIImageView *thumbnailImage;

@end
