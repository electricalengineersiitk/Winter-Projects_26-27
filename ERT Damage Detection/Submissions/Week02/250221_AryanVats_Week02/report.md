# Week 2 – ERT damage detection

ID: 250221_AryanVats

AI assistance was used for installation of files

## A2

Of the 300 frames, 60 are intact, 127 are crack-like and 113 are moisture-like. A real experiment gives us noisy voltage differences, like `dv`. The simulation also gives us `dv_clean`, so we can isolate the effect of the defect and compare it with the noise level.

## A3

![Figure 1](figures/fig1.png)

The largest excursion is positive for crack-like frame 18 (+0.09487 at radius 0.657) and negative for moisture-like frame 4 (−0.06865 at radius 0.602).  
The curves are not exact mirror images: the two defects are at different locations.

## B2

![Figure 2](figures/fig2.png)

The median peak rises from 0.003193 near the centre (distance < 0.3, 38 frames) to 0.064731 near the edge (distance > 0.7, 43 frames). Dividing the second by the first gives **20.27**, close to the lecture estimate of 20.

Of the 240 damaged frames, 27 fall below the 0.003 threshold. All 27 lie within 0.4 of the centre, at distances ranging from 0.030 to 0.397.

## C1

![Figure 3](figures/fig3.png)

At λ = 1e-10, the test RMS error is 1.452295. Even the lowest error in the sweep (0.540934 at λ = 100) is slightly worse than simply guessing the centre (0.540896).

Figure 1 shows a sign reversal in the dominant peaks. Imagine switching a crack for a moisture defect at the same location. If the voltage changes reverse sign, a linear model must reverse the predicted coordinates too, even though the target coordinates have not moved.

## C2

![Figure 4](figures/fig4.png)

| Lambda | Train RMS error | Test RMS error |
|---|---:|---:|
| 1e-10 | 0.000001892 | 0.724313 |
| 0.01 (best test value) | 0.246665 | 0.294581 |
| 100 | 0.527224 | 0.539805 |

Taking absolute values makes the feature representation less sensitive to whether the conductivity change is positive or negative. The best test error is substantially lower than the centre baseline.

## C3

(a) At lambda = 1e-10, the training error is approximately 0.000001892. There are only 168 training frames but 208 coefficients per output coordinate. The system is underdetermined, so a sufficiently flexible model with almost no regularisation can nearly interpolate the training targets, including effects of noise.

(b) At lambda = 100, the train and test RMS errors are 0.527224 and 0.539805 respectively, approaching the corresponding centre-guess errors 0.528182 and 0.540896. The penalty makes the fitted coefficients small, so predicted coordinates tend towards zero.

(c) The left of the U-curve is the overfitting side: almost zero training error but a test error of 0.724313 at the smallest lambda. The right side is underfitting: excessive regularisation shrinks coefficients and loses useful location information. The best sampled trade-off is lambda = 0.01.

## C4

The prediction in predictions.md was recorded before computing these group errors. At lambda = 0.01:

| True location group | Number of test frames | Mean position error | Mean predicted radius | Mean true radius |
|---|---:|---:|---:|---:|
| Centre (distance <0.4) | 25 | 0.161191 | 0.106627 | 0.265230 |
| Edge (distance >0.6) | 24 | 0.300335 | 0.657611 | 0.718336 |

The prediction was wrong. The mean error near the edge was 0.300335, nearly twice the error near the centre (0.161191). Figure 2 shows that outer defects produce stronger signals, but that did not translate into more accurate locations.

Across all 72 test frames, the mean predicted radius was 0.357305, compared with a true mean of 0.500837. Predictions tended to fall inward. A guess close to the origin can still be fairly close to a central defect. For outer defects, even a good estimate of radius can miss the location if the direction is wrong. The group averages alone cannot tell us how much of the error came from direction.
