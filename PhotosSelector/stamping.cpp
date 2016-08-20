//
//  utilities.cpp
//  time_stamp_cl
//
//  Created by Nathaniel Costello on 2/28/16.
//  Copyright © 2016 tunafish. All rights reserved.
//

#include "stamping.hpp"

#include <iostream>
//#include <algorithm>
#include <stdio.h>
//#include <opencv2/core.hpp>
//#include <opencv2/imgproc.hpp>
//#include <opencv2/features2d.hpp>
//#include <opencv2/calib3d.hpp>
//#include <opencv2/xfeatures2d.hpp>
//#include "opencv2/highgui.hpp" //only used for troubleshooting
//#include "opencv2/stitching/detail/exposure_compensate.hpp"


using namespace cv;
//using namespace cv::xfeatures2d;

//cv::Mat createKeyImageCanvas(cv::Mat key_image, std::vector<cv::Mat> images)
//{
//    double factor = 0.5;
//    //double factor = 1.0;
//    
//    // scale the key image
//    Mat key_image_scaled;
//    resize(key_image, key_image_scaled, Size(), factor, factor);
//    std::cout << "scaled key_image\n";
//    
//    // scale the remaining images
//    std::vector<Mat> images_scaled;
//    Mat image_scaled;
//    for (Mat img : images){
//        resize(img, image_scaled, Size(), factor, factor);
//        images_scaled.push_back(image_scaled.clone());
//    }
//    
//    // find homagraphy and bounding x y values for each image
//    double min_x = 0;
//    double min_y = 0;
//    double max_x = key_image_scaled.cols;
//    double max_y = key_image_scaled.rows;
//    
//    std::cout << "min_x: " << min_x << " min_y: " << min_y
//    << " max_x: " << max_x << " max_y: " << max_y << '\n';
//    
//    Mat homography_matrix;
//    std::vector<double> aligned_dimensions;
//    
//    // Find bounding canvas dimensions
//    for (Mat img : images_scaled){
//        homography_matrix = getHomography(key_image_scaled, img);
//        
//        if (homography_matrix.empty()) {
//            // TODO: throw an exeption (probably in getHomography)
//            std::cout << "Could not calculate homography";
//        }
//        
//        std::cout << "Untranslated Homography:\n" << homography_matrix << "\n";
//        
//        aligned_dimensions = getTransformedDimensions(img, homography_matrix);
//        
//        // TODO: put this elsewhere
//        int min_x_index = 0; int min_y_index = 1; int max_x_index = 2; int max_y_index = 3;
//        
//        min_x = std::min(min_x, aligned_dimensions[min_x_index]);
//        min_y = std::min(min_y, aligned_dimensions[min_y_index]);
//        max_x = std::max(max_x, aligned_dimensions[max_x_index]);
//        max_y = std::max(max_y, aligned_dimensions[max_y_index]);
//    }
//    
//    std::cout << "min_x: " << min_x << " min_y: " << min_y
//    << " max_x: " << max_x << " max_y: " << max_y << '\n';
//    
//    int margin = 40;
//    int x_total = margin + std::abs(min_x)/factor + max_x/factor + margin;
//    int y_total = margin + std::abs(min_y)/factor + max_y/factor + margin;
//    
//    Mat canvas(y_total, x_total, CV_8UC3, Scalar(0,0,0));
//    std::cout << " canvas initilized\n";
//    
//    // offset key_image into new canvas
//    
//    int x_offset = std::abs(min_x)/factor + margin;
//    int y_offset = std::abs(min_y)/factor + margin;
//    std::cout << " key image offset calculated\n";
//    std::cout << "x_offset " << x_offset << "\n";
//    std::cout << "y_offset " << y_offset << "\n";
//    key_image.copyTo(canvas.rowRange(y_offset, y_offset+key_image.rows).colRange(x_offset, x_offset+key_image.cols));
//    
//    return canvas;
//}

//cv::Mat getHomography(cv::Mat key_image, cv::Mat unaligned_image)
//{
//    //TODO: Proper error handling
//    if (!key_image.data || !unaligned_image.data) {
//        std::cout << " Error reading images\n";
//    }
//    
//    // Get descritors and features
//    std::vector<KeyPoint> keypoints_key_image, keypoints_unal_image;
//    Mat descriptors_key_image, descriptors_unal_image;
//    computeKeyPointsAndDescriptors_SURF(key_image, keypoints_key_image, descriptors_key_image);
//    computeKeyPointsAndDescriptors_SURF(unaligned_image, keypoints_unal_image, descriptors_unal_image);
//    
//    std::vector<DMatch> matches;
//    double lowe_ratio = 0.6;
//    int norm_type = NORM_L2;
//    matchFeatures(descriptors_key_image, descriptors_unal_image, matches, lowe_ratio, norm_type);
//    
//    std::vector<Point2f> points_key_image;
//    std::vector<Point2f> points_unal_image;
//    correspondPoints(keypoints_key_image, keypoints_unal_image, matches, points_key_image, points_unal_image);
//    
//    double RANSAC_threshold = 0.05;  //both 2.0 and 1.0 seem too work pretty well on gandee and mar test cases.  Not sure what effect on timing is (seems similar). (and on ried's test)
//    
//    //This call is tricky.  It was done backwards for part of the python implementation.
//    //The terminology to remember is that unaligned image points are the source, and they are
//    //being mapped to the key image points, which is the destination plane.
//    Mat homography = findHomography(points_unal_image, points_key_image, RANSAC, RANSAC_threshold);
//    
//    return homography;
//}

//void getHomography(cv::Mat key_image, cv::Mat unaligned_image, cv::Mat& homography, double reprojectionThreshold)
//{
//    //TODO: Proper error handling
//    if (!key_image.data || !unaligned_image.data) {
//        std::cout << " Error reading images\n";
//    }
//    
//    // Get descritors and features
//    std::vector<KeyPoint> keypoints_key_image, keypoints_unal_image;
//    Mat descriptors_key_image, descriptors_unal_image;
//    computeKeyPointsAndDescriptors_SURF(key_image, keypoints_key_image, descriptors_key_image);
//    computeKeyPointsAndDescriptors_SURF(unaligned_image, keypoints_unal_image, descriptors_unal_image);
//    
//    std::vector<DMatch> matches;
//    double lowe_ratio = 0.6;
//    int norm_type = NORM_L2;
//    matchFeatures(descriptors_key_image, descriptors_unal_image, matches, lowe_ratio, norm_type);
//    
//    std::vector<Point2f> points_key_image;
//    std::vector<Point2f> points_unal_image;
//    correspondPoints(keypoints_key_image, keypoints_unal_image, matches, points_key_image, points_unal_image);
//    
//    homography = findHomography(points_unal_image, points_key_image, RANSAC, reprojectionThreshold);
//}


cv::Mat getHomography(cv::Mat descriptors_key_image, std::vector<cv::KeyPoint> keypoints_key_image, cv::Mat descriptors_unal_image, std::vector<cv::KeyPoint> keypoints_unal_image)
{
    //TODO: Proper error handling
    
    std::vector<DMatch> matches;
    double lowe_ratio = 0.5;
    int norm_type = NORM_L2;
    matchFeatures(descriptors_key_image, descriptors_unal_image, matches, lowe_ratio, norm_type);
    
    std::vector<Point2f> points_key_image;
    std::vector<Point2f> points_unal_image;
    correspondPoints(keypoints_key_image, keypoints_unal_image, matches, points_key_image, points_unal_image);
    
    double RANSAC_threshold = 1; // this is what I used previously. TODO: should play with it
    //double RANSAC_threshold = 10.0; //
    
    //This call is tricky.  It was done backwards for part of the python implementation.
    //The terminology to remember is that unaligned image points are the source, and they are
    //being mapped to the key image points, which is the destination plane.
    Mat homography = findHomography(points_unal_image, points_key_image, RANSAC, RANSAC_threshold);
    return homography;
}

void getHomography(cv::Mat descriptors_key_image, std::vector<cv::KeyPoint> keypoints_key_image, cv::Mat descriptors_unal_image, std::vector<cv::KeyPoint> keypoints_unal_image, cv::Mat& homography, double reprojectionThreshold)
{
    //TODO: Proper error handling
    
    std::vector<DMatch> matches;
    double lowe_ratio = 0.6;
    int norm_type = NORM_L2;
    matchFeatures(descriptors_key_image, descriptors_unal_image, matches, lowe_ratio, norm_type);
    
    std::vector<Point2f> points_key_image;
    std::vector<Point2f> points_unal_image;
    correspondPoints(keypoints_key_image, keypoints_unal_image, matches, points_key_image, points_unal_image);
    
    homography = findHomography(points_unal_image, points_key_image, RANSAC, reprojectionThreshold);
}

void getHomographyAnalysis(cv::Mat descriptors_key_image, std::vector<cv::KeyPoint> keypoints_key_image, cv::Mat descriptors_unal_image, std::vector<cv::KeyPoint> keypoints_unal_image, cv::Mat& homography, double reprojectionThreshold, cv::Mat& lier_mask)
{
    std::vector<DMatch> matches;
    double lowe_ratio = 0.6;
    int norm_type = NORM_L2;
    matchFeatures(descriptors_key_image, descriptors_unal_image, matches, lowe_ratio, norm_type);
    
    std::vector<Point2f> points_key_image;
    std::vector<Point2f> points_unal_image;
    correspondPoints(keypoints_key_image, keypoints_unal_image, matches, points_key_image, points_unal_image);
    
    homography = findHomography(points_unal_image, points_key_image, RANSAC, reprojectionThreshold, lier_mask);
    
    //test
}



std::vector<double> getTransformedDimensions(cv::Mat unaligned_image, cv::Mat homography)
{
    double x = unaligned_image.cols;
    double y = unaligned_image.rows;
    
    //construct the points that form the unaligned image corners
    Mat base_p1 = (Mat_<double>(3,1) << 0, 0, 1);
    Mat base_p2 = (Mat_<double>(3,1) << x, 0, 1);
    Mat base_p3 = (Mat_<double>(3,1) << 0, y, 1);
    Mat base_p4 = (Mat_<double>(3,1) << x, y, 1);
    
    //process the first point to initialize the maximums and minimums
    //this is accomplished by transforming the point and normalizing it
    //see math behind findHomography in opencv documentation
    std::cout << "corner_vector=\n" << base_p1 << "\n";
    Mat homo_point = homography * base_p1;
    std::cout << "Homograph * corner_vector=\n" << homo_point << "\n";
    double normalized_x = homo_point.at<double>(0,0)/homo_point.at<double>(2,0);
    double normalized_y = homo_point.at<double>(1,0)/homo_point.at<double>(2,0);
    
    double max_x = normalized_x;
    double max_y = normalized_y;
    double min_x = normalized_x;
    double min_y = normalized_y;
    
    //iterate over the remaining corner points obtaining the transformed and normalized points
    //set values for the maximums based on the normalized points
    
    std::vector<Mat> points = {base_p2, base_p3, base_p4};
    
    for (Mat point : points){
        homo_point = homography * point;
        normalized_x = homo_point.at<double>(0,0)/homo_point.at<double>(2,0);
        normalized_y = homo_point.at<double>(1,0)/homo_point.at<double>(2,0);
        
        if (normalized_x > max_x) max_x = normalized_x;
        if (normalized_y > max_y) max_y = normalized_y;
        if (normalized_x < min_x) min_x = normalized_x;
        if (normalized_y < min_y) min_y = normalized_y;
    }
    
    std::vector<double> dimensions = {min_x, min_y, max_x, max_y};
    
    return dimensions;
}

//void computeKeyPointsAndDescriptors_SURF(cv::Mat image, std::vector<cv::KeyPoint>& keypoints, cv::Mat& descriptors)
//{
//    int minHessian = 300; // 400 is recommended value
//    Ptr<SURF> detector = SURF::create();
//    detector->setHessianThreshold(minHessian);
//    detector->detectAndCompute(image, Mat(), keypoints, descriptors);
//    std::cout << " SURF complete\n";
//}

void computeKeyPointsAndDescriptors_ORB(cv::Mat image, std::vector<cv::KeyPoint>& keypoints, cv::Mat& descriptors)
{
    Ptr<ORB> detector = ORB::create();
    detector->detectAndCompute(image, Mat(), keypoints, descriptors);
    std::cout << " ORB complete\n";
}

void computeKeyPointsAndDescriptors_AKAZE(cv::Mat image, std::vector<cv::KeyPoint>& keypoints, cv::Mat& descriptors)
{
    Ptr<AKAZE> detector = AKAZE::create();
    
    detector->setDescriptorSize(256); //default is 0 (128 and 256 both matched faster)
    // Ultimate test 21 images
    // Brute force:
    //  0 -> 9292 ms
    // 32 -> 1334 ms * started to see bad alignment
    // 64 -> 1847 ms
    //128 -> 2898 ms
    //256 -> 5109 ms
    //512 -> ERROR
    // With FlannLSH even accounting for cores wasnt that great + seg fault unpredicable
    
    
    detector->setDescriptorType(AKAZE::DESCRIPTOR_MLDB); //default is MLDB
    detector->setDescriptorChannels(3); //default is 3 (1,2,3)
    detector->setThreshold(0.0004f); //default is 0.001f
    detector->setNOctaves(3); //default is 4
    detector->setNOctaveLayers(4); //default is 4
    detector->setDiffusivity(KAZE::DIFF_PM_G2); //default is PM_G2
    
    detector->detectAndCompute(image, Mat(), keypoints, descriptors);
}



cv::Mat alignImageToKeyImage(cv::Mat key_image, cv::Mat unaligned_image, cv::Mat homography)
{
    Mat aligned_image;
    //warpPerspective(unaligned_image, aligned_image, homography, key_image.size(), INTER_NEAREST);
    warpPerspective(unaligned_image, aligned_image, homography, key_image.size(), INTER_LINEAR);
    
    //    warpPerspective(unaligned_image, aligned_image, homography, key_image.size(), INTER_LINEAR, BORDER_CONSTANT);
    Mat border_mask = computeBorderMask(aligned_image);
    erode(border_mask, border_mask, Mat(), Point(-1, -1), 1, BORDER_CONSTANT, 1);
    
    Mat border_mask_inv;
    bitwise_not(border_mask, border_mask_inv);
    bitwise_and(aligned_image, Mat::zeros(aligned_image.rows, aligned_image.cols, CV_8UC3), aligned_image, border_mask_inv);
    
    return aligned_image;
}

cv::Mat computeAverageImage(std::vector<cv::Mat> images)
{
    
    //create look up table
    Mat lookUpTable(1, 256, CV_8U);
    uchar* p = lookUpTable.ptr();
    for (int i = 0; i < 256; i++) {
        if (i == 0)
            p[i] = 0;
        else
            p[i] = 1;
    }
    //    std::cout << "lookup table created\n";
    // split channels
    Mat non_black_count = Mat::zeros(images[0].rows, images[0].cols, CV_32FC1);
    
    for (Mat image: images){
        
        Mat image_non_zero;
        LUT(image, lookUpTable, image_non_zero);
        
        std::vector<Mat> bgr_channels_non_zero;
        split(image_non_zero, bgr_channels_non_zero);
        
        //        std::cout << "About to add non_zero_channels\n";
        
        Mat composite_non_zero = bgr_channels_non_zero[0] + bgr_channels_non_zero[1] + bgr_channels_non_zero[2];
        
        //        std::cout << "Adding non_zero_channels successful\n";
        
        LUT(composite_non_zero, lookUpTable, composite_non_zero);
        //        std::cout << "LUT on composit_non_zero successful\n";
        //        imwrite("composite_non_zero.png", composite_non_zero * 255);
        
        add(non_black_count, composite_non_zero, non_black_count, noArray(), CV_32FC1);
        // I don't think this is necessary to do on separate channels consider optimizing
        //        std::cout << "one image processed for non_black_count\n";
    }
    
    Mat non_black_count_c3;
    std::vector<Mat> non_black_count_vec = {non_black_count, non_black_count, non_black_count};
    merge(non_black_count_vec, non_black_count_c3);
    
    //    std::cout << "non_black_count channels merged\n";
    //    imwrite("non_black_count_c3.png", non_black_count_c3 * 2000000);
    
    
    Mat image_sum = Mat::zeros(images[0].rows, images[0].cols, CV_32FC3);
    for (Mat image: images){
        add(image_sum, image, image_sum, noArray(), CV_32FC3);
    }
    
    //    std::cout << "images summed\n";
    
    Mat image_average;
    double scale_factor = 1;
    divide(image_sum, non_black_count_c3, image_average, scale_factor, CV_8U);
    
    //    std::cout << "images divided by non_black_count\n";
    
    return image_average;
}




cv::Mat computeMaxDiffImageOP(std::vector<cv::Mat> images, int diff_threshold)
{
    
    int num_images = images.size();
    int max_x = images[0].cols;
    int max_y = images[0].rows;
    
    
    double t;
    t = (double)getTickCount();
    
    Mat average_image = computeAverageImage(images);
    //    imwrite("average_image.png", average_image);
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to average image: " << t << " milliseconds." << '\n';
    
    Mat max_diff_image = average_image.clone();
    
    
    
    // These are about 80MB
    Mat max_diff = Mat::zeros(max_y, max_x, CV_16U);
    Mat zero_mat_U16 = Mat::zeros(max_y, max_x, CV_16U);
    Mat zero_mat_U8 = Mat::zeros(max_y, max_x, CV_8U);
    Mat zero_mat_U8C3 = Mat::zeros(max_y, max_x, CV_8UC3);
    
    for (int i = 0; i < num_images; i++){
        
        
        // create mask for black areas (and inverse mask)
        Mat black_mask = computeBorderMask(images[i]);
        
        // erode
        //erode(black_mask, black_mask, Mat(), Point(-1, -1), 1, BORDER_CONSTANT, 1);
        
        Mat black_mask_inv;
        bitwise_not(black_mask, black_mask_inv);
        //        imwrite("border_mask" + std::to_string(i) + ".png", black_mask);
        
        //        std::cout << "computed border mask\n";
        
        // calcuate image difference from average
        //        Mat image = images[i];
        Mat image_diff_C3 = Mat::zeros(images[i].rows, images[i].cols, CV_16SC3);
        subtract(average_image, images[i], image_diff_C3, black_mask, CV_16SC3);
        //        imwrite("image_diff_C3_pre_abs" + std::to_string(i) + ".png", image_diff_C3*5);
        image_diff_C3 = abs(image_diff_C3);
        //        imwrite("image_diff_C3_" + std::to_string(i) + ".png", image_diff_C3);
        
        //        std::cout << "calculated absolute value of average image minus image\n";
        
        // now have to sum the three channels at each pixel
        // the best way is probably to split and add
        //        Mat b, r, g; //not sure if needed
        //        std::vector<Mat> bgr_vec = {b, r, g}; //not sure if needed
        std::vector<Mat> image_diff_bgr_vec;
        split(image_diff_C3, image_diff_bgr_vec);
        Mat image_diff_C1;
        //Adding black_mask to see what that does (not much)
        add(image_diff_bgr_vec[0], image_diff_bgr_vec[1], image_diff_C1, black_mask, CV_16UC1);
        add(image_diff_bgr_vec[2], image_diff_C1, image_diff_C1, black_mask, CV_16UC1);
        
        
        //image_diff is the sum of the absolute difference in each channel of image from the average image
        //        imwrite("image_diff" + std::to_string(i) + ".png", image_diff_C1 * 255);
        
        //Threshold Expirement:
        Mat diff_threshold_mat = Mat::ones(image_diff_C1.rows, image_diff_C1.cols, CV_16UC1)*diff_threshold;
        //        std::cout << "Completed diff threshold mat construction\n";
        Mat image_diff_threshold;
        compare(image_diff_C1, diff_threshold_mat, image_diff_threshold, CMP_GE);
        
        //        imwrite("image_diff_threshold" + std::to_string(i) + ".png", image_diff_threshold * 255);
        
        //        std::cout << "Completed diff threshold comparison\n";
        
        //Modify image diff by eliminating values below threshold
        Mat image_diff_threshold_inv;
        bitwise_not(image_diff_threshold, image_diff_threshold_inv);
        bitwise_and(image_diff_C1, zero_mat_U16, image_diff_C1, image_diff_threshold_inv);
        
        //        imwrite("image_diff_after_thresh" + std::to_string(i) + ".png", image_diff_C1 * 255);
        
        Mat image_diff_mask;
        compare(image_diff_C1, max_diff, image_diff_mask, CMP_GE);
        //expiremental
        //this below line was critical to making this work
        bitwise_and(image_diff_mask, Mat::zeros(image_diff_mask.rows, image_diff_mask.cols, image_diff_mask.type()), image_diff_mask, black_mask_inv);
        
        //image_diff_mask is a matrix that consists of '1s' at pixel locations where image_diff is greater than max_diff and zero's otherwise.  It is also masked with zeros in areas not covered by image of this iteration
        //        imwrite("image_diff_mask" + std::to_string(i) + ".png", image_diff_mask * 1024);
        //        std::cout << "created image difference mask\n";
        
        Mat max_diff_mask;
        bitwise_not(image_diff_mask, max_diff_mask);
        
        //max_diff_max is the inverse of image_diff_mask
        //        std::cout << "created max difference mask\n";
        
        Mat image_keep;
        //        bitwise_and(images[i], images[i], image_keep, image_diff_mask);
        bitwise_or(images[i], zero_mat_U8C3, image_keep, image_diff_mask);
        //        imwrite("image_keep" + std::to_string(i) + ".png", image_keep);
        // image_keep is the collection of pixels from the image of this iteration that will be carried over going forward.  The correspond to the locations of '1's in image diff mask.
        
        //        std::cout << "extracted image portion to keep\n";
        
        Mat image_diff_keep;
        //        bitwise_and(image_diff, image_diff, image_diff_keep, image_diff_mask);
        bitwise_or(image_diff_C1, zero_mat_U16, image_diff_keep, image_diff_mask); //seems faster than above by about 80 milliseconds
        //        imwrite("image_diff_keep" + std::to_string(i) + ".png", image_diff_keep);
        
        //        std::cout << "extracted image difference portion to keep\n";
        
        Mat max_diff_keep;
        //        bitwise_and(max_diff, max_diff, max_diff_keep, max_diff_mask);
        bitwise_or(max_diff, zero_mat_U16, max_diff_keep, max_diff_mask);
        //        imwrite("max_diff_keep.png", max_diff_keep);
        //        imwrite("max_diff_keep" + std::to_string(i) + ".png", max_diff_keep*1024);
        
        //        std::cout << "extracted max portion to keep\n";
        
        max_diff = image_diff_keep + max_diff_keep;
        //        imwrite("max_diff" + std::to_string(i) + ".png", max_diff * 1024);
        
        //        std::cout << "updated max difference\n";
        
        Mat max_diff_image_keep;
        //        bitwise_and(max_diff_image, max_diff_image, max_diff_image_keep, max_diff_mask);
        bitwise_or(max_diff_image, zero_mat_U8C3, max_diff_image_keep, max_diff_mask);
        
        add(image_keep, max_diff_image_keep, max_diff_image);
        //        imwrite("max_diff_image" + std::to_string(i) + ".png", max_diff_image);
        
        //get rid of trash
        std::cout << "black_mask rc:" << black_mask.u->refcount << "\n";
        black_mask.release();
        
        std::cout << "black_mask_inv rc:" << black_mask_inv.u->refcount << "\n";
        black_mask_inv.release();
        
        std::cout << "image_diff_C3 rc:" << image_diff_C3.u->refcount << "\n";
        image_diff_C3.release();
        
        std::cout << "image_diff_bgr_vec[0] rc:" << image_diff_bgr_vec[0].u->refcount << "\n";
        image_diff_bgr_vec[0].release();
        
        std::cout << "image_diff_bgr_vec[1] rc:" << image_diff_bgr_vec[1].u->refcount << "\n";
        image_diff_bgr_vec[1].release();
        
        std::cout << "image_diff_bgr_vec[2] rc:" << image_diff_bgr_vec[2].u->refcount << "\n";
        image_diff_bgr_vec[2].release();
        
        std::cout << "diff_threshold_mat rc:" << diff_threshold_mat.u->refcount << "\n";
        diff_threshold_mat.release();
        
        std::cout << "image_diff_threshold rc:" << image_diff_threshold.u->refcount << "\n";
        image_diff_threshold.release();
        
        std::cout << "image_diff_threshold_inv rc:" << image_diff_threshold_inv.u->refcount << "\n";
        image_diff_threshold_inv.release();
        
        std::cout << "image_diff_mask rc:" << image_diff_mask.u->refcount << "\n";
        image_diff_mask.release();
        
        std::cout << "max_diff_mask rc:" << max_diff_mask.u->refcount << "\n";
        max_diff_mask.release();
        
        std::cout << "image_keep rc:" << image_keep.u->refcount << "\n";
        image_keep.release();
        
        std::cout << "image_diff_keep rc:" << image_diff_keep.u->refcount << "\n";
        image_diff_keep.release();
        
        std::cout << "max_diff_keep rc:" << max_diff_keep.u->refcount << "\n";
        max_diff_keep.release();
        
        std::cout << "max_diff_image_keep rc:" << max_diff_image_keep.u->refcount << "\n";
        max_diff_image_keep.release();
        
        //analyze not trash:

        std::cout << "size of average_image :" << sizeof(average_image) << "\n";
        std::cout << "size of max_diff_image :" << sizeof(max_diff_image) << "\n";
        std::cout << "size of max_diff :" << sizeof(max_diff) << "\n";
    }
    
    return max_diff_image;
}

cv::Mat computeBorderMask(cv::Mat image){
    Mat image_gray;
    cvtColor(image, image_gray, COLOR_BGR2GRAY);
    
    Mat border_mask;
    threshold(image_gray, border_mask, 1, 255, THRESH_BINARY);
    
    return border_mask;
}

std::vector<cv::Mat> computeBorderMasks(std::vector<cv::Mat> images){
    std::vector<Mat> border_masks;
    
    for (cv::Mat image : images){
        border_masks.push_back(computeBorderMask(image));
    }
    
    return border_masks;
}

//std::vector<cv::Mat> compensateExposures(std::vector<cv::Mat> aligned_images, std::vector<cv::Mat> border_masks)
//{
//    
//    //create vector of upper left points of each image (0,0) in our case
//    std::vector<Point> corners;
//    for (int i = 0; i < aligned_images.size(); i++)
//    {
//        corners.push_back(Point(0,0));
//    }
//    
//    //scale images and border masks
//    
//    std::vector<cv::UMat> aligned_images_umat;
//    std::vector<cv::UMat> border_masks_umat;
//    double factor = 0.125;
//    
//    for (int i = 0; i < aligned_images.size(); i++)
//    {
//        Mat image_scaled;
//        Mat border_mask_scaled;
//        
//        resize(aligned_images[i], image_scaled, Size(), factor, factor);
//        std::cout << "resized image\n";
//        aligned_images_umat.push_back(image_scaled.getUMat(ACCESS_READ));
//        std::cout << "added image UMat to vector\n";
//        border_mask_scaled = computeBorderMask(image_scaled);
//        std::cout << "resized border\n";
//        border_masks_umat.push_back(border_mask_scaled.getUMat(ACCESS_READ));
//        std::cout << "added border UMat to vector\n";
//    }
//    
//    //    for (int i = 0; i < aligned_images.size(); i++)
//    //    {
//    //        aligned_images_umat.push_back(aligned_images[i].getUMat(ACCESS_RW));
//    //        border_masks_umat.push_back(border_masks[i].getUMat(ACCESS_RW));
//    //        imwrite("border_mask" + std::to_string(i) + ".png", border_masks[i]);
//    //        imwrite("aligned_image" + std::to_string(i) + ".png", aligned_images[i]);
//    //
//    //
//    //    }
//    
//    std::cout << "corners.size() " << corners.size() << '\n';
//    std::cout << "aligned_images_umat.size() " << aligned_images_umat.size() << '\n';
//    std::cout << "border_masks_umat.size() " << border_masks_umat.size() << '\n';
//    
//    Ptr<cv::detail::ExposureCompensator> compensator = cv::detail::ExposureCompensator::createDefault(cv::detail::ExposureCompensator::GAIN_BLOCKS);
//    
//    
//    std::cout << "created compensator \n";
//    
//    compensator->feed(corners, aligned_images_umat, border_masks_umat);
//    
//    std::cout << "completed feed \n";
//    
//    //not sure if this is neccessary
//    std::vector<cv::Mat> compensated_images;
//    for (int i; i < aligned_images.size(); i++)
//    {
//        compensator->apply(i, corners[i], aligned_images[i], border_masks[i]);
//        std::cout << "completed iteration :" << i << "\n";
//    }
//    
//    return aligned_images;
//}

void matchFeatures(cv::Mat descriptors_key_image, cv::Mat descriptors_unaligned_image, std::vector<cv::DMatch>& matches, double lowe_ratio, int normType)
{
    //TODO: Proper error handling
    
    // BF Matching using ratio test:
    BFMatcher matcher(normType);
    std::vector<std::vector<DMatch>> matches_vec;
    matcher.knnMatch(descriptors_key_image, descriptors_unaligned_image, matches_vec, 2);  // Find two nearest matches
    
    for (int i = 0; i < matches_vec.size(); ++i)
    {
        // As in Lowe's paper (.8); can be tuned: used .5 in python
        if (matches_vec[i][0].distance < lowe_ratio * matches_vec[i][1].distance)
        {
            matches.push_back(matches_vec[i][0]);
        }
    }
}

void matchFeaturesLSH(cv::Mat descriptors_key_image, cv::Mat descriptors_unaligned_image, std::vector<cv::DMatch>& matches, double lowe_ratio, int normType)
{
    // Flann Matching
    FlannBasedMatcher matcher(new flann::LshIndexParams(11,19,2));
    // 13 image test match time
    //307374 milliseconds for (20,10,2)
    //never finished for      (30,8,2)
    //segmentation fault for  (5,24,2)
    //154777 milliseconds for (10,10,2)
    //10910.3 milliseconds for(10,20,2)
    //segmentation fault for  (10,30,2)
    //segmentation fault for  (10,25,2)
    //segmentation fault for  (10,22,2)
    //8323.96 milliseconds for(10,21,2)
    //9419.01 milliseconds for(11,21,2)
    //7180.26 milliseconds for(9,21,2)
    //6094.65 milliseconds for(8,21,2)
    //5263.25 milliseconds for(7,21,2)
    //segmentation fault for  (6,21,2)
    //segmentation fault for  (7,22,2)
    //6302.33 milliseconds for(7,20,2)
    //8129.4 milliseconds for BRUTEFORCE
    
    // 28 image test match time
    //20082.1 milliseconds for BRUTEFORCE
    //segmentation fault for  (7,21,2)
    //16945.3 milliseconds for(9,21,2)
    //Segmentation fault for  (8,21,2)
    //Segmentation fault for  (9,21,1)
    // note BRUTEFORCE uses all 8 cores LSH uses 1
    
    
    
    
    
    std::vector<std::vector<DMatch>> matches_vec;
    matcher.knnMatch(descriptors_key_image, descriptors_unaligned_image, matches_vec, 2);  // Find two nearest matches
    
    for (int i = 0; i < matches_vec.size(); ++i)
    {
        // As in Lowe's paper (.8); can be tuned: used .5 in python
        if (matches_vec[i][0].distance < lowe_ratio * matches_vec[i][1].distance)
        {
            matches.push_back(matches_vec[i][0]);
        }
    }
}


void correspondPoints(std::vector<cv::KeyPoint> keypoints_key_image, std::vector<cv::KeyPoint> keypoints_unal_image, std::vector<cv::DMatch> matches, std::vector<cv::Point2f>& key_image_points, std::vector<cv::Point2f>& unaligned_image_points)
{
    for (DMatch m : matches){
        key_image_points.push_back(keypoints_key_image[m.queryIdx].pt);
        unaligned_image_points.push_back(keypoints_unal_image[m.trainIdx].pt);
    }
}

double calcResizeFactor(int image_resolution, int working_resolution){
    
    return min(1.0, sqrt(1.0*working_resolution / image_resolution));
}
void resizeImage(cv::Mat image, cv::Mat& image_scaled, double& factor, int working_resolution)
{
    //    std::cout << "IN RESIZEIMAGE (working_resolution)\n";
    //    std::cout << "About to resize one image\n";
    
    //    std::cout << "IN RESIZEIMAGE (working_resolution)\n";
    //    std::cout << "forcing factor to be: 1\n";
    factor = min(1.0, sqrt(1.0*working_resolution / image.size().area()));
    //    factor = 1;
    
    //    std::cout << "IN RESIZEIMAGE (working_resolution)\n";
    //    std::cout << "factor calculated to be: " << factor << "\n";
    
    resize(image, image_scaled, Size(), factor, factor, INTER_LINEAR);
}

void resizeImage(cv::Mat image, cv::Mat& image_scaled, double factor)
{
    //    std::cout << "IN RESIZEIMAGE (factor)\n";
    //    std::cout << "About to resize one image\n";
    
    resize(image, image_scaled, Size(), factor, factor, INTER_LINEAR);
}

cv::Mat resizeImage(cv::Mat image, double factor)
{
    cv::Mat image_scaled;
    resize(image, image_scaled, Size(), factor, factor, INTER_LINEAR);
    return image_scaled;
}

void resizeImages(std::vector<cv::Mat> images, std::vector<cv::Mat>& images_scaled, double factor)
{
    //    std::cout << "IN RESIZEIMAGES\n";
    //    std::cout << "About to resize several images\n";
    
    for (Mat img: images){
        Mat img_scaled;
        resizeImage(img, img_scaled, factor);
        images_scaled.push_back(img_scaled.clone());
    }
}

void preprocessImage(cv::Mat image, cv::Mat& image_preprocessed)
{
    cvtColor(image, image_preprocessed, COLOR_BGR2GRAY);
    
    //equalizeHist(image_preprocessed, image_preprocessed);
    int clahe_clip_limit = 13;
    int clahe_grid_size = 7;
    
    Ptr<CLAHE> clahe = createCLAHE();
    clahe->setClipLimit(clahe_clip_limit);
    clahe->setTilesGridSize(Size(clahe_grid_size,clahe_grid_size));
    clahe->apply(image_preprocessed, image_preprocessed);
    
}

cv::Mat preprocessImage(cv::Mat image)
{
    cvtColor(image, image, COLOR_BGR2GRAY);
    
//    int clahe_clip_limit = 13;
//    int clahe_grid_size = 7;
//    
//    Ptr<CLAHE> clahe = createCLAHE();
//    clahe->setClipLimit(clahe_clip_limit);
//    clahe->setTilesGridSize(Size(clahe_grid_size,clahe_grid_size));
//    clahe->apply(image, image);
    return image;
}

cv::Mat preprocessImageGrayScale(cv::Mat image)
{
    cvtColor(image, image, COLOR_BGR2GRAY);

    return image;
}

cv::Mat preprocessImageCLAHE(cv::Mat image)
{
    int clahe_clip_limit = 13;
    int clahe_grid_size = 7;
    
    Ptr<CLAHE> clahe = createCLAHE();
    clahe->setClipLimit(clahe_clip_limit);
    clahe->setTilesGridSize(Size(clahe_grid_size,clahe_grid_size));
    clahe->apply(image, image);
    return image;
}

void computeCanvasSizeAndOffset(cv::Size key_image_size, std::vector<cv::Size> images_size, std::vector<cv::Mat> images_homographies, cv::Size& canvas_size, double& x_offset, double& y_offset)
{
    
    // find homagraphy and bounding x y values for each image
    double min_x = 0;
    double min_y = 0;
    double max_x = key_image_size.width;//key_image_scaled.cols;
    double max_y = key_image_size.height;//key_image_scaled.rows;
    
    //    std::cout << "min_x: " << min_x << " min_y: " << min_y << " max_x: " << max_x << " max_y: " << max_y << '\n';
    
    std::vector<double> aligned_dimensions;
    
    // Find bounding canvas dimensions
    for (int i = 0; i < images_size.size(); i++){
        double img_max_x;
        double img_min_x;
        double img_max_y;
        double img_min_y;
        computeTransformedMaxDimensions(images_size[i], images_homographies[i], img_max_x, img_min_x, img_max_y, img_min_y);
        
        min_x = std::min(min_x, img_min_x);
        min_y = std::min(min_y, img_min_y);
        max_x = std::max(max_x, img_max_x);
        max_y = std::max(max_y, img_max_y);
    }
    
    //    std::cout << "min_x: " << min_x << " min_y: " << min_y << " max_x: " << max_x << " max_y: " << max_y << '\n';
    
    // Calculate canvas dimensions
    int margin = 40;
    int x_total = margin + std::abs(min_x) + max_x + margin;
    int y_total = margin + std::abs(min_y) + max_y + margin;
    
    canvas_size = Size(x_total, y_total);
    std::cout << "canvas_size: " << canvas_size << "\n";
    //    std::cout << " canvas initilized\n";
    
    // Calculate offset
    x_offset = std::abs(min_x) + margin;
    y_offset = std::abs(min_y) + margin;
    
    //    std::cout << " key image offset calculated\n";
    //    std::cout << "x_offset " << x_offset << "\n";
    //    std::cout << "y_offset " << y_offset << "\n";
}

void computeTransformedMaxDimensions(cv::Size image_size, cv::Mat homography, double& max_x, double& min_x, double& max_y, double& min_y)
{
    double x = image_size.width;
    double y = image_size.height;
    
    //construct the points that form the unaligned image corners
    Mat base_p1 = (Mat_<double>(3,1) << 0, 0, 1);
    Mat base_p2 = (Mat_<double>(3,1) << x, 0, 1);
    Mat base_p3 = (Mat_<double>(3,1) << 0, y, 1);
    Mat base_p4 = (Mat_<double>(3,1) << x, y, 1);
    
    //process the first point to initialize the maximums and minimums
    //this is accomplished by transforming the point and normalizing it
    //see math behind findHomography in opencv documentation
    //    std::cout << "INSIDE computeTransformedMaxDimensions-----\n";
    //    std::cout << "corner_vector=\n" << base_p1 << "\n";
    
    Mat homo_point = homography * base_p1;
    
    //    std::cout << "Homograph * corner_vector=\n" << homo_point << "\n";
    
    double normalized_x = homo_point.at<double>(0,0)/homo_point.at<double>(2,0);
    double normalized_y = homo_point.at<double>(1,0)/homo_point.at<double>(2,0);
    
    double _max_x = normalized_x;
    double _max_y = normalized_y;
    double _min_x = normalized_x;
    double _min_y = normalized_y;
    
    //iterate over the remaining corner points obtaining the transformed and normalized points
    //set values for the maximums based on the normalized points
    
    std::vector<Mat> points = {base_p2, base_p3, base_p4};
    
    for (Mat point : points){
        homo_point = homography * point;
        normalized_x = homo_point.at<double>(0,0)/homo_point.at<double>(2,0);
        normalized_y = homo_point.at<double>(1,0)/homo_point.at<double>(2,0);
        
        if (normalized_x > _max_x) _max_x = normalized_x;
        if (normalized_y > _max_y) _max_y = normalized_y;
        if (normalized_x < _min_x) _min_x = normalized_x;
        if (normalized_y < _min_y) _min_y = normalized_y;
    }
    
    max_x = _max_x;
    min_x = _min_x;
    max_y = _max_y;
    min_y = _min_y;
}

void computeTranslationMatrix(double x_offset, double y_offset, cv::Mat& translation_matrix)
{
    Point2f inputQuad[4];
    Point2f outputQuad[4];
    Point2f shift(x_offset, y_offset);
    
    inputQuad[0] = Point2d(0.0, 0.0);
    inputQuad[1] = Point2d(1.0, 0.0);
    inputQuad[2] = Point2d(0.0, 1.0);
    inputQuad[3] = Point2d(1.0, 1.0);
    
    outputQuad[0] = inputQuad[0] + shift;
    outputQuad[1] = inputQuad[1] + shift;
    outputQuad[2] = inputQuad[2] + shift;
    outputQuad[3] = inputQuad[3] + shift;
    
    translation_matrix = getPerspectiveTransform(inputQuad, outputQuad);
    
    std::cout << "x_offset: " << x_offset << "\n";
    std::cout << "y_offset: " << y_offset << "\n";
    std::cout << "translation matrix:\n" << translation_matrix << "\n";
}

void computeScalingUpMatrix(double factor, cv::Mat& scale_up_matrix)
{
    Point2f inputQuad[4];
    Point2f outputQuad[4];
    
    inputQuad[0] = Point2d(0.0, 0.0);
    inputQuad[1] = Point2d(1.0, 0.0);
    inputQuad[2] = Point2d(0.0, 1.0);
    inputQuad[3] = Point2d(1.0, 1.0);
    
    outputQuad[0] = inputQuad[0] / factor;
    outputQuad[1] = inputQuad[1] / factor;
    outputQuad[2] = inputQuad[2] / factor;
    outputQuad[3] = inputQuad[3] / factor;
    
    scale_up_matrix = getPerspectiveTransform(inputQuad, outputQuad);
}

void computeScalingDownMatrix(double factor, cv::Mat& scale_down_matrix)
{
    Point2f inputQuad[4];
    Point2f outputQuad[4];
    
    inputQuad[0] = Point2d(0.0, 0.0);
    inputQuad[1] = Point2d(1.0, 0.0);
    inputQuad[2] = Point2d(0.0, 1.0);
    inputQuad[3] = Point2d(1.0, 1.0);
    
    outputQuad[0] = inputQuad[0] * factor;
    outputQuad[1] = inputQuad[1] * factor;
    outputQuad[2] = inputQuad[2] * factor;
    outputQuad[3] = inputQuad[3] * factor;
    
    scale_down_matrix = getPerspectiveTransform(inputQuad, outputQuad);
}

void computeFullSizeHomography(double factor, cv::Mat scaled_homography, cv::Mat& full_homography)
{
    Mat up_m;
    Mat down_m;
    computeScalingUpMatrix(factor, up_m);
    computeScalingUpMatrix(factor, up_m);
    full_homography = scaled_homography * down_m;
    full_homography = up_m * full_homography;
}

void computeFullSizeHomography(cv::Mat scale_up_matrix, cv::Mat scale_down_matrix, cv::Mat scaled_homography, cv::Mat& full_homography)
{
    full_homography = scaled_homography * scale_down_matrix;
    full_homography = scale_up_matrix * full_homography;
}


void translateKeyImage(cv::Mat key_image, cv::Mat& dst, cv::Size canvas_size, cv::Mat translation_matrix)
{
    //linear interpolation is default
    warpPerspective(key_image, dst, translation_matrix, canvas_size);
    
    //Trim edge
    Mat border_mask = computeBorderMask(dst);
    erode(border_mask, border_mask, Mat(), Point(-1, -1), 1, BORDER_CONSTANT, 1);
    Mat border_mask_inv;
    bitwise_not(border_mask, border_mask_inv);
    bitwise_and(dst, Mat::zeros(dst.rows, dst.cols, CV_8UC3), dst, border_mask_inv);
}

void warpAndTranslateImage(cv::Mat image, cv::Mat& dst, cv::Size canvas_size, cv::Mat homography, cv::Mat translation_matrix)
{
    Mat tran_homo = translation_matrix * homography;
    warpPerspective(image, dst, tran_homo, canvas_size);
    
    //Trim edge
    Mat border_mask = computeBorderMask(dst);
    erode(border_mask, border_mask, Mat(), Point(-1, -1), 1, BORDER_CONSTANT, 1);
    Mat border_mask_inv;
    bitwise_not(border_mask, border_mask_inv);
    bitwise_and(dst, Mat::zeros(dst.rows, dst.cols, CV_8UC3), dst, border_mask_inv);
}

Mat timeStamp(Mat key_image, std::vector<Mat> images){
    
    // key parameters and settings
    double lowe_ratio = 0.5;
    int norm_type = NORM_HAMMING; //since we are using AKAZE which has binary descriptors
    double repro_threshold = .9;
    
    // get the number of (non key) images
    int num_images = images.size();
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to resize all images\n";
    
    // resize all images to working resolution
    
    double t;
    t = (double)getTickCount();
    
    int working_resolution = 600000; //0.6 megapix
    double factor;
    Mat key_image_scaled;
    std::vector<Mat> images_scaled;
    
    resizeImage(key_image, key_image_scaled, factor, working_resolution);
    resizeImages(images, images_scaled, factor);
    
    std::cout << "scaling factor: " << factor << "\n";
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to resize all images: " << t << " milliseconds." << '\n';
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to preprocess all images\n";
    
    // preprocess all scaled images
    t = (double)getTickCount();
    
    preprocessImage(key_image_scaled, key_image_scaled);
    for (Mat& img_scaled: images_scaled){
        preprocessImage(img_scaled, img_scaled);  //TODO VERIFY THIS WORKS
    }
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to preproc all images: " << t << " milliseconds." << '\n';
    
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to compute features on all images\n";
    
    // detect and compute features for all scaled images
    t = (double)getTickCount();
    
    std::vector<KeyPoint> key_image_keypoints;
    Mat key_image_descriptors;
    
    computeKeyPointsAndDescriptors_AKAZE(key_image_scaled, key_image_keypoints, key_image_descriptors);
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to d&c key image features: " << t << " milliseconds." << '\n';
    
    t = (double)getTickCount();
    
    std::vector<std::vector<KeyPoint>> images_keypoints;
    std::vector<Mat> images_descriptors;
    
    for (Mat img_scaled : images_scaled){               //TODO VERIFY THIS WORKS
        std::vector<KeyPoint> img_scaled_keypoints;
        Mat img_scaled_descriptors;
        computeKeyPointsAndDescriptors_AKAZE(img_scaled, img_scaled_keypoints, img_scaled_descriptors);
        images_keypoints.push_back(img_scaled_keypoints);
        images_descriptors.push_back(img_scaled_descriptors);
    }
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to d&c images features: " << t << " milliseconds." << '\n';
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to match features on all images to key image\n";
    
    // compute matching points for all scaled images to scaled key image
    t = (double)getTickCount();
    
    std::vector<std::vector<DMatch>> images_matches;
    
    for (int i = 0; i < num_images; i++){
        std::vector<DMatch> matches;
        matchFeatures(key_image_descriptors, images_descriptors[i], matches, lowe_ratio, norm_type);
        //        matchFeaturesLSH(key_image_descriptors, images_descriptors[i], matches, lowe_ratio, norm_type);
        images_matches.push_back(matches);
    }
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to match all features: " << t << " milliseconds." << '\n';
    
    t = (double)getTickCount();
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to correspond matched features between all images and key image\n";
    
    // correspond points for all scaled images to scaled key image
    std::vector<std::vector<Point2f>> images_corr_points_key_image;
    std::vector<std::vector<Point2f>> images_corr_points_image;
    
    for (int i = 0; i < num_images; i++){
        std::vector<Point2f> corr_points_key_image;
        std::vector<Point2f> corr_points_image;
        correspondPoints(key_image_keypoints, images_keypoints[i], images_matches[i], corr_points_key_image, corr_points_image);
        images_corr_points_key_image.push_back(corr_points_key_image);
        images_corr_points_image.push_back(corr_points_image);
    }
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to compute homographies between all images and key image\n";
    
    // compute homographies for all scaled images to scaled key image
    std::vector<Mat> images_scaled_homographies;
    
    for (int i = 0; i < num_images; i++){
        Mat img_homography;
        img_homography = findHomography(images_corr_points_image[i], images_corr_points_key_image[i], RANSAC, repro_threshold);
        images_scaled_homographies.push_back(img_homography);
    }
    
    // compute homographies for all full size images to full size key image
    std::vector<Mat> images_homographies;
    Mat up_matrix;
    Mat down_matrix;
    
    computeScalingUpMatrix(factor, up_matrix);
    computeScalingDownMatrix(factor, down_matrix);
    
    for (int i = 0; i < num_images; i++){
        Mat full_homography;
        computeFullSizeHomography(up_matrix, down_matrix, images_scaled_homographies[i], full_homography);
        std::cout << "Homography: \n" << full_homography << "\n";
        images_homographies.push_back(full_homography);
    }
    
    // gather sizes of key image and images
    Size key_image_size = key_image.size();
    std::vector<Size> images_size;
    
    for (int i = 0; i < num_images; i++){
        images_size.push_back(images[i].size());
    }
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to compute canvas size and offsets\n";
    
    // compute canvas size and key image offsets
    Size canvas_size;
    double x_offset;
    double y_offset;
    
    computeCanvasSizeAndOffset(key_image_size, images_size, images_homographies, canvas_size, x_offset, y_offset);
    
    // compute translation matrix
    Mat translation_matrix;
    computeTranslationMatrix(x_offset, y_offset, translation_matrix);
    
    // place key image on canvas
    Mat key_image_canvas;
    translateKeyImage(key_image, key_image_canvas, canvas_size, translation_matrix);
    
    
    // warp and offset other images -> aligned images
    std::vector<cv::Mat> images_canvas;
    for (int i = 0; i < num_images; i++){
        Mat img_aligned;
        warpAndTranslateImage(images[i], img_aligned, canvas_size, images_homographies[i], translation_matrix);
        images_canvas.push_back(img_aligned);
    }
    
    // continue process
    images_canvas.push_back(key_image_canvas);
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time for remainder before computeMaxDiff: " << t << " milliseconds." << '\n';
    
    
    t = (double)getTickCount();
    
    Mat final_image = computeMaxDiffImageOP(images_canvas, 30);
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to computeMaxDiff: " << t << " milliseconds." << '\n';
    
//    imwrite("test.png", final_image);
    
    
    return final_image;
}

std::vector<cv::Mat> getHomographies(cv::Mat key_image_scaled, std::vector<cv::Mat> images_scaled, float factor)
{
    // compute keypoints and descriptors
    // perform feature matching
    // correspond points
    // find homography
    //return;
    // detect and compute features for all scaled images
    
    // key parameters and settings
    double lowe_ratio = 0.5;
    int norm_type = NORM_HAMMING; //since we are using AKAZE which has binary descriptors
    double repro_threshold = .9;
    
    // get the number of (non key) images
    int num_images = images_scaled.size();
    
    float t;
    t = (double)getTickCount();
    
    std::vector<KeyPoint> key_image_keypoints;
    Mat key_image_descriptors;
    
    computeKeyPointsAndDescriptors_AKAZE(key_image_scaled, key_image_keypoints, key_image_descriptors);
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to d&c key image features: " << t << " milliseconds." << '\n';
    
    t = (double)getTickCount();
    
    std::vector<std::vector<KeyPoint>> images_keypoints;
    std::vector<Mat> images_descriptors;
    
    for (Mat img_scaled : images_scaled){               //TODO VERIFY THIS WORKS
        std::vector<KeyPoint> img_scaled_keypoints;
        Mat img_scaled_descriptors;
        computeKeyPointsAndDescriptors_AKAZE(img_scaled, img_scaled_keypoints, img_scaled_descriptors);
        images_keypoints.push_back(img_scaled_keypoints);
        images_descriptors.push_back(img_scaled_descriptors);
    }
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to d&c images features: " << t << " milliseconds." << '\n';
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to match features on all images to key image\n";
    
    // compute matching points for all scaled images to scaled key image
    t = (double)getTickCount();
    
    std::vector<std::vector<DMatch>> images_matches;
    
    for (int i = 0; i < num_images; i++){
        std::vector<DMatch> matches;
        matchFeatures(key_image_descriptors, images_descriptors[i], matches, lowe_ratio, norm_type);
        //        matchFeaturesLSH(key_image_descriptors, images_descriptors[i], matches, lowe_ratio, norm_type);
        images_matches.push_back(matches);
    }
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to match all features: " << t << " milliseconds." << '\n';
    
    t = (double)getTickCount();
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to correspond matched features between all images and key image\n";
    
    // correspond points for all scaled images to scaled key image
    std::vector<std::vector<Point2f>> images_corr_points_key_image;
    std::vector<std::vector<Point2f>> images_corr_points_image;
    
    for (int i = 0; i < num_images; i++){
        std::vector<Point2f> corr_points_key_image;
        std::vector<Point2f> corr_points_image;
        correspondPoints(key_image_keypoints, images_keypoints[i], images_matches[i], corr_points_key_image, corr_points_image);
        images_corr_points_key_image.push_back(corr_points_key_image);
        images_corr_points_image.push_back(corr_points_image);
    }
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to compute homographies between all images and key image\n";
    
    // compute homographies for all scaled images to scaled key image
    std::vector<Mat> images_scaled_homographies;
    
    for (int i = 0; i < num_images; i++){
        Mat img_homography;
        img_homography = findHomography(images_corr_points_image[i], images_corr_points_key_image[i], RANSAC, repro_threshold);
        images_scaled_homographies.push_back(img_homography);
    }
    
    // compute homographies for all full size images to full size key image
    std::vector<Mat> images_homographies;
    Mat up_matrix;
    Mat down_matrix;
    
    computeScalingUpMatrix(factor, up_matrix);
    computeScalingDownMatrix(factor, down_matrix);
    
    for (int i = 0; i < num_images; i++){
        Mat full_homography;
        computeFullSizeHomography(up_matrix, down_matrix, images_scaled_homographies[i], full_homography);
        images_homographies.push_back(full_homography);
    }
    
    return images_homographies;
    
}

std::vector<int> calcCanvasSizeAndOffset(cv::Size key_image_size, std::vector<cv::Size> images_size, std::vector<cv::Mat> images_homographies)
{
    int margin = 40;
    
    // find homagraphy and bounding x y values for each image
    double min_x = 0;
    double min_y = 0;
    double max_x = key_image_size.width;//key_image_scaled.cols;
    double max_y = key_image_size.height;//key_image_scaled.rows;
    
    std::vector<double> aligned_dimensions;
    
    // Find bounding canvas dimensions
    for (int i = 0; i < images_size.size(); i++){
        double img_max_x;
        double img_min_x;
        double img_max_y;
        double img_min_y;
        computeTransformedMaxDimensions(images_size[i], images_homographies[i], img_max_x, img_min_x, img_max_y, img_min_y);
        
        min_x = std::min(min_x, img_min_x);
        min_y = std::min(min_y, img_min_y);
        max_x = std::max(max_x, img_max_x);
        max_y = std::max(max_y, img_max_y);
    }
    
    // Calculate canvas dimensions
    int x_size = margin + std::abs(min_x) + max_x + margin;
    int y_size = margin + std::abs(min_y) + max_y + margin;
    
    // Calculate offset
    int x_offset = std::abs(min_x) + margin;
    int y_offset = std::abs(min_y) + margin;
    
    // Return values in vector
    std::vector<int> size_and_offset;
    size_and_offset.push_back(x_size);
    size_and_offset.push_back(y_size);
    size_and_offset.push_back(x_offset);
    size_and_offset.push_back(y_offset);
    
    return size_and_offset;
}

cv::Mat calcTranslationMatrix(int x_offset, int y_offset)
{
    Point2f inputQuad[4];
    Point2f outputQuad[4];
    Point2f shift((double)x_offset, (double)y_offset);
    
    inputQuad[0] = Point2d(0.0, 0.0);
    inputQuad[1] = Point2d(1.0, 0.0);
    inputQuad[2] = Point2d(0.0, 1.0);
    inputQuad[3] = Point2d(1.0, 1.0);
    
    outputQuad[0] = inputQuad[0] + shift;
    outputQuad[1] = inputQuad[1] + shift;
    outputQuad[2] = inputQuad[2] + shift;
    outputQuad[3] = inputQuad[3] + shift;
    
    
    cv::Mat translation_matrix = getPerspectiveTransform(inputQuad, outputQuad);
    
    return translation_matrix;
}

cv::Mat translateKeyImage(cv::Mat key_image, cv::Size canvas_size, cv::Mat translation_matrix)
{
    cv::Mat dst;
    
    //linear interpolation is default
    warpPerspective(key_image, dst, translation_matrix, canvas_size);
    
    //Trim edge
    Mat border_mask = computeBorderMask(dst);
    erode(border_mask, border_mask, Mat(), Point(-1, -1), 1, BORDER_CONSTANT, 1);
    //testing
    //below did not fix aliasing issue afaik
    //erode(border_mask, border_mask, Mat(), Point(-1, -1), 1, BORDER_CONSTANT, Scalar(0,0,0));
    
    Mat border_mask_inv;
    bitwise_not(border_mask, border_mask_inv);
    bitwise_and(dst, Mat::zeros(dst.rows, dst.cols, CV_8UC3), dst, border_mask_inv);
    
    return dst;
}

cv::Mat warpAndTranslateImage(cv::Mat image, cv::Size canvas_size, cv::Mat homography, cv::Mat translation_matrix)
{
    cv::Mat dst;
    Mat tran_homo = translation_matrix * homography;
    warpPerspective(image, dst, tran_homo, canvas_size);
    
    //Trim edge
    Mat border_mask = computeBorderMask(dst);
    erode(border_mask, border_mask, Mat(), Point(-1, -1), 1, BORDER_CONSTANT, 1);
    //testing
    //below did not fix aliasing issue afaik
    //erode(border_mask, border_mask, Mat(), Point(-1, -1), 1, BORDER_CONSTANT, Scalar(0,0,0));
    
    Mat border_mask_inv;
    bitwise_not(border_mask, border_mask_inv);
    bitwise_and(dst, Mat::zeros(dst.rows, dst.cols, CV_8UC3), dst, border_mask_inv);
    
    return dst;
}

//Consider making corners a struct
// Note the method below can produce errors if the y axis shift is not based off
// of the key image, see next function below for corrected implementation
CVQuad warpCorners(CVQuad corners, cv::Mat homography)
{
    double min_y = 0.0;
    double max_y = 0.0;
    
    if (corners.bottomLeft.y >= max_y)
        max_y = corners.bottomLeft.y;
    if (corners.bottomLeft.y <= min_y)
        min_y = corners.bottomLeft.y;
    
    if (corners.bottomRight.y >= max_y)
        max_y = corners.bottomRight.y;
    if (corners.bottomRight.y <= min_y)
        min_y = corners.bottomRight.y;
    
    if (corners.topLeft.y >= max_y)
        max_y = corners.topLeft.y;
    if (corners.topLeft.y <= min_y)
        min_y = corners.topLeft.y;
    
    if (corners.topRight.y >= max_y)
        max_y = corners.topRight.y;
    if (corners.topRight.y <= min_y)
        min_y = corners.topRight.y;
    
    double height = max_y - min_y;
    
    cv::Mat axis_flip_transform = (cv::Mat_<double>(3,3) <<
                                   1.0, 0.0, 0.0,
                                   0.0, -1.0, height,
                                   0.0, 0.0, 1.0);
    cv::Mat full_tranform;
    full_tranform = homography * axis_flip_transform;
    full_tranform = axis_flip_transform * full_tranform;
    
    std::vector<cv::Point2d> vec_corners;
    
    vec_corners.push_back(corners.bottomLeft);
    vec_corners.push_back(corners.bottomRight);
    vec_corners.push_back(corners.topLeft);
    vec_corners.push_back(corners.topRight);
    
    std::vector<cv::Point2d> dest_corners;
    
    perspectiveTransform(vec_corners, dest_corners, full_tranform);
    
    CVQuad warp_corners;
    warp_corners.bottomLeft = dest_corners[0];
    warp_corners.bottomRight = dest_corners[1];
    warp_corners.topLeft = dest_corners[2];
    warp_corners.topRight = dest_corners[3];
    
    return warp_corners;
}

// See http://nacho4d-nacho4d.blogspot.com/2012/03/coreimage-and-uikit-coordinates.html
// Haven't done the math to verify inverse is correct.
// It can be, but may not be always...see notes.  The vertical shift must be by the height of the key image!
CVQuad warpCorners(CVQuad corners, CVQuad keyImageCorners, cv::Mat homography)
{
    double min_y = 0.0;
    double max_y = 0.0;
    
    if (keyImageCorners.bottomLeft.y >= max_y)
        max_y = keyImageCorners.bottomLeft.y;
    if (keyImageCorners.bottomLeft.y <= min_y)
        min_y = keyImageCorners.bottomLeft.y;
    
    if (keyImageCorners.bottomRight.y >= max_y)
        max_y = keyImageCorners.bottomRight.y;
    if (keyImageCorners.bottomRight.y <= min_y)
        min_y = keyImageCorners.bottomRight.y;
    
    if (keyImageCorners.topLeft.y >= max_y)
        max_y = keyImageCorners.topLeft.y;
    if (keyImageCorners.topLeft.y <= min_y)
        min_y = keyImageCorners.topLeft.y;
    
    if (keyImageCorners.topRight.y >= max_y)
        max_y = keyImageCorners.topRight.y;
    if (keyImageCorners.topRight.y <= min_y)
        min_y = keyImageCorners.topRight.y;
    
    double height = max_y - min_y;
    
    cv::Mat axis_flip_transform = (cv::Mat_<double>(3,3) <<
                                   1.0, 0.0, 0.0,
                                   0.0, -1.0, height,
                                   0.0, 0.0, 1.0);
    cv::Mat full_tranform;
    full_tranform = homography * axis_flip_transform;
    full_tranform = axis_flip_transform * full_tranform;
    
    std::vector<cv::Point2d> vec_corners;
    
    vec_corners.push_back(corners.bottomLeft);
    vec_corners.push_back(corners.bottomRight);
    vec_corners.push_back(corners.topLeft);
    vec_corners.push_back(corners.topRight);
    
    std::vector<cv::Point2d> dest_corners;
    
    perspectiveTransform(vec_corners, dest_corners, full_tranform);
    
    CVQuad warp_corners;
    warp_corners.bottomLeft = dest_corners[0];
    warp_corners.bottomRight = dest_corners[1];
    warp_corners.topLeft = dest_corners[2];
    warp_corners.topRight = dest_corners[3];
    
    return warp_corners;
}

// Unchecked!
// See http://nacho4d-nacho4d.blogspot.com/2012/03/coreimage-and-uikit-coordinates.html
// Haven't done the math to verify inverse is correct.
// It can be, but may not be always...see notes.  The vertical shift must be by the height of the key image!

std::vector<cv::Point2d> convertPointsToLowerLeftOrigin(std::vector<cv::Point2d> corners, double height)
{
    cv::Mat t;
    t = (cv::Mat_<double>(3,3) <<
         1.0, 0.0, 0.0,
         0.0,-1.0,height,
         0.0, 0.0, 1.0);
    std::vector<cv::Point2d> dest_corners;
    perspectiveTransform(corners, dest_corners, t);
    return dest_corners;
}

std::vector<cv::Point2d> convertPointsToUpperLeftOrigin(std::vector<cv::Point2d> corners, double height)
{
    cv::Mat t;
    t = (cv::Mat_<double>(3,3) <<
         1.0, 0.0, 0.0,
         0.0,-1.0,height,
         0.0, 0.0, 1.0);
    std::vector<cv::Point2d> dest_corners;
    perspectiveTransform(corners, dest_corners, t);
    return dest_corners;
}