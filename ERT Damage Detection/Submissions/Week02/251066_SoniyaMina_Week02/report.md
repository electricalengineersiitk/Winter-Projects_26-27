# Week 2 report: 251066_SoniyaMina

## Q-A2
My file has **60 intact, 130 crack-like and 110 moisture-like** frames (300 in total). A real experiment gives you `dv`, because measurements always contain noise. `dv_clean` can only exist in a simulation, where we know the true defect, so we keep it only to study the physics without noise. Fitting or judging a method on `dv_clean` would be unrealistically optimistic.

## Q-A3
![Figure 1](figures/fig1.png)

Crack-like (frame 5, distance 0.809) and moisture-like (frame 4, distance 0.755) give curves of almost the same shape but opposite sign. The crack curve is mostly positive (min -0.0091, max +0.0567) and the moisture curve is mostly negative (min -0.0590, max +0.0063).

## Q-B2
![Figure 2](figures/fig2.png)

The median largest |dv_clean| is **0.00338** for defects closer than 0.3 (n = 27) and **0.0530** for defects farther than 0.7 (n = 52). The ratio outer/inner is **15.7**, a bit below the "about 20 times" from the lecture, but the same order of magnitude: a defect near the electrodes is far easier to see. **21** damaged frames stay below 3 x noise_std (0.003). They are all near the middle, at distances from 0.06 to 0.44 from the centre.

## Q-C1
![Figure 3](figures/fig3.png)

With features = `dv`: test error at the smallest lambda (1e-10) is **1.373**, the best test error is **0.554** (at lambda = 2.5e-3), and the centre baseline is **0.587**. The best model is only about 6% better than always guessing the centre, so in practice it cannot beat the baseline, and at small lambda it is much worse. The reason is in Figure 1: a crack and a moisture defect at the same spot give voltage changes of opposite sign. A linear model of `dv` must use one set of weights for both, so the two kinds cancel out and the model cannot tell where the defect is.

## Q-C2
![Figure 4](figures/fig4.png)

With features = |dv|:

| lambda | train error | test error |
|---|---|---|
| smallest, 1e-10 | 2.04e-6 | 0.760 |
| best, 6.3e-3 | 0.269 | 0.311 |
| largest, 100 | 0.552 | 0.586 |

The best lambda is **6.31e-3**. Taking |dv| removes the sign, so cracks and moisture at the same place look alike, and the test error falls from 0.554 to 0.311, well below the baseline of 0.587.

## Q-C3
(a) At the smallest lambda the penalty is almost zero. I have only 168 training frames but 208 unknowns per output, so there are more unknowns than equations and the model can match the training targets exactly (train error 2e-6), including the noise. It then generalises badly (test 0.760).

(b) At the largest lambda (100) the weights are pushed to almost zero, so every prediction is about (0, 0). Both curves approach the centre-guess baseline: train 0.552 (train baseline 0.553) and test 0.586 (test baseline 0.587).

(c) The small-lambda side (left) is overfitting: train error is tiny while test error is high. The large-lambda side (right) is underfitting: both errors are high and equal to the baseline. The best lambda lies in between at the bottom of the test U-curve.

## Q-C4
My prediction (in `predictions.md`, written before running the cell) was that edge defects (distance > 0.6) would be located more accurately than central ones (distance < 0.4), because they give larger signals.

Result at the best lambda on the test frames:

| group | n | mean position error | mean predicted radius | mean true radius |
|---|---|---|---|---|
| centre (< 0.4) | 16 | 0.157 | 0.183 | 0.321 |
| edge (> 0.6) | 35 | 0.326 | 0.474 | 0.709 |

**My prediction was wrong.** The centre group has about half the error of the edge group (0.157 vs 0.326). The explanation is in the predicted radii. Over all test frames the mean predicted radius is 0.364, while the true one is 0.562. Ridge shrinks the predictions toward the centre, and predicted radius is smaller than true radius in both groups. Defects near the centre are close to where the model likes to guess anyway, so shrinkage costs little. Edge defects are pulled in from about 0.71 to 0.47, a large miss, even though their signal is strong. So a large signal does not guarantee a small error here: the bias toward the centre matters more.

End of report.
