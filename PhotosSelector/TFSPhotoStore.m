//
//  TFSPhotoStore.m
//  PhotosSelector
//
//  Created by Nathaniel Costello on 8/6/16.
//  Copyright © 2016 TunaFishSandwich. All rights reserved.
//
//  Note: I had to name this as an mm file after I included TFSUtility.h

#import "TFSPhotoStore.h"
#import <UIKit/UIKit.h>
#import "TFSUtility.h"

@interface TFSPhotoStore ()

@property (nonatomic, strong) NSArray *assets;
@property (nonatomic, strong) PHCachingImageManager *imageManager;
@property (nonatomic, strong) PHImageRequestOptions *requestOptions;

@end

@implementation TFSPhotoStore

+ (instancetype)photoStore
{
    static TFSPhotoStore *photoStore;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        photoStore = [[self alloc] initPrivate];
    });
    
    return photoStore;
}

- (instancetype)init
{
    [NSException raise:@"Singleton" format:@"Use +[TFSPhotoStore photoStore]"];
    return nil;
}

- (instancetype)initPrivate
{
    self = [super init];
    
    if (self)
    {
        _imageManager = [[PHCachingImageManager alloc] init];
        _requestOptions = [[PHImageRequestOptions alloc] init];
        _requestOptions.resizeMode = PHImageRequestOptionsResizeModeExact;
        _requestOptions.deliveryMode = PHImageRequestOptionsDeliveryModeHighQualityFormat;
        _requestOptions.version = PHImageRequestOptionsVersionUnadjusted;
        _requestOptions.synchronous = YES;
        _requestOptions.networkAccessAllowed = YES;
        _requestOptions.progressHandler = ^(double progress, NSError *error, BOOL *stop, NSDictionary *info)
        {
            //NSLog(@"ProgressHandler Progress is at %f", progress);
            //NSLog(@"ProgrossHandler info: %@", info);
            //NSLog(@"ProgressHandler error: %@", error);
            
            if (error)
            {
                [[TFSUtility utility] downloadError:error];
            } else {
                [[TFSUtility utility] downloadProgress:progress];
            }
        };
        
        _assets = [self restoreAssets];
        if (_assets)
        {
            //TODO: Consider calling/unarchiving TFSUtility here
            //NSLog(@"initializing TFSPhotoStore from archive");
            //NSLog(@"self.assets = %@", self.assets);
            _count = _assets.count;
        }
        
        if (!_assets)
        {
            //NSLog(@"initializing TFSPhotoStore fresh");
            _assets = [[NSMutableArray alloc] init];
            [self setPHAssets:nil];
        }
        
        //TODO: May want to cache images and thus purge on mem warnings
        //register with notificaiton center for memory warnings
    }
    
    return self;
}

- (void)setPHAssets:(NSArray *)assets
{
    if (assets)
    {
        // sort the selectedAssets by date;
        NSSortDescriptor *sortDescriptor = [NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES];
        
        NSArray *sortedAssets = [assets sortedArrayUsingDescriptors:@[sortDescriptor]];
        
        //TODO:Delete after troubleshooting
        //NSLog(@"In setPHAssets inside photoStore:");
        //NSLog(@"sortedAssets = %@", sortedAssets);
        //NSLog(@"self.assets = %@", self.assets);
        // Only  update TFSUtility if assets have changed.
        if (![self.assets isEqualToArray:sortedAssets])
        {
            self.assets = sortedAssets;
            self.count = sortedAssets.count;
            
            // Update TFSUtility
            //TODO: Commented just for some testing
            [[TFSUtility utility] update];
        }
        
        // TODO: Test without network access
        //self.requestOptions.networkAccessAllowed = NO;
        
        
    } else {
        self.assets = nil;
        self.count = 0;
    }
}

- (void)cacheImages
{
    [self.imageManager startCachingImagesForAssets:self.assets targetSize:PHImageManagerMaximumSize contentMode:PHImageContentModeDefault options:self.requestOptions];
}

- (CIImage *)scaledImageAtIndex:(NSUInteger)index scaleFactor:(NSNumber *)scaleFactor
{
    //TODO: Conisder requesting image data and bypassing UIImage
    PHAsset *asset = self.assets[index];
    __block UIImage *ima;
    [self.imageManager requestImageForAsset:asset
                                 targetSize:PHImageManagerMaximumSize
                                contentMode:PHImageContentModeDefault
                                    options:self.requestOptions
                              resultHandler:^void(UIImage *image, NSDictionary *info){
                                  ima = image;
                              }];
    
    CIImage *image = [[CIImage alloc] initWithCGImage:ima.CGImage];
    
    // scale
    CIFilter *scaleFilter = [CIFilter filterWithName:@"CILanczosScaleTransform"];
    [scaleFilter setValue:image forKey:kCIInputImageKey];
    [scaleFilter setValue:scaleFactor forKey:kCIInputScaleKey];
    return [scaleFilter valueForKey:kCIOutputImageKey];
    
    //TODO: Evaluate whether there is any releasing or whatnot that should be done
}

- (CIImage *)imageAtIndex:(NSUInteger)index
{
    //TODO: Conisder requesting image data and bypassing UIImage
    PHAsset *asset = self.assets[index];
    __block UIImage *ima;
    [self.imageManager requestImageForAsset:asset
                                 targetSize:PHImageManagerMaximumSize
                                contentMode:PHImageContentModeDefault
                                    options:self.requestOptions
                              resultHandler:^void(UIImage *image, NSDictionary *info){
                                  ima = image;
                                  //NSLog(@"ResultHandler info: %@ ", info);
                              }];
    
    CIImage *ciimage = [[CIImage alloc] initWithCGImage:ima.CGImage];
    return ciimage;
}

- (UIImage *)thumbnailAtIndex:(NSUInteger)index thumbnailSize:(CGSize)size
{
    PHAsset *asset = self.assets[index];
    __block UIImage *ima;
    [self.imageManager requestImageForAsset:asset
                                 targetSize:size
                                contentMode:PHImageContentModeAspectFill
                                    options:nil
                              resultHandler:^void(UIImage *image, NSDictionary *info){
                                  ima = image;
                              }];
    return ima;
}


#pragma mark - Archiving functions
- (NSString *)photoStoreAssetsArchivePath
{
    NSArray *documentDirectories = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    
    NSString *documentDirectory = [documentDirectories firstObject];
    
    return [documentDirectory stringByAppendingPathComponent:@"photoStoreAssets.archive"];
}

- (BOOL)saveAssets
{
    //NSLog(@"TFSPhotoStore saveAssets called");
    //NSLog(@"saveAssets assets = %@", self.assets);
    NSArray *arrayOfAssetStrings = [self convertAssetsToArrayOfStrings];
    
    NSString *path = [self photoStoreAssetsArchivePath];
    
    //Returns YES on success
    return [NSKeyedArchiver archiveRootObject:arrayOfAssetStrings toFile:path];
}

- (NSArray *)restoreAssets
{
    //NSLog(@"TFSPhotoStore restoreAssets called");
    NSString *path = [self photoStoreAssetsArchivePath];
    
    NSArray *arrayOfAssetStrings = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
    //NSLog(@"TFSPhotoStore restoreAssets: unarchived asset strings NSArray = %@", arrayOfAssetStrings);

    if (!arrayOfAssetStrings)
    {
        return nil;
    }
    else
    {
        NSArray *assets = [self convertArrayOfStringsToAssets:arrayOfAssetStrings];
        
        // sort the selectedAssets by date;
        NSSortDescriptor *sortDescriptor = [NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES];
        NSArray *sortedAssets = [assets sortedArrayUsingDescriptors:@[sortDescriptor]];
        
        //NSLog(@"restoreAssets assets = %@", self.assets);
        
        
        return sortedAssets;
    }
}

- (NSArray *)convertAssetsToArrayOfStrings
{
    // Create an NSArray of PHAsset localIdentifier strings
    NSMutableArray *assetIdentifiers = [[NSMutableArray alloc] init];
    for (PHAsset *asset in self.assets)
    {
        [assetIdentifiers addObject:asset.localIdentifier];
    }
    
    return [assetIdentifiers copy];
}

- (NSArray *)convertArrayOfStringsToAssets:(NSArray *)arrayOfStrings
{
    //NSLog(@"TFSPhotoStore convertArrayOfStringsToAssets called");
    
    // If these are burst assets, we must ensure we get all of them
    PHFetchOptions *options = [[PHFetchOptions alloc] init];
    options.includeAllBurstAssets = YES;
    
    PHFetchResult *assetsFetchResult = [PHAsset fetchAssetsWithLocalIdentifiers:arrayOfStrings
                                                                        options:options];
    //NSLog(@"TFSPhotoStore convertArrayOfStringsToAssets: assetsFetchResult = %@", assetsFetchResult);
    
    NSMutableArray *assets = [[NSMutableArray alloc] init];
    
    for (PHAsset *asset in assetsFetchResult)
    {
        [assets addObject:asset];
    }
    
    return [assets copy];
}


@end
