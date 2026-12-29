# Image and Video Colorization (Group 2)

CNN models that colorize grayscale images, and a video frame by frame, trained from scratch on 40,000 ImageNet images (10 classes).

| File | What it does |
|---|---|
| `colorization_data.ipynb` | Builds the dataset: 224x224 images, 36,000 train / 4,000 validation |
| `P2_real_training.ipynb` | Trains the simple encoder-decoder (B0) and U-Net (E1) |
| `P3_experiments.ipynb` | Trains U-Net with MAE loss (E2) and in LAB colour space (E3) |
| `P3_comparison.ipynb` | Compares all four models and selects the best |
| `P4_video.ipynb` | Colorizes a video with E3 |
| `P1_failures.ipynb` | Shows where the model fails |

## Results

| Model | PSNR (dB) | Colour error (ab MAE) |
|---|---|---|
| B0 | 20.07 | 11.59 |
| E1 | 21.98 | 11.30 |
| E2 | 22.26 | 10.79 |
| E3 (chosen) | 21.86 | 10.79 |

## How to run

Run on Kaggle in the order of the table. Each notebook needs the outputs of earlier ones attached as inputs. The dataset and trained model files are not included here.
