import numpy as np
import cv2
import itertools
from matplotlib import pyplot as plt

SIFT = 0
SURF = 1
ORB = 2


def getPairWiseMask(image1, image2, thresh):
    imDiff = cv2.absdiff(image1, image2)
    ret, mask = cv2.threshold(imDiff, thresh, 255, cv2.THRESH_BINARY)
    # convert to grayscale and re-threshold
    mask = cv2.cvtColor(mask, cv2.COLOR_BGR2GRAY)
    ret, mask = cv2.threshold(mask, 1, 255, cv2.THRESH_BINARY)
    return mask


def alignImagePair(warpMatrix, targetImage, templateImage):
    sz = templateImage.shape
    # return cv2.warpPerspective(targetImage, warpMatrix, (sz[1], sz[0]), flags=cv2.INTER_LINEAR + cv2.WARP_INVERSE_MAP)
    return cv2.warpPerspective(targetImage, warpMatrix, (sz[1], sz[0]), flags=cv2.INTER_NEAREST + cv2.WARP_INVERSE_MAP)


# takes a source list of aligned images
# performs pairwise masking of all of them
# cuts foregrounds and backgrounds
# returns a list (image, backgroundMask, foregroundMask)
# order of input images is preserved
def maskImages(alignedImageList):
    numberedImageList = []
    masks = {}
    indexes = []
    threshold = 50
    returnMasks = []

    i = 0
    for img in alignedImageList:
        numberedImageList.append((i, img))
        indexes.append(i)
        i += 1
    #(1 and 2) (1 and 3) (2 and 3)
    for ((order1, img1), (order2, img2)) in itertools.combinations(numberedImageList, 2):
        mask = getPairWiseMask(img1, img2, threshold)
        masks[order1, order2] = mask
        masks[order1, order1] = mask
        masks[order2, order1] = mask
        masks[order2, order2] = mask

    for i in indexes:
        for j in indexes:
            if i != j:
                masks[i, i] = cv2.bitwise_and(masks[i, i], masks[i, j])

    for (i, img) in numberedImageList:
        returnMasks.append((img, masks[i, i], cv2.bitwise_not(masks[i, i])))

    return returnMasks


def openMask(mask):
    kernel = np.ones((10, 10), np.uint8)
    return cv2.dilate(mask, kernel, iterations=1)

def closeMask(mask):
    kernel = np.ones((10, 10), np.uint8)
    return cv2.erode(mask, kernel, iterations=1)



# takes a source list of images
# determines the keyImage
# aligns all other images to keyImage
# returns a list of aligned images with keyImage at index=0
def alignImages(imageList):
    pairMatches = []
    alignedImages = []
    alreadyAligned = []
    for (img1, img2) in itertools.combinations(imageList, 2):
        match = matchImagePair(img1, img2)
        pairMatches.append(match)
        match = matchImagePair(img2, img1)
        pairMatches.append(match)
    # print 'len(pairMatches)=' + str(len(pairMatches))
    # print pairMatches[0][0]
    # print pairMatches[0][1]
    # print pairMatches[1][0]
    # print pairMatches[1][1]
    # print pairMatches[2][0]
    # print pairMatches[2][1]
    # print pairMatches[3][0]
    # print pairMatches[3][1]
    # print pairMatches[4][0]
    # print pairMatches[4][1]
    # print pairMatches[5][0]
    # print pairMatches[5][1]

    pairMatches = sorted(pairMatches)

    keyMatch = pairMatches.pop(0)
    keyImage = keyMatch[2]
    alignedImages.append(keyImage)
    alreadyAligned.append(keyImage.tolist())
    alignedImages.append(alignImagePair(keyMatch[1], keyMatch[3], keyImage))
    alreadyAligned.append(keyMatch[3].tolist())

    for match in pairMatches:
        # if (match[3] not in alreadyAligned) and (match[2] == keyImage):
        if (match[3].tolist() not in alreadyAligned) and (match[2]==keyImage).all():
            print 'found good match'
            alreadyAligned.append(match[3].tolist())
            alignedImages.append(alignImagePair(match[1], match[3], keyImage))

    return alignedImages

# takes a source and query image as an input
# returns (score, homography, source, query)
# runs in 4.14 seconds on large case  6.3MB
# runs in 0.30 seconds on medium case 0.82MB
# runs in 0.07 seconds on small case  0.22MB
def matchImagePair(sourceImage, queryImage):
    # sift = cv2.xfeatures2d.SIFT_create()
    # kp1, des1 = sift.detectAndCompute(sourceImage, None)
    # kp2, des2 = sift.detectAndCompute(queryImage, None)
    
    surf = cv2.xfeatures2d.SURF_create()
    # Print defaults for use on c++ side:
    #print ".extended=   " + str(surf.extended)
    print ".upright=    " + str(surf.upright)
    print ".hessianth=  " + str(surf.hessianThreshold)
    print ".nOctaves=   " + str(surf.nOctaves)
    print ".nOctLayers= " + str(surf.noctaveLayers)

    kp1, des1 = surf.detectAndCompute(sourceImage, None)
    kp2, des2 = surf.detectAndCompute(queryImage, None)
    bf = cv2.BFMatcher()
    matches = bf.knnMatch(des1, des2, k=2)

    # Apply ratio test
    good = []
    score = 0
    for m, n in matches:
        if m.distance < 0.5 * n.distance:
            good.append([m])
            score += m.distance
    score = (1.0*score)/len(good)

    src_pnts = np.float32([kp1[m.queryIdx].pt for [m] in good]).reshape(-1, 1, 2)
    qur_pnts = np.float32([kp2[m.trainIdx].pt for [m] in good]).reshape(-1, 1, 2)

    M, mask = cv2.findHomography(src_pnts, qur_pnts, cv2.RANSAC, 5.0)

    return (score, M, sourceImage, queryImage)

# def matchImagePair(sourceImage, queryImage):
#     surf = cv2.xfeatures2d.SURF_create()
#     kp = surf.detect(sourceImage)
#     # kp1, des1 = surf.detectAndCompute(sourceImage, None)
#     # kp2, des2 = surf.detectAndCompute(queryImage, None)

#     # sift = cv2.xfeatures2d.SIFT_create()
#     # kp1, des1 = sift.detectAndCompute(sourceImage, None)
#     # kp2, des2 = sift.detectAndCompute(queryImage, None)
#     # bf = cv2.BFMatcher()
    
#     orb = cv2.ORB_create(nfeatures=2000, scaleFactor=3.3, scoreType=0, WTA_K=0, edgeThreshold=121, patchSize=121)
    
#     # kp = orb.detect(sourceImage)
#     img = np.zeros((sourceImage.shape[0], sourceImage.shape[1], 3), np.uint8)
#     img = cv2.drawKeypoints(sourceImage, kp, img, flags=4)
#     plt.imshow(img)
#     plt.show()

#     # kp1, des1 = orb.detectAndCompute(sourceImage, None)
#     # kp2, des2 = orb.detectAndCompute(queryImage, None)
#     # bf = cv2.BFMatcher(normType=cv2.NORM_HAMMING2, crossCheck=True)
#     # # matches = bf.knnMatch(des1, des2, k=2)
#     # matches = bf.match(des1, des2)
#     # matches = sorted(matches, key = lambda x:x.distance)
#     # for match in matches[:10]:
#     #     print match.distance
#     # print 'Number of Matches' + str(len(matches))
#     # img = np.zeros((sourceImage.shape[0], sourceImage.shape[1], 3), np.uint8)
#     # img = cv2.drawMatches(sourceImage, kp1, queryImage, kp2, matches[:1000], img, flags=2)
#     # plt.imshow(img)
#     # plt.show()
#     # # Apply ratio test
#     # good = []
#     # score = 0
#     # for m, n in matches:
#     #     if m.distance < 0.5 * n.distance:
#     #         # good.append([m])
#     #         good.append(m)
#     #         score += m.distance
#     # print len(good)
#     # score = (1.0*score)/len(good)
#     # img = np.zeros((sourceImage.shape[0], sourceImage.shape[1], 3), np.uint8)
#     # img = cv2.drawMatches(sourceImage, kp1, queryImage, kp2, good, img, flags=2)
#     # plt.imshow(img)
#     # plt.show()

#     # src_pnts = np.float32([kp1[m.queryIdx].pt for [m] in good]).reshape(-1, 1, 2)
#     # qur_pnts = np.float32([kp2[m.trainIdx].pt for [m] in good]).reshape(-1, 1, 2)

#     # M, mask = cv2.findHomography(src_pnts, qur_pnts, cv2.RANSAC, 5.0)

#     # return (score, M, sourceImage, queryImage)

def findDimensions(image, homography):
    base_p1 = np.ones(3, np.float32)
    base_p2 = np.ones(3, np.float32)
    base_p3 = np.ones(3, np.float32)
    base_p4 = np.ones(3, np.float32)

    (y, x) = image.shape[:2]

    base_p1[:2] = [0,0]
    base_p2[:2] = [x,0]
    base_p3[:2] = [0,y]
    base_p4[:2] = [x,y]

    max_x = None
    max_y = None
    min_x = None
    min_y = None

    for pt in [base_p1, base_p2, base_p3, base_p4]:

        hp = np.matrix(homography, np.float32) * np.matrix(pt, np.float32).T

        hp_arr = np.array(hp, np.float32)

        normal_pt = np.array([hp_arr[0]/hp_arr[2], hp_arr[1]/hp_arr[2]], np.float32)

        if ( max_x == None or normal_pt[0,0] > max_x ):
            max_x = normal_pt[0,0]

        if ( max_y == None or normal_pt[1,0] > max_y ):
            max_y = normal_pt[1,0]

        if ( min_x == None or normal_pt[0,0] < min_x ):
            min_x = normal_pt[0,0]

        if ( min_y == None or normal_pt[1,0] < min_y ):
            min_y = normal_pt[1,0]

    min_x = min(0, min_x)
    min_y = min(0, min_y)

    return (min_x, min_y, max_x, max_y)


def setCanvas(key_image, images):
    # resize images to speed this up
    factor = 4
    x = key_image.shape[1]/factor
    y = key_image.shape[0]/factor
    key_image_sm = cv2.resize(key_image, (x, y))
    images_sm = []
    for img in images:
        images_sm.append(cv2.resize(img, (img.shape[1]/factor, img.shape[0]/factor)))

    # find homagraphy and bounding x y values for each image
    min_x = 0
    min_y = 0
    max_x = key_image_sm.shape[1]
    max_y = key_image_sm.shape[0]
    print (min_x, min_y, max_x, max_y)
    for img in images_sm:
        # h = matchImagePair(key_image_sm, img)[1]
        h = matchImagePair(img, key_image_sm)[1]
        dims = findDimensions(img, h)
        print dims
        min_x = min((min_x, dims[0]))
        min_y = min((min_y, dims[1]))
        max_x = max((max_x, dims[2]))
        max_y = max((max_y, dims[3]))

    # for img in images:
    #     h = matchImagePair(img, key_image)[1]
    #     dims = findDimensions(img, h)
    #     print dims
    # calculate the total bounding canvas dimensions (with margin)
    # x_total = max_x - min_x
    margin = 40
    x_total = margin + abs(min_x)*factor + max_x*factor + margin
    y_total = margin + abs(min_y)*factor + max_y*factor + margin

    canvas = np.zeros((y_total, x_total, 3), np.uint8)

    # offset key_image into new canvas
    x_offset = abs(min_x)*factor + margin
    y_offset = abs(min_y)*factor + margin

    canvas[y_offset:y_offset + key_image.shape[0], x_offset:x_offset + key_image.shape[1]] = key_image

    return canvas

# this function takes a collection of images of exactly the same dimension
# it computes average of each color (excluding black) channel by channel pixel by pixel
# it returns and image with the average at each location

# def computeBRGColorAverage(images):
#     max_x = images[0].shape[1]
#     max_y = images[0].shape[0]
#     avgImage = np.zeros((max_y, max_x, 3), np.uint8)
#     n = 0
#     for y in range(max_y):
#         if (y % 100) == 0:
#             print y
#         for x in range(max_x):
#             for img in images:
#                 if np.any(img[y][x]):
#                     n += 1
#             for img in images:
#                 if n == 0:
#                     break
#                 avgImage[y][x][0] += img[y][x][0]/n
#                 avgImage[y][x][1] += img[y][x][1]/n
#                 avgImage[y][x][2] += img[y][x][2]/n
#     return avgImage

def computeBRGColorAverage(images):
    max_x = images[0].shape[1]
    max_y = images[0].shape[0]
    avgImage = np.zeros((max_y, max_x, 3), np.uint8)
    for y in range(max_y):
        if (y % 100) == 0:
            print y
        for x in range(max_x):
            n = 0
            for img in images:
                if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
                    n += 1
            for img in images:
                if n == 0:
                    break
                if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
                    # print n
                    avgImage.itemset((y,x,0), avgImage.item(y,x,0) + img.item(y,x,0)/n)
                    avgImage.itemset((y,x,1), avgImage.item(y,x,1) + img.item(y,x,1)/n)
                    avgImage.itemset((y,x,2), avgImage.item(y,x,2) + img.item(y,x,2)/n)
                else:
                    pass
    print 'FIN!'
    return avgImage

def computeBRGColorAverageOp(images):
    # combine all images into a single array
    # cast as 16bit to avoid overflow
    all_images = np.asarray(images, np.uint16)

    # sum the three color channels at each location in each image
    # across all images
    all_images_colsum = np.sum(all_images, axis=3)
    
    # produce an array the shape of images with the number of non zero entries
    # accross all images at each image position
    all_images_nonzero_count = (all_images_colsum != 0).sum(0)

    # divide each channel at each location in each image by the number of non zero entries
    channel_0 = all_images[:,:,:,0]
    channel_1 = all_images[:,:,:,1]
    channel_2 = all_images[:,:,:,2]
    channel_0 = channel_0/all_images_nonzero_count
    channel_1 = channel_1/all_images_nonzero_count
    channel_2 = channel_2/all_images_nonzero_count
    channel_0 = channel_0.sum(0)
    channel_1 = channel_1.sum(0)
    channel_2 = channel_2.sum(0)
    
    # this might be unnessary and could be optimized
    channel_0 = np.uint8(channel_0)
    channel_1 = np.uint8(channel_1)
    channel_2 = np.uint8(channel_2)

    # reassemble into an image as the average image
    avgImage = cv2.merge((channel_0, channel_1, channel_2))
    return avgImage

# runs in 181
# def computeBRGColorMaxDiff(images):
#     max_x = images[0].shape[1]
#     max_y = images[0].shape[0]
#     avgImage = np.zeros((max_y, max_x, 3), np.uint8)
#     maxDiffImage = np.zeros((max_y, max_x, 3), np.uint8)
#     for y in range(max_y):
#         # if (y % 100) == 0:
#         #     print y
#         for x in range(max_x):
#             n = 0
#             for img in images:
#                 if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
#                     n += 1
#             for img in images:
#                 if n == 0:
#                     break
#                 if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
#                     # print n
#                     avgImage.itemset((y,x,0), avgImage.item(y,x,0) + img.item(y,x,0)/n)
#                     avgImage.itemset((y,x,1), avgImage.item(y,x,1) + img.item(y,x,1)/n)
#                     avgImage.itemset((y,x,2), avgImage.item(y,x,2) + img.item(y,x,2)/n)
#                 else:
#                     pass
#             maxDiff = 0
#             for img in images:
#                 maxDiffPix = np.zeros(3, np.uint8)
#                 if n == 0:
#                     break
#                 if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
#                     # print n
#                     imDiff = abs(avgImage.item(y,x,0) - img.item(y,x,0)) + abs(avgImage.item(y,x,1) - img.item(y,x,1)) + abs(avgImage.item(y,x,2) - img.item(y,x,2))
#                     if imDiff >= maxDiff:
#                         maxDiff = imDiff
#                         maxDiffImage.itemset((y,x,0), img.item(y,x,0))
#                         maxDiffImage.itemset((y,x,1), img.item(y,x,1))
#                         maxDiffImage.itemset((y,x,2), img.item(y,x,2))

    print 'FIN!'
    return maxDiffImage
# runs in 155
def computeBRGColorMaxDiffOp(images):
    max_x = images[0].shape[1]
    max_y = images[0].shape[0]
    avgImage = np.zeros((max_y, max_x, 3), np.uint8)
    maxDiffImage = np.zeros((max_y, max_x, 3), np.uint8)
    for y in range(max_y):
        # if (y % 100) == 0:
        #     print y
        for x in range(max_x):
            n = 0
            for img in images:
                if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
                    n += 1
            for img in images:
                if n == 0:
                    break
                if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
                    # print n
                    avgImage.itemset((y,x,0), avgImage.item(y,x,0) + img.item(y,x,0)/n)
                    avgImage.itemset((y,x,1), avgImage.item(y,x,1) + img.item(y,x,1)/n)
                    avgImage.itemset((y,x,2), avgImage.item(y,x,2) + img.item(y,x,2)/n)
                else:
                    pass
            maxDiff = 0
            maxDiffPix = np.zeros(3, np.uint8)
            for img in images:
                if n == 0:
                    break
                if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
                    # print n
                    imDiff = abs(avgImage.item(y,x,0) - img.item(y,x,0)) + abs(avgImage.item(y,x,1) - img.item(y,x,1)) + abs(avgImage.item(y,x,2) - img.item(y,x,2))
                    if imDiff >= maxDiff:
                        maxDiff = imDiff
                        maxDiffPix = img[y][x]
            maxDiffImage[y][x] = maxDiffPix
    print 'FIN!'
    return maxDiffImage

# runs in 70.3 
# def computeBRGColorMaxDiff(images):
#     num_images = len(images)
#     max_x = images[0].shape[1]
#     max_y = images[0].shape[0]
#     avgImage = np.zeros((max_y, max_x, 3), np.uint16)
#     maxDiffImage = np.zeros((max_y, max_x, 3), np.uint8)
#     for img in images:
#         avgImage += img
#     avgImage = avgImage/num_images
#     avgImage = np.uint8(avgImage)
#     cv2.imwrite('avg.png', avgImage)
#     for y in range(max_y):
#         # if (y % 100) == 0:
#         #     print y
#         for x in range(max_x):
#             maxDiff = 0
#             maxDiffPix = np.zeros(3, np.uint8)
#             for img in images:
#                 # if n == 0:
#                 #     break
#                 if (img.item(y,x,0) or img.item(y,x,1)) or img.item(y,x,2):
#                     # print n
#                     imDiff = abs(avgImage.item(y,x,0) - img.item(y,x,0)) + abs(avgImage.item(y,x,1) - img.item(y,x,1)) + abs(avgImage.item(y,x,2) - img.item(y,x,2))
#                     if imDiff >= maxDiff:
#                         maxDiff = imDiff
#                         maxDiffPix = img[y][x]
#                         # print maxDiffPix
#                         # maxDiffImage.itemset((y,x,0), img.item(y,x,0))
#                         # maxDiffImage.itemset((y,x,1), img.item(y,x,1))
#                         # maxDiffImage.itemset((y,x,2), img.item(y,x,2))
#             maxDiffImage[y][x] = maxDiffPix
#     print 'FIN!'
#     return maxDiffImage

# runs in 3.1
def computeBRGColorMaxDiff(images):
    num_images = len(images)
    max_x = images[0].shape[1]
    max_y = images[0].shape[0]
    # avgImage = np.zeros((max_y, max_x, 3), np.uint16)
    avgImage = computeBRGColorAverageOp(images)
    maxDiffImage = np.zeros((max_y, max_x, 3), np.uint8)
    # for img in images:
    #     avgImage += img
    # avgImage = avgImage/num_images
    # avgImage = np.uint8(avgImage)
    avgImage_mat = np.int16(avgImage)
    # cv2.imwrite('avg.png', avgImage)
    # maxDiff = np.zeros((max_y, max_x), np.uint8)
    maxDiff = np.zeros((max_y, max_x), np.uint16)
    for i in range(num_images):
        # create mask for black areas
        imGray = cv2.cvtColor(images[i], cv2.COLOR_BGR2GRAY)
        ret, black_mask = cv2.threshold(imGray, 1, 255, cv2.THRESH_BINARY)
        # cv2.imwrite('black_mask_' + str(i) + '.png', black_mask)
        
        # calculate image difference from average
        im_mat = np.int16(images[i])
        im_diff_mat = abs(avgImage_mat - im_mat)
        im_diff = np.sum(im_diff_mat, axis=2)
        # im_diff = np.uint8(im_diff)
        im_diff = np.uint16(im_diff)
        # print 'im_diff shape=' + str(im_diff.shape)
        im_diff = cv2.bitwise_and(im_diff, im_diff, mask=black_mask)
        # cv2.imwrite('im_diff_' + str(i) + '.png', im_diff)

        im_diff_mask = cv2.compare(im_diff, maxDiff, cv2.CMP_GE)
        # cv2.imwrite('im_diff_mask_' + str(i) + '.png', im_diff_mask)
        maxDiff_mask = cv2.bitwise_not(im_diff_mask)
        im_keep = cv2.bitwise_and(images[i], images[i], mask=im_diff_mask)
        im_diff_keep = cv2.bitwise_and(im_diff, im_diff, mask=im_diff_mask)
        maxDiff_keep = cv2.bitwise_and(maxDiff, maxDiff, mask=maxDiff_mask)
        # maxDiff = cv2.add(im_diff_keep, maxDiff_keep)
        maxDiff = im_diff_keep + maxDiff_keep

        maxDiffImage_keep = cv2.bitwise_and(maxDiffImage, maxDiffImage, mask=maxDiff_mask)
        maxDiffImage = cv2.add(im_keep, maxDiffImage_keep)

    print 'FIN!'
    return maxDiffImage




def trimToBoundingRect(image):
    imgray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
    ret, thresh = cv2.threshold(imgray, 1, 255, cv2.THRESH_BINARY)
    cnt_img, contours, hierarchy = cv2.findContours(thresh, cv2.RETR_TREE, cv2.CHAIN_APPROX_SIMPLE)
    cnt = contours[0]
    x, y, w, h = cv2.boundingRect(cnt)
    final_image = image[y:y+h, x:x+w]
    return final_image

# Work flow:
# Find features in all n images
#   match each feature to its k nearest neighbors in feature space (k=4) using a k-d tree
#   consider (m=6) best matches that have the greatest number of feature matches to the current immage
#       this step uses RANSAC
