//
//  main_production.cpp
//  time_stamp_cl
//
//  Created by Nathaniel Costello on 3/26/16.
//  Copyright © 2016 tunafish. All rights reserved.
//

#include <iostream>
#include "utilities.hpp"
#include <algorithm>
#include <stdio.h>
#include <opencv2/core.hpp>
#include <opencv2/imgproc.hpp>
#include <opencv2/features2d.hpp>
//#include <opencv2/calib3d.hpp>
#include "calib3d.hpp"
#include "opencv2/highgui.hpp"
#include <opencv2/xfeatures2d.hpp>

cv::Mat processImages(cv::Mat, std::vector<cv::Mat>);

using namespace cv;

int main(int argc, const char * argv[]) {
    if (argc < 3) {
        std::cout << "Please run with at least two image files as inputs!\n";
        return -1;
    }
    std::cout << "Getter Done!\n";
    std::cout << "num Images :" << argc -1 << "\n";
    int middle_image_num = (argc + 1)/2;
    
    Mat key_image;
    Mat unal_image;
//    std::cout << "argc= " << argc << '\n';
    std::vector<Mat> unaligned_images;
    
    for (int i = 1; i < argc; i++) {
        if (i == middle_image_num){
            key_image = imread( argv[i], IMREAD_COLOR );
        } else {
            unal_image = imread( argv[i], IMREAD_COLOR );
            unaligned_images.push_back(unal_image);
        }
    }
    
    double t;
    t = (double)getTickCount();
    
    Mat test = processImages(key_image, unaligned_images);
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to complete: " << t << " milliseconds." << '\n';
    
    return 0;
}

Mat processImages(Mat key_image, std::vector<Mat> images){
    
    // key parameters and settings
    double lowe_ratio = 0.49;
    //double lowe_ratio = 0.3;
    
    int norm_type = NORM_HAMMING; //since we are using AKAZE which has binary descriptors
    double repro_threshold = .08;
    //double repro_threshold = 1.5;
    
    // get the number of (non key) images
    int num_images = images.size();
    
//    std::cout << "IN PROCESS IMAGES\n";
//    std::cout << "About to resize all images\n";
    
    // resize all images to working resolution
    
    double t;
    t = (double)getTickCount();
    
//    int working_resolution = 600000; //0.6 megapix
//    int working_resolution = 30000; //0.6 megapix
    int working_resolution = 1200000; //0.6 megapix
    
    double factor;
    Mat key_image_scaled;
    std::vector<Mat> images_scaled;
    
    resizeImage(key_image, key_image_scaled, factor, working_resolution);
    resizeImages(images, images_scaled, factor);
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to resize all images: " << t << " milliseconds." << '\n';
    std::cout << "Factor: " << factor << '\n';
    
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
        img_homography = findHomography(images_corr_points_image[i], images_corr_points_key_image[i], LMEDS, repro_threshold);
        std::cout << "scaled Homography: "<< i <<'\n' << img_homography << '\n';

        
        
        // Expirimenting with findHomography
//        img_homography = findHomography(images_corr_points_image[i], images_corr_points_key_image[i], LMEDS, repro_threshold, 1000, 0.99);
        
        images_scaled_homographies.push_back(img_homography);
    }
    
    //EXPIREMENTAL
    //insert second round of feature extraction and homographys
    
    Mat key_image_scaled2;
    std::vector<Mat> images_scaled2;
    
    resizeImage(key_image, key_image_scaled2, factor, working_resolution);
    resizeImages(images, images_scaled2, factor);
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to resize all images2: " << t << " milliseconds." << '\n';
    std::cout << "Factor2: " << factor << '\n';
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to preprocess all images\n";
    
    // preprocess all scaled images
    t = (double)getTickCount();
    
//    preprocessImage(key_image_scaled2, key_image_scaled2);
//    for (Mat& img_scaled2: images_scaled2){
//        preprocessImage(img_scaled2, img_scaled2);  //TODO VERIFY THIS WORKS
//    }
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to preproc all images2: " << t << " milliseconds." << '\n';
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to compute features on all images\n";
    
    //apply initial homography
    
    // warp and offset other images -> aligned images
    for (int i = 0; i < images_scaled2.size(); i++){
        //warpAndTranslateImage(images[i], img_aligned, canvas_size, images_homographies[i], translation_matrix);
        warpPerspective(images_scaled2[i], images_scaled2[i], images_scaled_homographies[i], images_scaled2[i].size());
        //images_canvas.push_back(img_aligned);
    }
    
    // detect and compute features for all scaled images
    t = (double)getTickCount();
    
    std::vector<KeyPoint> key_image_keypoints2;
    Mat key_image_descriptors2;
    
    computeKeyPointsAndDescriptors_AKAZE(key_image_scaled2, key_image_keypoints2, key_image_descriptors2);
    
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to d&c key image features2: " << t << " milliseconds." << '\n';
    
    t = (double)getTickCount();
    
    std::vector<std::vector<KeyPoint>> images_keypoints2;
    std::vector<Mat> images_descriptors2;
    
    for (Mat img_scaled2 : images_scaled2){               //TODO VERIFY THIS WORKS
        std::vector<KeyPoint> img_scaled_keypoints2;
        Mat img_scaled_descriptors2;
        computeKeyPointsAndDescriptors_AKAZE(img_scaled2, img_scaled_keypoints2, img_scaled_descriptors2);
        images_keypoints2.push_back(img_scaled_keypoints2);
        images_descriptors2.push_back(img_scaled_descriptors2);
    }
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to d&c images features2: " << t << " milliseconds." << '\n';
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to match features on all images to key image\n";
    
    // compute matching points for all scaled images to scaled key image
    t = (double)getTickCount();
    
    std::vector<std::vector<DMatch>> images_matches2;
    
    for (int i = 0; i < num_images; i++){
        std::vector<DMatch> matches2;
        matchFeatures(key_image_descriptors2, images_descriptors2[i], matches2, lowe_ratio, norm_type);
        //        matchFeaturesLSH(key_image_descriptors, images_descriptors[i], matches, lowe_ratio, norm_type);
        images_matches2.push_back(matches2);
    }
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to match all features2: " << t << " milliseconds." << '\n';
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to correspond matched features between all images and key image\n";
    
    // correspond points for all scaled images to scaled key image
    std::vector<std::vector<Point2f>> images_corr_points_key_image2;
    std::vector<std::vector<Point2f>> images_corr_points_image2;
    
    for (int i = 0; i < num_images; i++){
        std::vector<Point2f> corr_points_key_image2;
        std::vector<Point2f> corr_points_image2;
        correspondPoints(key_image_keypoints2, images_keypoints2[i], images_matches2[i], corr_points_key_image2, corr_points_image2);
        images_corr_points_key_image2.push_back(corr_points_key_image2);
        images_corr_points_image2.push_back(corr_points_image2);
    }
    
    //    std::cout << "IN PROCESS IMAGES\n";
    //    std::cout << "About to compute homographies between all images and key image\n";
    
    // compute homographies for all scaled images to scaled key image
    std::vector<Mat> images_scaled_homographies2;
    
    for (int i = 0; i < num_images; i++){
        Mat img_homography2;
        img_homography2 = findHomography(images_corr_points_image2[i], images_corr_points_key_image2[i], LMEDS, repro_threshold);
        std::cout << "scaled Homography2: "<< i <<'\n' << img_homography2 << '\n';
        
        
        
        // Expirimenting with findHomography
        //        img_homography = findHomography(images_corr_points_image[i], images_corr_points_key_image[i], LMEDS, repro_threshold, 1000, 0.99);
        
        images_scaled_homographies2.push_back(img_homography2);
    }
    
    for (int i = 0; i < images_scaled_homographies.size(); i++)
    {
        images_scaled_homographies[i] = images_scaled_homographies2[i] * images_scaled_homographies[i];
        std::cout << "got one 2 step homo" << '\n';
        std::cout << "scaled Homography final: "<< i <<'\n' << images_scaled_homographies[i] << '\n';
        
    }
    
    std::cout << "just finished multiplying scaled homographies" << '\n';
    
    
    //END EXPIREMENTAL
    
    
    
    
    // compute homographies for all full size images to full size key image
    std::vector<Mat> images_homographies;
    Mat up_matrix;
    Mat down_matrix;
    
    computeScalingUpMatrix(factor, up_matrix);
    computeScalingDownMatrix(factor, down_matrix);
    
    std::cout << "about to calculate full homographies" << '\n';
    

    for (int i = 0; i < num_images; i++){
        Mat full_homography;
        computeFullSizeHomography(up_matrix, down_matrix, images_scaled_homographies[i], full_homography);
        images_homographies.push_back(full_homography);
        std::cout << "full Homography: "<< i <<'\n' << full_homography << '\n';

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
    
    std::cout << "x_offset: " << x_offset << '\n';
    std::cout << "y_offset: " << y_offset << '\n';
    
    // compute translation matrix
    Mat translation_matrix;
    computeTranslationMatrix(x_offset, y_offset, translation_matrix);
    
    std::cout << "translation matrix :\n" << translation_matrix << '\n';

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
    
    // some blur?
//    for (cv::Mat img : images_canvas)
//    {
//        GaussianBlur(img, img, Size(5,5), 0, 0, BORDER_DEFAULT);
//        GaussianBlur(img, img, Size(5,5), 0, 0, BORDER_DEFAULT);
//    }

    t = (double)getTickCount();
    
//    Mat final_image = computeMaxDiffImageOP(images_canvas, 30);
    Mat final_image = computeMaxDiffImageOP(images_canvas, 5);
    
    t = 1000*((double)getTickCount() - t)/getTickFrequency();
    std::cout << "Time to computeMaxDiff: " << t << " milliseconds." << '\n';
    
    imwrite("test.png", final_image);
    
    
    return Mat();
}