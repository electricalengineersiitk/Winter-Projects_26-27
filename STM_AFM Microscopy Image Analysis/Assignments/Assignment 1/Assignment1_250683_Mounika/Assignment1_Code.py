# -*- coding: utf-8 -*-
"""STM/AFM Project - Assignment 1 (Week 1: Image Processing Foundations)

Complete Python source code for Parts A to E.
Run it in Google Colab. Upload your images first, or change IMG_DIR.

Files the code needs (inside IMG_DIR):
    images.jpg        colour image          (Part A and Part D)
    image.jpg         grayscale test image  (Part B and Part C)
    low_contrast.jpg  low-contrast image    (Part E, Q3)
    noisy.jpg         noisy image           (Part E, Q3)
    object.jpg        image with an object  (Part E, Q3)
"""

import numpy as np
import matplotlib.pyplot as plt
import cv2

IMG_DIR = "/content/"      # folder that holds your images (Colab default)


def load(name, flag=cv2.IMREAD_COLOR):
    """Read an image. Stop with a clear message if the file is missing."""
    img = cv2.imread(IMG_DIR + name, flag)   # cv2.imread gives None if the path is wrong
    if img is None:
        raise FileNotFoundError("Cannot read " + IMG_DIR + name)
    return img


# =====================================================================
# PART A - Digital Image Fundamentals (Q4)
# =====================================================================

C = np.random.randint(1,100,size=(5,5),dtype=np.uint8)
print("Shape = {}".format(C.shape))
print("Size = {}".format(C.size))
print("Dimensions = {}".format(C.ndim))
print("Data type = {}".format(C.dtype))
m = int(input("Row to be extracted (1-5): "))
print(C[m-1,:])
print("Mean and standard deviation of the row are {} and {}".format(np.mean(C[m-1,:]),np.std(C[m-1,:])))

n = int(input("Column to be extracted: (1-5)"))
print(C[:,n-1])
print("Mean and standard deviation of the column are {} and {}".format(np.mean(C[:,n-1]),np.std(C[:,n-1])))

D = cv2.imread("/content/images.jpg")
height,width,channels = D.shape
print("Shape = {}".format(D.shape))
print("Height = {}, Width = {}, Channels = {}".format(height,width,channels))
gray = cv2.cvtColor(D, cv2.COLOR_BGR2GRAY)
hsv = cv2.cvtColor(D, cv2.COLOR_BGR2HSV)

plt.figure(figsize=(12, 6))
plt.subplot(2, 3, 1); plt.imshow(cv2.cvtColor(D, cv2.COLOR_BGR2RGB)); plt.title("Original (RGB)")
plt.subplot(2, 3, 2); plt.imshow(gray, cmap="gray", vmin=0, vmax=255); plt.title("Grayscale")
plt.subplot(2, 3, 3); plt.imshow(hsv); plt.title("HSV (shown as RGB)")
plt.subplot(2, 3, 4); plt.imshow(hsv[:, :, 0], cmap="gray"); plt.title("H (hue)")
plt.subplot(2, 3, 5); plt.imshow(hsv[:, :, 1], cmap="gray"); plt.title("S (saturation)")
plt.subplot(2, 3, 6); plt.imshow(hsv[:, :, 2], cmap="gray"); plt.title("V (value)")
plt.tight_layout()
plt.show()


# =====================================================================
# PART B - Histograms and Enhancement (Q4)
# =====================================================================

E = cv2.imread("/content/image.jpg",cv2.IMREAD_GRAYSCALE)
#plt.hist(E.ravel(),256,[0,256])
E_flt = E.astype(np.float32) # to prevent overflow
E_stretch = np.round(255*(E_flt-E_flt.min())/(E_flt.max()-E_flt.min())).astype(np.uint8) #uses stretch formula
#plt.hist(E_stretch.ravel(),256,[0,256])
plt.imshow(E_stretch,cmap='gray')



E_equal = cv2.equalizeHist(E)
E_CLAHE = cv2.createCLAHE(clipLimit=2.0,tileGridSize=(8,8)).apply(E)
plt.figure(figsize=(16, 7))

plt.subplot(2, 4, 1); plt.imshow(E, cmap="gray", vmin=0, vmax=255); plt.title("Original")
plt.subplot(2, 4, 2); plt.imshow(E_stretch, cmap="gray", vmin=0, vmax=255); plt.title("Stretched")
plt.subplot(2, 4, 3); plt.imshow(E_equal, cmap="gray", vmin=0, vmax=255); plt.title("Equalised")
plt.subplot(2, 4, 4); plt.imshow(E_CLAHE, cmap="gray", vmin=0, vmax=255); plt.title("CLAHE")

plt.subplot(2, 4, 5); plt.hist(E.ravel(), bins=256, range=(0, 256))
plt.subplot(2, 4, 6); plt.hist(E_stretch.ravel(), bins=256, range=(0, 256))
plt.subplot(2, 4, 7); plt.hist(E_equal.ravel(), bins=256, range=(0, 256))
plt.subplot(2, 4, 8); plt.hist(E_CLAHE.ravel(), bins=256, range=(0, 256))

plt.tight_layout()
plt.show()


# =====================================================================
# PART C - Noise Reduction and Filtering (Q4)
# =====================================================================

# (b) Gaussian noise
noise = np.random.normal(0,25,E.shape) #random noise for each pixel with the noise matrix having same shape as the original matrix
E_gauss = np.clip(E+ noise,0,255).astype(np.uint8) #adds noise to matrix, ensures values lie in the allowed range (0-255) and converts it back to image format

# (b) salt-and-pepper noise
E_salt = E.copy()
r = np.random.random(E.shape) #generates random numbers from 0-1 (default) for each pixel in the matrix
E_salt[r<0.02] = 0
E_salt[r>0.98] = 255 # makes pixels where the corresponding value in r matrix<0.02 have a value of 0 and greater than 0.98 have a vallue of 255

# (c) apply the four filters to one noisy image
def apply_filters(noisy):
    mean = cv2.blur(noisy, (5,5)) #blurs entries with a 5x5 mean filter centred at it
    gauss = cv2.GaussianBlur(noisy, (5,5), 0) # weirdly weighted average using powers of e. center units weigh more
    median = cv2.medianBlur(noisy, 5) # each pixel becomes the middle value of it's neighbours. ignores it's own value
    bilateral = cv2.bilateralFilter(noisy,9,75,75) # averages only neighbours with similar brightness
    return [mean, gauss, median, bilateral]

filt_names = ["Mean", "Gaussian", "Median", "Bilateral"]
res_gauss = apply_filters(E_gauss)                  # filters on the Gaussian-noise image
res_salt = apply_filters(E_salt)                    # filters on the salt-and-pepper image

# (e) original, noisy and filtered images. Row 1: Gaussian noise. Row 2: salt-and-pepper noise
imgs = [E_gauss] + res_gauss + [E_salt] + res_salt
names = ["Gauss noise"] + filt_names + ["S&P noise"] + filt_names

plt.figure(figsize=(15, 6))
for i in range(10):
    plt.subplot(2, 5, i + 1); plt.imshow(imgs[i], cmap="gray", vmin=0, vmax=255); plt.title(names[i])
plt.tight_layout()
plt.show()

# (d) Sobel edge detection
def sobel(img):
    gx  = cv2.Sobel(img, cv2.CV_64F, 1, 0) # change in intensity in x direction
    gy  = cv2.Sobel(img, cv2.CV_64F, 0, 1) # change in intensity in y direction
    mag = np.sqrt(gx**2 + gy**2) # combines both
    return gx, gy, mag

# Rows: noisy (no filter), best filter for Gaussian noise, best filter for salt-and-pepper noise
rows = [("Gauss noise, no filter", E_gauss),
        ("Gauss noise + bilateral", res_gauss[3]),
        ("S&P noise + median", res_salt[2])]

plt.figure(figsize=(12, 10))
for k, (label, img) in enumerate(rows):
    gx, gy, mag = sobel(img)
    for j, (g, nm) in enumerate([(gx, "Gx"), (gy, "Gy"), (mag, "Magnitude")]):
        plt.subplot(3, 3, 3 * k + j + 1); plt.imshow(g, cmap="gray"); plt.title(label + ": " + nm, fontsize=9)
plt.tight_layout()
plt.show()


# =====================================================================
# PART D - Masking and Segmentation (Q4)
# =====================================================================

t_mid, mask_mid = cv2.threshold(gray, 127, 255, cv2.THRESH_BINARY) #image was already converted into grayscale in part A, t is fixed to be 127
t_otsu, mask_otsu = cv2.threshold(gray, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU) # t is solved for and optimised
mask_adapt = cv2.adaptiveThreshold(gray, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C,cv2.THRESH_BINARY, 11, 2) # t is different for each pixel
print("Otsu threshold T =", t_otsu)

# (e) use each mask to extract the foreground (the object on a black background)
fg_mid = cv2.bitwise_and(gray, gray, mask=mask_mid)
fg_otsu = cv2.bitwise_and(gray, gray, mask=mask_otsu)
fg_adapt = cv2.bitwise_and(gray, gray, mask=mask_adapt)

# (f) display and compare
plt.figure(figsize=(14, 7))
plt.subplot(2, 4, 1); plt.imshow(gray, cmap="gray", vmin=0, vmax=255); plt.title("Original")
plt.subplot(2, 4, 2); plt.imshow(mask_mid, cmap="gray", vmin=0, vmax=255); plt.title("Binary T=127")
plt.subplot(2, 4, 3); plt.imshow(mask_otsu, cmap="gray", vmin=0, vmax=255); plt.title(f"Otsu T={t_otsu:.0f}")
plt.subplot(2, 4, 4); plt.imshow(mask_adapt, cmap="gray", vmin=0, vmax=255); plt.title("Adaptive")
plt.subplot(2, 4, 6); plt.imshow(fg_mid, cmap="gray", vmin=0, vmax=255); plt.title("Foreground: Binary")
plt.subplot(2, 4, 7); plt.imshow(fg_otsu, cmap="gray", vmin=0, vmax=255); plt.title("Foreground: Otsu")
plt.subplot(2, 4, 8); plt.imshow(fg_adapt, cmap="gray", vmin=0, vmax=255); plt.title("Foreground: Adaptive")
plt.tight_layout()
plt.show()


# =====================================================================
# PART E - Evaluation and Practical Analysis
# =====================================================================

# ---------- Q4: compare a predicted mask with a ground-truth mask ----------

def evaluate(pred, gt):
    pred = pred.astype(bool)          # change 0/1 values to False/True
    gt = gt.astype(bool)

    TP = np.sum(pred & gt)            # predicted object, really object
    FP = np.sum(pred & ~gt)           # predicted object, really background
    TN = np.sum(~pred & ~gt)          # predicted background, really background
    FN = np.sum(~pred & gt)           # predicted background, really object

    iou = TP / (TP + FP + FN)         # overlap divided by union
    dice = 2 * TP / (2 * TP + FP + FN)    # Dice formula from the assignment
    return TP, FP, TN, FN, iou, dice

# Ground truth: a 10x10 image with a 6x6 square object
gt = np.zeros((10, 10), dtype=np.uint8)
gt[2:8, 2:8] = 1

# Test 1: perfect prediction
pred1 = gt.copy()

# Test 2: prediction is too big (more FP)
pred2 = np.zeros((10, 10), dtype=np.uint8)
pred2[1:9, 1:9] = 1

# Test 3: prediction is too small (more FN)
pred3 = np.zeros((10, 10), dtype=np.uint8)
pred3[3:6, 3:6] = 1

# Run the function on each pair and print the results
for name, pred in [("Test 1: perfect", pred1),
                   ("Test 2: too big", pred2),
                   ("Test 3: too small", pred3)]:
    TP, FP, TN, FN, iou, dice = evaluate(pred, gt)
    print(name)
    print(f"  TP={TP}  FP={FP}  TN={TN}  FN={FN}")
    print(f"  IoU={iou:.3f}  Dice={dice:.3f}\n")


# ---------- Q3: analyse one image (call it once for each of your 3 images) ----------

def analyse(name, title, enhance=None, filt=None):
    img = load(name, cv2.IMREAD_GRAYSCALE)             # read as grayscale
    work = img.copy()                                  # keep the original safe

    # (b) enhancement: "clahe" or "stretch", or None to skip
    if enhance == "clahe":
        work = cv2.createCLAHE(clipLimit=2.0, tileGridSize=(8, 8)).apply(work)
    elif enhance == "stretch":
        f = work.astype(np.float32)
        work = ((f - f.min()) / (f.max() - f.min()) * 255).astype(np.uint8)
    enh = work.copy()

    # (c) filtering: "median" or "bilateral", or None to skip
    if filt == "median":
        work = cv2.medianBlur(work, 5)
    elif filt == "bilateral":
        work = cv2.bilateralFilter(work, 9, 75, 75)
    fil = work.copy()

    # (d) segmentation: Otsu threshold on the processed image
    t, seg = cv2.threshold(fil, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)

    images = [img, enh, fil, seg]
    names = ["Original", "Enhanced", "Filtered", f"Otsu T={t:.0f}"]

    plt.figure(figsize=(14, 6))
    for i in range(4):
        plt.subplot(2, 4, i + 1)                        # top row: images
        plt.imshow(images[i], cmap="gray", vmin=0, vmax=255)
        plt.title(names[i])
        plt.subplot(2, 4, i + 5)                        # bottom row: histograms
        plt.hist(images[i].ravel(), bins=256, range=(0, 256))
    plt.suptitle(title)
    plt.tight_layout()
    plt.show()

# Change the file names to the images you have
analyse("low_contrast.jpg", "Low-contrast image", enhance="clahe", filt=None)
analyse("noisy.jpg",        "Noisy image",        enhance=None,    filt="median")
analyse("object.jpg",       "Object image",       enhance=None,    filt=None)
