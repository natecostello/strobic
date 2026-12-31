import numpy as np
import cv2
import itertools
from matplotlib import pyplot as plt
import utils

img1 = cv2.imread('action_test/1_full.png')
img2 = cv2.imread('action_test/2_full.png')
# img3 = cv2.imread('action_test/3_full.png')
# key_image = img2
# images = [img1, img3]

utils.matchImagePair(img1,img2)
