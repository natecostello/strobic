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
    // Initialization code
//    UIView *bgView = [[UIView alloc] initWithFrame:self.bounds];
//    self.backgroundView = bgView;
//    self.backgroundView.backgroundColor = [UIColor clearColor];
//    
//    UIView *selectedBgView = [[UIView alloc] initWithFrame:self.bounds];
//    self.selectedBackgroundView = selectedBgView;
//    self.selectedBackgroundView.backgroundColor = [UIColor blueColor];
    
    //TODO: verify if this is correct (appears to work)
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
