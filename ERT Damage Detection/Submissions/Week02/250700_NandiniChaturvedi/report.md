
# Week 2 Report: ERT Damage Detection

## Part A: Dataset Analysis

The dataset contains 300 frames, with 208 readings per frame.

- Intact frames: 60
- Crack-like frames: 127
- Moisture-like frames: 113

The dataset contains both crack-like and moisture-like defects.

![Figure 1](figures/figures/fig1.png)
## Part B: What ERT Can See

The peak voltage change generally increases with distance from the centre.

- Median peak for distance below 0.3: 0.0037285
- Median peak for distance above 0.7: 0.0510979
- Near/Far ratio: 0.07297
- Weak damaged frames: 19

This suggests that defects farther from the centre generally produce stronger signals.

![Figure 2](figures/figures/fig2.png)

## Part C: Ridge Regression

Ridge regression was used to estimate defect locations from ERT measurements.
### C1: Raw voltage features

-Test error at smallest lambda: 1.3488884506089955
-Best test error: 0.5634631990763005
-Baseline error: 0.5634383666291278

### C2: Absolute voltage features
- Training error at smallest lambda: 1.6680442250343063e-06
- Test error at smallest lambda: 0.7341622555460823
- Training error at best lambda: 0.3099693356533266
- Test error at best lambda: 0.3308350681660695
- Training error at largest lambda: 0.5648892370783473
- Test error at largest lambda: 0.5623226231921397

![Figure 3](figures/figures/fig3.png)

![Figure 4](figures/figures/fig4.png)

### C4: Prediction and Evaluation
- Mean position error: 0.29334463983540654
- Mean error (distance < 0.4): 0.20332604827614875
- Mean error (distance > 0.6): 0.3222555052478763
- Mean predicted distance: 0.33452795234758104
- Mean actual distance: 0.5317105564449518
