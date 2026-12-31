import numpy as np
import cv2
from matplotlib import pyplot as plt

# img1 = cv2.imread('action_test/1.png',0)          # queryImage
# img2 = cv2.imread('action_test/3.png',0) # trainImage
img1 = cv2.imread('action_test/1_full.png')          # queryImage
img2 = cv2.imread('action_test/3_full.png') # trainImage

sz = img1.shape

# Initiate SIFT detector
sift = cv2.xfeatures2d.SIFT_create()

# find the keypoints and descriptors with SIFT
kp1, des1 = sift.detectAndCompute(img1,None)
kp2, des2 = sift.detectAndCompute(img2,None)

# BFMatcher with default params
bf = cv2.BFMatcher()
matches = bf.knnMatch(des1,des2, k=2)

# Apply ratio test
good = []
for m,n in matches:
    # if m.distance < 0.75*n.distance:
    if m.distance < 0.5*n.distance:
        good.append([m])
        # print m.distance
        # print m.trainIdx
        # print m.queryIdx

src_pnts = np.float32([kp1[m.queryIdx].pt for [m] in good ]).reshape(-1,1,2)
dst_pnts = np.float32([kp2[m.trainIdx].pt for [m] in good ]).reshape(-1,1,2)

M, mask = cv2.findHomography(src_pnts, dst_pnts, cv2.RANSAC, 5.0)
print 'M='
print M
# img2_aligned = cv2.perspectiveTransform(img2, M)
img2_aligned = cv2.warpPerspective(img2, M, (sz[1], sz[0]), flags=cv2.INTER_LINEAR + cv2.WARP_INVERSE_MAP)

img_sum = cv2.addWeighted(img1, 0.5, img2_aligned, 0.5, 0)


# cv2.drawMatchesKnn expects list of lists as matches.
# img3 = cv2.drawMatchesKnn(img1,kp1,img2,kp2,good,flags=2)
img3 = cv2.drawMatchesKnn(img1,kp1,img2,kp2,good, img2)
cv2.imshow('img3',img3)
cv2.imshow('img_sum', img_sum)
cv2.imwrite('output.png', img_sum)
# plt.imshow(img3),plt.show()

# cv2.waitKey(0)
k = cv2.waitKey(0)  # & 0xFF (for 64 bit machines according to tut?)
if k == 27:              # wait for ESC key to exit
    cv2.destroyAllWindows()