//
//  TFSPhotoSelectCollectionViewCell.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 7/24/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//

#import "TFSPhotoSelectCollectionViewCell.h"

@implementation TFSPhotoSelectCollectionViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.selectionView.isSelected = self.isSelected;
}

- (void)setSelected:(BOOL)selected
{
    [super setSelected:selected];
    
    self.selectionView.isSelected = self.isSelected;
    [self.selectionView setNeedsDisplay];
}

@end
