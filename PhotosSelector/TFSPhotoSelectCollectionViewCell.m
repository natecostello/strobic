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
    if (self.isSelected)
    {
        self.selectedLabel.text = @"◉";
    } else {
        self.selectedLabel.text = @"◎";
    }
}

- (void)setSelected:(BOOL)selected
{
    [super setSelected:selected];
    
    if (self.isSelected)
    {
        self.selectedLabel.text = @"◉";
    } else {
        self.selectedLabel.text = @"◎";
    }
}

@end
