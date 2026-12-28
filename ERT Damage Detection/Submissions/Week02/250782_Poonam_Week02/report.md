# Week 2 report: 250782_Poonam

## A2: what is in my file

My file has **60 intact, 111 crack-like and 129 moisture-like** frames (300 in total; 60 = 20 % of 300 are intact by design, the other 240 are split about half and half at random).

A real experiment gives me **`dv`**: the measured readings always contain noise (a standard deviation of 1e-3 on every reading here). `dv_clean` only exists because we simulate the disc, so we know the exact noise-free answer. We keep it only to study the physics (what the signal looks like and how big it is); it cannot be measured, so a method that needs it would be useless on a real structure.

## A3: Figure 1

![Figure 1](figures/fig1.png)

I used frame 2 (crack-like, distance 0.79) and frame 3 (moisture-like, distance 0.69).

The two curves have **opposite signs**: the crack-like frame is mostly positive (up to about +0.036), while the moisture-like frame is mostly negative (down to about -0.053). Both are largest in the same readings (about 150 to 208), since the defects are in a similar part of the disc, and both are close to zero elsewhere.

## B1: Figure 2

![Figure 2](figures/fig2.png)

## B2: numbers from Figure 2

- Defects closer than 0.3 to the centre (28 frames): median largest change **0.00342**.
- Defects farther than 0.7 (50 frames): median largest change **0.0481**.
- Ratio near/far = **0.0710**, i.e. the far defects give about **14.1 times** the signal of the near ones. This is lower than the "about 20 times" from the lecture, so the effect is weaker in my dataset, but it points the same way: the signal grows strongly towards the edge.
- The near-centre median (0.0034) is only just above 3 x noise_std = 0.003.
- **20 of my 240 damaged frames** stay below 3 x noise_std (11 crack-like, 9 moisture-like). They are all near the centre: distances from 0.086 to 0.489 (13 of them below 0.3 and the other 7 between 0.31 and 0.49). No edge defect is below the line.

## C1: features = dv

![Figure 3](figures/fig3.png)

I have 168 training frames and 72 test frames. The baseline (always guess (0, 0)) is **0.5646**.

- Test error at the smallest lambda (1e-10): **1.377**, more than twice the baseline.
- Best test error: **0.5646** (at lambda = 100, the largest value). This is equal to the baseline to four digits (0.564633 against 0.564628, so it is in fact very slightly above it).

So the model cannot beat the baseline. The reason is in Figure 1: a crack and a moisture defect give curves of roughly opposite sign. A linear model computes [x, y] = dv * theta, so flipping the sign of dv flips the predicted position too, but the true position does not depend on the kind. Crack and moisture frames are mixed in my data (111 and 129) with the same spread of positions, so a theta that works for one kind is wrong for the other, and the best compromise is theta close to 0, i.e. always guess the centre.

## C2: features = |dv|

![Figure 4](figures/fig4.png)

| lambda | train error | test error |
|---|---|---|
| smallest, 1e-10 | 0.0000 | 0.7340 |
| best, 2.51e-3 | 0.2610 | 0.2951 |
| largest, 100 | 0.5710 | 0.5635 |

Baseline: 0.5646. Taking the absolute value removes the sign difference between crack and moisture, and at the best lambda the test error (0.2951) is about half the baseline.

## C3: reading the U-curve

(a) At lambda = 1e-10 the training error is 0.0000. I have only **168 training frames but 208 unknowns** per output, so there are more free numbers than equations and the fit can pass through every training point exactly (it memorises the noise). The test error at the same lambda is 0.7340, worse than the baseline.

(b) At the largest lambda (100) the penalty is so big that theta is pushed to almost zero, so the model almost always predicts (0, 0). Both curves therefore approach the "always guess the centre" level: train 0.5710 and test 0.5635, against the baseline of 0.5646 on the test frames. (Each curve goes to the error of guessing the centre on its own set of frames, which is why train and test differ a little.)

(c) The **left** side (small lambda, train 0.0000 but test 0.7340) is **overfitting**. The **right** side (large lambda, both errors high and close to the baseline) is **underfitting**. The best lambda is in between.

## C4: predict, then check

My prediction (in `predictions.md`, written before running the cell) was that defects near the centre (distance < 0.4) would be located **more** accurately than defects near the edge (distance > 0.6), because the model shrinks its predictions towards the centre.

Result on the test frames, at lambda = 2.51e-3:

- near the centre (distance < 0.4, 14 frames): mean position error **0.126**
- near the edge (distance > 0.6, 32 frames): mean position error **0.301**

So the prediction was **right**: the edge defects are located about 2.4 times worse. It was also uncertain, since the edge defects have a bigger signal (Figure 2), so the signal-to-noise effect did not win here.

The hint explains why: the mean distance from the centre is **0.539 for the true positions but only 0.395 for my predictions**. By group, near-centre frames have true distance 0.271 and predicted 0.156, and edge frames have true distance 0.687 and predicted 0.559. The model pulls everything towards the centre (because of the ridge penalty, and because the |dv| features carry no sign). A prediction that is pulled inwards costs little for a defect that is already near the centre, and a lot for one near the edge. I did not test this explanation separately, and with only 14 and 32 test frames the two averages are not very precise.
