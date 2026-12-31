//
//  countNonBlackPlugInLoader.h
//  countNonBlack
//
//  Created by Nathaniel Costello on 4/16/16.
//  Copyright © 2016 TunafishSandwich. All rights reserved.
//

#import <QuartzCore/CoreImage.h>

@interface countNonBlackPlugInLoader : NSObject <CIPlugInRegistration>

- (BOOL)load:(void *)host;

@end
