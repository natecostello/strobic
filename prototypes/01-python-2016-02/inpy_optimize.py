import cv2
import utils
from matplotlib import pyplot as plt
import numpy as np

# img1 = cv2.imread('action_test/1_alt_3.jpg')
# img2 = cv2.imread('action_test/2_alt_3.jpg')
# img3 = cv2.imread('action_test/3_alt_3.jpg')

# img1 = cv2.imread('action_test/DSC_0132.jpg')
# img2 = cv2.imread('action_test/DSC_0133.jpg')
# img3 = cv2.imread('action_test/DSC_0134.jpg')

# img1 = cv2.imread('action_test/DSC_0700.jpg')
# img2 = cv2.imread('action_test/DSC_0702.jpg')
# img3 = cv2.imread('action_test/DSC_0704.jpg')

img1 = cv2.imread('action_test/1_full.png')
img2 = cv2.imread('action_test/2_full.png')
img3 = cv2.imread('action_test/3_full.png')
key_image = img2
images = [img1, img3]

# img1 = cv2.imread('action_test/DSC_0584.jpg')
# img2 = cv2.imread('action_test/DSC_0585.jpg')
# img3 = cv2.imread('action_test/DSC_0586.jpg')
# img4 = cv2.imread('action_test/DSC_0587.jpg')
# img5 = cv2.imread('action_test/DSC_0588.jpg')
# img6 = cv2.imread('action_test/DSC_0589.jpg')
# img7 = cv2.imread('action_test/DSC_0590.jpg')
# img8 = cv2.imread('action_test/DSC_0591.jpg')
# img9 = cv2.imread('action_test/DSC_0593.jpg')
# imgA = cv2.imread('action_test/DSC_0594.jpg')
# imgB = cv2.imread('action_test/DSC_0595.jpg')
# key_image = img7
# images = [img1, img2, img3, img4, img5, img6, img8, img9, imgA, imgB]

# img1 = cv2.imread('action_test/DSC_0314.jpg')
# img2 = cv2.imread('action_test/DSC_0315.jpg')
# img3 = cv2.imread('action_test/DSC_0316.jpg')
# img4 = cv2.imread('action_test/DSC_0317.jpg')
# img5 = cv2.imread('action_test/DSC_0318.jpg')
# img6 = cv2.imread('action_test/DSC_0319.jpg')
# img7 = cv2.imread('action_test/DSC_0320.jpg')
# img8 = cv2.imread('action_test/DSC_0321.jpg')
# img9 = cv2.imread('action_test/DSC_0322.jpg')
# key_image = img5
# images = [img1, img2, img3, img4, img6, img7, img8, img9]

# img1 = cv2.imread('action_test/DSC_0062.jpg')
# img2 = cv2.imread('action_test/DSC_0063.jpg')
# img3 = cv2.imread('action_test/DSC_0064.jpg')
# img4 = cv2.imread('action_test/DSC_0065.jpg')
# img5 = cv2.imread('action_test/DSC_0066.jpg')
# img6 = cv2.imread('action_test/DSC_0067.jpg')
# img7 = cv2.imread('action_test/DSC_0068.jpg')
# key_image = img7
# images = [img6]

# # img1 = cv2.imread('action_test/DSC_0042.jpg')
# img2 = cv2.imread('action_test/DSC_0043.jpg')
# img3 = cv2.imread('action_test/DSC_0044.jpg')
# img4 = cv2.imread('action_test/DSC_0045.jpg')
# # img5 = cv2.imread('action_test/DSC_0046.jpg')
# img6 = cv2.imread('action_test/DSC_0047.jpg')
# img7 = cv2.imread('action_test/DSC_0048.jpg')
# key_image = img4
# images = [img2, img3, img6, img7]


# img1 = cv2.imread('action_test/DSC_0174.jpg')
# img2 = cv2.imread('action_test/DSC_0175.jpg')
# img3 = cv2.imread('action_test/DSC_0176.jpg')
# img4 = cv2.imread('action_test/DSC_0177.jpg')
# img5 = cv2.imread('action_test/DSC_0178.jpg')
# key_image = img4
# images = [img1, img2, img3, img5]



# img1 = cv2.imread('action_test/1_med.png')
# img2 = cv2.imread('action_test/2_med.png')
# img3 = cv2.imread('action_test/3_med.png')

# key_image = utils.setCanvas(img1, [img2, img3])
# key_image = img2
# images = [img1, img3]


key_image = utils.setCanvas(key_image, images)
final_image = key_image
# match = utils.matchImagePair(key_image, img2)
matches = []
for img in images:
    matches.append(utils.matchImagePair(key_image, img))

aligned_images = []
for match in matches:
    aligned_images.append(utils.alignImagePair(match[1], match[3], key_image))

# testing color averaging
aligned_images.append(key_image)
# diffColor_image = utils.computeBRGColorMaxDiff(aligned_images)
# diffColor_image = utils.computeBRGColorMaxDiffOp(aligned_images)
diffColor_image = utils.computeBRGColorMaxDiffOp(aligned_images)

cv2.imwrite('diff.png', diffColor_image)
blur = cv2.GaussianBlur(diffColor_image, (5,5),0)
blur = cv2.GaussianBlur(diffColor_image, (5,5),0)
cv2.imwrite('diff_blur.png', blur)
