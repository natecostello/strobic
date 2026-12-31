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
# key_image = img2
# images = [img1, img3]

# Soph jump
# img1 = cv2.imread('action_test/DSC_0700.jpg')
# img2 = cv2.imread('action_test/DSC_0702.jpg')
# img3 = cv2.imread('action_test/DSC_0704.jpg')
# key_image = img2
# images = [img1, img3]

# Nate subset
# img1 = cv2.imread('action_test/1_full.png')
# img2 = cv2.imread('action_test/2_full.png')
# img3 = cv2.imread('action_test/3_full.png')
# key_image = img2
# images = [img1, img3]

# Nate big jump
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

# Nate big jump 2
img1 = cv2.imread('action_test/DSC_0228.jpg')
img2 = cv2.imread('action_test/DSC_0229.jpg')
img3 = cv2.imread('action_test/DSC_0230.jpg')
img4 = cv2.imread('action_test/DSC_0231.jpg')
img5 = cv2.imread('action_test/DSC_0232.jpg')
img6 = cv2.imread('action_test/DSC_0233.jpg')
img7 = cv2.imread('action_test/DSC_0234.jpg')
img8 = cv2.imread('action_test/DSC_0235.jpg')
img9 = cv2.imread('action_test/DSC_0236.jpg')
imgA = cv2.imread('action_test/DSC_0237.jpg')
imgB = cv2.imread('action_test/DSC_0238.jpg')
imgC = cv2.imread('action_test/DSC_0239.jpg')
imgD = cv2.imread('action_test/DSC_0240.jpg')
imgE = cv2.imread('action_test/DSC_0241.jpg')
imgF = cv2.imread('action_test/DSC_0242.jpg')
imgG = cv2.imread('action_test/DSC_0243.jpg')

key_image = img9
images = [img1, img2, img3, img4, img5, img6, img8, img9, imgA, imgB, imgC, imgD, imgE, imgF, imgG]

# Greg Ski Jump
# img1 = cv2.imread('action_test/IMG_3488.jpg')
# img2 = cv2.imread('action_test/IMG_3489.jpg')
# img3 = cv2.imread('action_test/IMG_3490.jpg')
# img4 = cv2.imread('action_test/IMG_3491.jpg')
# img5 = cv2.imread('action_test/IMG_3492.jpg')
# img6 = cv2.imread('action_test/IMG_3493.jpg')
# img7 = cv2.imread('action_test/IMG_3494.jpg')
# img8 = cv2.imread('action_test/IMG_3495.jpg')
# key_image = img4
# images = [img1, img2, img3, img5, img6, img7, img8]


# jeff f15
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

# Reid wipeout
# img1 = cv2.imread('action_test/DSC_0062.jpg')
# img2 = cv2.imread('action_test/DSC_0063.jpg')
# img3 = cv2.imread('action_test/DSC_0064.jpg')
# img4 = cv2.imread('action_test/DSC_0065.jpg')
# img5 = cv2.imread('action_test/DSC_0066.jpg')
# img6 = cv2.imread('action_test/DSC_0067.jpg')
# img7 = cv2.imread('action_test/DSC_0068.jpg')
# key_image = img5
# images = [img2, img6, img7]

# # Soph Jump
# # img1 = cv2.imread('action_test/DSC_0892.jpg')
# img2 = cv2.imread('action_test/DSC_0893.jpg')
# # img3 = cv2.imread('action_test/DSC_0894.jpg')
# img4 = cv2.imread('action_test/DSC_0895.jpg')
# # img5 = cv2.imread('action_test/DSC_0896.jpg')
# img6 = cv2.imread('action_test/DSC_0897.jpg')
# # img7 = cv2.imread('action_test/DSC_0898.jpg')
# img8 = cv2.imread('action_test/DSC_0899.jpg')
# # key_image = img5
# # images = [img1, img2, img3, img4, img6, img7, img8]
# key_image = img4
# images = [img2, img6]

# Mar High Jump
# img1 = cv2.imread('action_test/DSC_0042.jpg')
# img2 = cv2.imread('action_test/DSC_0043.jpg')
# img3 = cv2.imread('action_test/DSC_0044.jpg')
# img4 = cv2.imread('action_test/DSC_0045.jpg')
# img5 = cv2.imread('action_test/DSC_0046.jpg')
# img6 = cv2.imread('action_test/DSC_0047.jpg')
# img7 = cv2.imread('action_test/DSC_0048.jpg')
# key_image = img5
# images = [img1, img2, img3, img4, img6, img7]

# Jeff High Jump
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

for alimg in aligned_images:
    final_image = cv2.addWeighted(final_image, 0.8, alimg, 0.2, 0)


# testing color averaging
aligned_images.append(key_image)
diffColor_image = utils.computeBRGColorMaxDiff(aligned_images)

# w_img2 = utils.alignImagePair(match[1], img2, key_image)
# w_img2 = utils.alignImagePair(match[1], img1, key_image)
# w_img3 = utils.alignImagePair(match2[1], img3, key_image)
# img_sum = cv2.addWeighted(key_image, 0.5, w_img2, 0.5, 0)
# img_sum = cv2.addWeighted(img_sum, 0.66, w_img3, 0.33, 0)

# contours:
# imgray = cv2.cvtColor(diffColor_image,cv2.COLOR_BGR2GRAY)
# ret,thresh = cv2.threshold(imgray,1,255,0)
# blank_image = np.zeros((key_image.shape[0], key_image.shape[1], 3), np.uint8)
# blank_image, contours, hierarchy = cv2.findContours(thresh,cv2.RETR_TREE,cv2.CHAIN_APPROX_SIMPLE)
# cnt = contours[0]
# cv2.drawContours(img_sum, [cnt], 0, (10,255,10), 10)

# x,y,w,h = cv2.boundingRect(cnt)
# cv2.rectangle(img_sum, (x,y), (x+w,y+h), (255, 255, 255), 3)
# diffColor_image = diffColor_image[y:y+h, x:x+w]
# cv2.imwrite('final.png', final_image)
cv2.imwrite('diff.png', diffColor_image)
blur = cv2.GaussianBlur(diffColor_image, (5,5),0)
blur = cv2.GaussianBlur(diffColor_image, (5,5),0)
cv2.imwrite('diff_blur.png', blur)
# w_img2 = utils.alignImagePair(match[1], img2, img1)
# plt.imshow(w_img2, cmap='gray', interpolation='bicubic')
# plt.imshow(final_image, cmap='gray', interpolation='bicubic')
# plt.show()

# return (min_x, min_y, max_x, max_y)
