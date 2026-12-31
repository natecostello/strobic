import numpy as np
import cv2
import utils


# img1 = cv2.imread('action_test/1_alt_3.jpg')
# img2 = cv2.imread('action_test/2_alt_3.jpg')
# img3 = cv2.imread('action_test/3_alt_3.jpg')

# img1 = cv2.imread('action_test/1_alt_2.jpg')
# img2 = cv2.imread('action_test/2_alt_2.jpg')
# img3 = cv2.imread('action_test/3_alt_2.jpg')

# img1 = cv2.imread('action_test/1_alt_1.jpg')
# img2 = cv2.imread('action_test/2_alt_1.jpg')
# img3 = cv2.imread('action_test/3_alt_1.jpg')

# img1 = cv2.imread('action_test/1_alt.jpg')
# img2 = cv2.imread('action_test/2_alt.jpg')
# img3 = cv2.imread('action_test/3_alt.jpg')

img1 = cv2.imread('action_test/1_full.png')
img2 = cv2.imread('action_test/2_full.png')
img3 = cv2.imread('action_test/3_full.png')

# img1 = cv2.imread('action_test/1_med.png')
# img2 = cv2.imread('action_test/2_med.png')
# img3 = cv2.imread('action_test/3_med.png')
# img1 = cv2.imread('action_test/1_small.png')
# img2 = cv2.imread('action_test/2_small.png')
# img3 = cv2.imread('action_test/3_small.png')

# testing utils.matchImagePair ################
# result12 = utils.matchImagePair(img1, img2)
# result21 = utils.matchImagePair(img2, img1)
# result13 = utils.matchImagePair(img1, img3)
# result31 = utils.matchImagePair(img3, img1)
# result32 = utils.matchImagePair(img3, img2)
# result23 = utils.matchImagePair(img2, img3)

# print 'result12:'
# print 'score= ' + str(result12[0])
# print 'h='
# print result12[1]

# print 'result21:'
# print 'score= ' + str(result21[0])
# print 'h='
# print result21[1]

# print 'result13:'
# print 'score= ' + str(result13[0])
# print 'h='
# print result13[1]

# print 'result31:'
# print 'score= ' + str(result31[0])
# print 'h='
# print result31[1]

# print 'result32:'
# print 'score= ' + str(result32[0])
# print 'h='
# print result32[1]

# print 'result23:'
# print 'score= ' + str(result23[0])
# print 'h='
# print result23[1]

# testing utils.alignImages ################
imageList = [img1, img2, img3]
alignedImages = utils.alignImages(imageList)
masks = utils.maskImages(alignedImages)

for i in range(len(alignedImages)):
    filename = str(i) + '.png'
    cv2.imwrite(filename, alignedImages[i])
    filename = str(i) + 'fg_mask.png'
    cv2.imwrite(filename, masks[i][2])
    filename = str(i) + 'bg_mask.png'
    cv2.imwrite(filename, masks[i][1])
    filename = str(i) + 'open_bg_mask.png'
    cv2.imwrite(filename, utils.openMask(masks[i][1]))

im_fg = []
im_bg = []

keyImage = alignedImages[0]
for i in range(len(alignedImages)):

    bgmask = utils.closeMask(masks[i][1])
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    bgmask = utils.openMask(bgmask)
    fgmask = cv2.bitwise_not(bgmask)
    im_fg.append(cv2.bitwise_and(alignedImages[i], alignedImages[i], mask=bgmask))
    if i != 0:
        keyImage = cv2.bitwise_and(keyImage, keyImage, mask=fgmask)
    filename = str(i) + 'fg.png'
    cv2.imwrite(filename, im_fg[i])
    filename = str(i) + 'bg.png'
    # cv2.imwrite(filename, im_bg[i])
cv2.imwrite('0keyImage.png', keyImage)

for i in range(len(alignedImages)):
    keyImage = cv2.bitwise_or(keyImage, im_fg[i])

cv2.imwrite('keyImage.png', keyImage)
