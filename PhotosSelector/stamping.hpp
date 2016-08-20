//
//  utilities.hpp
//  time_stamp_cl
//
//  Created by Nathaniel Costello on 2/28/16.
//  Copyright © 2016 tunafish. All rights reserved.
//

#ifndef utilities_hpp
#define utilities_hpp

//#include <stdio.h>
#include <opencv2/opencv.hpp>


typedef struct {
    cv::Point2d bottomLeft;
    cv::Point2d bottomRight;
    cv::Point2d topLeft;
    cv::Point2d topRight;
} CVQuad;

//cv::Mat createKeyImageCanvasFAST(cv::Mat key_image, std::vector<cv::Mat> images);
//cv::Mat createKeyImageCanvas(cv::Mat key_image, std::vector<cv::Mat> images);

//cv::Mat getHomography(cv::Mat key_image, cv::Mat unaligned_image);

//void getHomography(cv::Mat key_image, cv::Mat unaligned_image, cv::Mat& homography, double reprojectionThreshold);

cv::Mat getHomography(cv::Mat descriptors_key_image, std::vector<cv::KeyPoint> keypoints_key_image, cv::Mat descriptors_unal_image, std::vector<cv::KeyPoint> keypoints_unal_image);

void getHomography(cv::Mat descriptors_key_image, std::vector<cv::KeyPoint> keypoints_key_image, cv::Mat descriptors_unal_image, std::vector<cv::KeyPoint> keypoints_unal_image, cv::Mat& homography, double reprojectionThreshold);

std::vector<double> getTransformedDimensions(cv::Mat unaligned_image, cv::Mat homography);

//void computeKeyPointsAndDescriptors_SURF(cv::Mat image, std::vector<cv::KeyPoint>& keypoints, cv::Mat& descriptors);

void computeKeyPointsAndDescriptors_ORB(cv::Mat image, std::vector<cv::KeyPoint>& keypoints, cv::Mat& descriptors);

void computeKeyPointsAndDescriptors_AKAZE(cv::Mat image, std::vector<cv::KeyPoint>& keypoints, cv::Mat& descriptors);

cv::Mat alignImageToKeyImage(cv::Mat key_image, cv::Mat unaligned_image, cv::Mat homography);

cv::Mat computeAverageImage(std::vector<cv::Mat> images);

//cv::Mat computeMaxDiffImage(std::vector<cv::Mat> images);

cv::Mat computeMaxDiffImageOP(std::vector<cv::Mat> images);

cv::Mat computeMaxDiffImageOP(std::vector<cv::Mat> images, int diff_threshold);

cv::Mat computeBorderMask(cv::Mat image);

std::vector<cv::Mat> computeBorderMasks(std::vector<cv::Mat> images);

//std::vector<cv::Mat> compensateExposures(std::vector<cv::Mat> aligned_images, std::vector<cv::Mat> border_masks);

void matchFeatures(cv::Mat descriptors_key_image, cv::Mat descriptors_unal_image, std::vector<cv::DMatch>& matches, double lowe_ratio, int normType);

void matchFeaturesLSH(cv::Mat descriptors_key_image, cv::Mat descriptors_unaligned_image, std::vector<cv::DMatch>& matches, double lowe_ratio, int normType);

void correspondPoints(std::vector<cv::KeyPoint> keypoints_key_image, std::vector<cv::KeyPoint> keypoints_unaligned_image, std::vector<cv::DMatch> matches, std::vector<cv::Point2f>& key_image_points, std::vector<cv::Point2f>& unaligned_image_points);

void resizeImage(cv::Mat image, cv::Mat& image_scaled, double& factor, int working_resolution);

void resizeImage(cv::Mat image, cv::Mat& image_scaled, double factor);


void resizeImages(std::vector<cv::Mat> images, std::vector<cv::Mat>& images_scaled, double factor);

void preprocessImage(cv::Mat image, cv::Mat& image_preprocessed);


void computeCanvasSizeAndOffset(cv::Size key_image_size, std::vector<cv::Size> images_size, std::vector<cv::Mat> images_homographies, cv::Size& canvas_size, double& x_offset, double& y_offset);

void computeTransformedMaxDimensions(cv::Size image_size, cv::Mat homography, double& max_x, double& min_x, double& max_y, double& min_y);

void computeTranslationMatrix(double x_offset, double y_offset, cv::Mat& translation_matrix);

void computeScalingUpMatrix(double factor, cv::Mat& scaleUpMatrix);

void computeScalingDownMatrix(double factor, cv::Mat& scaleDownMatrix);

void computeFullSizeHomography(double factor, cv::Mat scaled_homography, cv::Mat& full_homography);

void computeFullSizeHomography(cv::Mat scale_up_matrix, cv::Mat scale_down_matrix, cv::Mat scaled_homography, cv::Mat& full_homography);


void translateKeyImage(cv::Mat key_image, cv::Mat& dst, cv::Size canvas_size, cv::Mat translation_matrix);

void warpAndTranslateImage(cv::Mat image, cv::Mat& dst, cv::Size canvas_size, cv::Mat homography, cv::Mat translation_matrix);

cv::Mat timeStamp(cv::Mat key_image, std::vector<cv::Mat> images);

// New Stuff!

double calcResizeFactor(int image_resolution, int working_resolution);
cv::Mat resizeImage(cv::Mat image, double factor);
cv::Mat preprocessImage(cv::Mat image);
cv::Mat preprocessImageGrayScale(cv::Mat image);
cv::Mat preprocessImageCLAHE(cv::Mat image);

std::vector<cv::Mat> getHomographies(cv::Mat keyImage, std::vector<cv::Mat> images, float factor);
std::vector<int> calcCanvasSizeAndOffset(cv::Size key_image_size, std::vector<cv::Size> images_size, std::vector<cv::Mat> images_homographies);
cv::Mat calcTranslationMatrix(int x_offset, int y_offset);
cv::Mat translateKeyImage(cv::Mat key_image, cv::Size canvas_size, cv::Mat translation_matrix);
cv::Mat warpAndTranslateImage(cv::Mat image, cv::Size canvas_size, cv::Mat homography, cv::Mat translation_matrix);

std::vector<cv::Point2d> warpCorners(std::vector<cv::Point2d> corners, cv::Mat homography);
CVQuad warpCorners(CVQuad corners, cv::Mat homography);
CVQuad warpCorners(CVQuad corners, CVQuad keyImageCorners, cv::Mat homography);
std::vector<cv::Point2d> convertPointsToLowerLeftOrigin(std::vector<cv::Point2d> corners, double height);
std::vector<cv::Point2d> convertPointsToUpperLeftOrigin(std::vector<cv::Point2d> corners, double  height);




#endif /* utilities_hpp */

//TO DO:  Separate out the matching function from getHomography



//TO DO:  Include parameters for RANSAC in getHomography
//TO DO:  Include constructors for ORB/SURF/AKAZE feature detectors (pass as pointers) (all parameter passing)
//TO DO:  Add masking eroding for the computing of Average



