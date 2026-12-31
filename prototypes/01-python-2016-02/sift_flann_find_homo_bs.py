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

# grayscale masking
img2_aligned_gray = cv2.cvtColor(img2_aligned, cv2.COLOR_BGR2GRAY)
img1_gray = cv2.cvtColor(img1, cv2.COLOR_BGR2GRAY)
img2_bs = cv2.subtract(img2_aligned_gray,img1_gray)
ret, mask_gray = cv2.threshold(img2_bs, 40, 255, cv2.THRESH_BINARY)

# color masking
img2_bs = cv2.subtract(img2_aligned, img1)
ret, mask_color = cv2.threshold(img2_bs, 40, 255, cv2.THRESH_BINARY)
# inverse color masking
img2_bs = cv2.subtract(img1, img2_aligned)
ret, mask_color_inv = cv2.threshold(img2_bs, 40, 225, cv2.THRESH_BINARY)
# Added color and color inv masking
mask_sum_color_and_color_inv = cv2.add(mask_color, mask_color_inv)

# color masking abs dif
img2_bs = cv2.absdiff(img2_aligned, img1)
ret, mask_color_diff = cv2.threshold(img2_bs, 40, 255, cv2.THRESH_BINARY)

# color inv exclusively red and green
b_inv, g_inv, r_inv = cv2.split(mask_color_inv)
xor_b_inv_r_inv = cv2.bitwise_xor(b_inv, r_inv)
xor_b_inv_g_inv = cv2.bitwise_xor(b_inv, g_inv)
x_red = cv2.bitwise_and(xor_b_inv_r_inv, r_inv)
x_gre = cv2.bitwise_and(xor_b_inv_g_inv, g_inv)
x_gre_and_x_red = cv2.add(x_gre, x_red)
# cv2.imwrite('mask_inv_x_gre.png', x_gre)
cv2.imwrite('mask_inv_x_gre_x_red.png', x_gre_and_x_red)

# color exclusively blue and green
b, g, r = cv2.split(mask_color)
xor_b_r = cv2.bitwise_xor(b, r)
xor_g_r = cv2.bitwise_xor(g, r)
x_b = cv2.bitwise_and(xor_b_r, b)
x_g = cv2.bitwise_and(xor_g_r, g)
x_b_and_x_g = cv2.add(x_b, x_g)
cv2.imwrite('mask_x_g_x_b.png', x_b_and_x_g)

# color blue and green
b_and_g = cv2.add(b, g)
cv2.imwrite('mask_g_and_b.png', b_and_g)

# both color exclusives
all_x = cv2.add(x_gre_and_x_red, x_b_and_x_g)
cv2.imwrite('all_x.png', all_x)

mask_inv_x_gre_x_red_sum_b_g = cv2.add(x_gre_and_x_red, b_and_g)
cv2.imwrite('mask_inv_x_gre_x_red_sum_b_g.png', mask_inv_x_gre_x_red_sum_b_g)


cv2.imwrite('mask_gray.png', mask_gray)
cv2.imwrite('mask_color.png', mask_color)
cv2.imwrite('mask_color_inv.png', mask_color_inv)
cv2.imwrite('mask_color_diff.png', mask_color_diff)
cv2.imwrite('mask_sum_color_and_color_inv.png', mask_sum_color_and_color_inv)

# img2_bs = cv2.GaussianBlur(mask_, (5, 5), 0)
# ret, mask_ = cv2.threshold(img2_bs, 254, 255, cv2.THRESH_BINARY)
# blur = img2_bs
# ret2,mask_ = cv2.threshold(blur, 254, 255, cv2.THRESH_BINARY+cv2.THRESH_OTSU)
# cv2.imshow('mask', mask_)

# img1_bs = cv2.subtract(img1_gray, img2_aligned_gray)
img1_bs = cv2.absdiff(img1_gray, img2_aligned_gray)
ret, mask1_ = cv2.threshold(img1_bs, 100, 255, cv2.THRESH_BINARY)
cv2.imshow('mask', mask1_)


img_sum = cv2.addWeighted(img1, 0.5, img2_aligned, 0.5, 0)


# cv2.drawMatchesKnn expects list of lists as matches.
img3 = cv2.drawMatchesKnn(img1,kp1,img2,kp2,good, img2)
# cv2.imshow('img3',img3)
#cv2.imshow('img_diff', img2_bs)
# cv2.imwrite('mask.png', mask1_)
# plt.imshow(img3),plt.show()

# cv2.waitKey(0)
k = cv2.waitKey(0)  # & 0xFF (for 64 bit machines according to tut?)
if k == 27:              # wait for ESC key to exit
    cv2.destroyAllWindows()