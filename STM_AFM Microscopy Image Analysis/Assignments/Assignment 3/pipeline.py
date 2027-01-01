# EEA Winter Project - Assignment 3: Hybrid Texture- and Frequency-Aware Segmentation
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from scipy import ndimage as ndi
from skimage import io, color, exposure, filters, morphology, feature, segmentation, measure
from skimage.feature import local_binary_pattern, graycomatrix, graycoprops
from skimage.metrics import structural_similarity
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans
from sklearn.metrics import silhouette_score
import pywt

K = 3
WIN = 16          # block size (pixels) for local feature extraction
GLCM_LEVELS = 32

# ---------- Q1 preprocessing ----------
def to_gray01(img):
    if img.ndim == 3:
        img = color.rgb2gray(img[..., :3])
    img = img.astype(float)
    return exposure.rescale_intensity(img, out_range=(0, 1))

def remove_scanline_artefacts(img):
    """Row-wise then column-wise median correction (scan-line banding)."""
    out = img - (np.median(img, axis=1, keepdims=True) - np.median(img))   # rows
    out = out - (np.median(out, axis=0, keepdims=True) - np.median(out))   # cols
    return out

def correct_background(img, radius=25):
    """Morphological opening estimates slowly varying background; subtract it."""
    bg = morphology.opening(img, morphology.disk(radius))
    bg = filters.gaussian(bg, sigma=radius / 2)
    return img - bg

def preprocess(img):
    g = to_gray01(img)
    a = remove_scanline_artefacts(g)
    b = correct_background(a)
    return exposure.rescale_intensity(b, out_range=(0, 1))

# ---------- Q2 feature extraction (block-wise) ----------
def blocks(h, w, win=WIN):
    return h // win, w // win

def texture_features(gray, win=WIN):
    q = np.clip((gray * (GLCM_LEVELS - 1)).astype(np.uint8), 0, GLCM_LEVELS - 1)
    lbp = local_binary_pattern((gray * 255).astype(np.uint8), P=8, R=1, method="uniform")  # codes 0..9
    H, W = gray.shape
    gh, gw = blocks(H, W, win)
    feats = []
    for i in range(gh):
        for j in range(gw):
            sl = (slice(i * win, (i + 1) * win), slice(j * win, (j + 1) * win))
            lh, _ = np.histogram(lbp[sl], bins=10, range=(0, 10), density=True)
            glcm = graycomatrix(q[sl], distances=[1], angles=[0, np.pi / 2],
                                levels=GLCM_LEVELS, symmetric=True, normed=True)
            g = [graycoprops(glcm, p).mean() for p in
                 ("contrast", "energy", "homogeneity", "correlation")]
            feats.append(np.concatenate([lh, g]))
    return np.array(feats).reshape(gh, gw, -1)        # 10 LBP + 4 GLCM = 14

def frequency_features(gray, win=WIN, n_radial=4, n_angular=4):
    H, W = gray.shape
    gh, gw = blocks(H, W, win)
    yy, xx = np.mgrid[:win, :win] - win // 2
    r = np.hypot(yy, xx)
    theta = np.mod(np.arctan2(yy, xx), np.pi)         # 0..pi (symmetric spectrum)
    rmax = r.max() + 1e-9
    r_bin = np.minimum((r / rmax * n_radial).astype(int), n_radial - 1)
    t_bin = np.minimum((theta / np.pi * n_angular).astype(int), n_angular - 1)
    feats = []
    for i in range(gh):
        for j in range(gw):
            blk = gray[i * win:(i + 1) * win, j * win:(j + 1) * win]
            P = np.abs(np.fft.fftshift(np.fft.fft2(blk - blk.mean()))) ** 2
            tot = P.sum() + 1e-12
            radial = [P[r_bin == k].sum() / tot for k in range(n_radial)]
            angular = [P[t_bin == k].sum() / tot for k in range(n_angular)]
            # 2-level Wavelet: decompose LL1 again
            ll1, (h1, v1, d1) = pywt.dwt2(blk, "db2")
            ll2, (h2, v2, d2) = pywt.dwt2(ll1, "db2")
            subs = [ll2, h2, v2, d2, h1, v1, d1]
            en = np.array([np.sum(s ** 2) for s in subs])
            en = en / (en.sum() + 1e-12)
            feats.append(np.concatenate([radial, angular, en]))
    return np.array(feats).reshape(gh, gw, -1)        # 4 + 4 + 7 = 15

def colour_features(img_rgb01, win=WIN):
    hsv = color.rgb2hsv(img_rgb01)
    lab = color.rgb2lab(img_rgb01)
    chans = np.dstack([hsv, lab])                      # H,S,V,L,a,b
    H, W = chans.shape[:2]
    gh, gw = blocks(H, W, win)
    out = np.zeros((gh, gw, 12))
    for i in range(gh):
        for j in range(gw):
            blk = chans[i * win:(i + 1) * win, j * win:(j + 1) * win].reshape(-1, 6)
            out[i, j] = np.concatenate([blk.mean(0), blk.std(0)])
    return out

def to_colour(gray):
    """STM/AFM maps are single-channel; map to a perceptual colour scale so HSV/Lab are meaningful."""
    return plt.get_cmap("viridis")(gray)[..., :3]

# ---------- Q3 fusion and segmentation ----------
def zscore(F):
    gh, gw, d = F.shape
    return StandardScaler().fit_transform(F.reshape(-1, d)).reshape(gh, gw, d)

def cluster(F, k=K, seed=0):
    gh, gw, d = F.shape
    km = KMeans(n_clusters=k, n_init=10, random_state=seed).fit(F.reshape(-1, d))
    return km.labels_.reshape(gh, gw)

def upsample(labels, shape, win=WIN):
    """Blocks -> pixels. Leftover border pixels (shape not divisible by win) take the nearest block label."""
    up = np.kron(labels, np.ones((win, win), dtype=int))
    H, W = shape
    up = np.pad(up, ((0, max(0, H - up.shape[0])), (0, max(0, W - up.shape[1]))), mode="edge")
    return up[:H, :W]

# ---------- Q4 metrics ----------
def fragmentation(labels_px):
    """Average number of connected components per class (1.0 = no fragmentation)."""
    counts = [measure.label(labels_px == c, connectivity=1).max() for c in np.unique(labels_px)]
    return float(np.mean(counts))

def boundary_density(labels_px):
    return float(segmentation.find_boundaries(labels_px).mean())

def class_entropy(labels_px):
    p = np.bincount(labels_px.ravel(), minlength=K) / labels_px.size
    p = p[p > 0]
    return float(-(p * np.log2(p)).sum())
