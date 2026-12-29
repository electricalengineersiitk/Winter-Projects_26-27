# Week 2 report: 250385_GarvitAgarwal

## A2: what is in my file

My file has **60 intact, 121 crack-like and 119 moisture-like** frames (300 in total; 60 = 20 % of 300 are intact by design, the other 240 are split about half and half at random).

A real experiment gives me **`dv`**: the measured readings always contain noise (here a standard deviation of 1e-3 on every reading). `dv_clean` only exists because we simulate the disc, so we know the exact noise-free answer. We keep it only to study the physics (what the signal looks like and how big it is); it cannot be measured in practice, so a method that needs it would be useless on a real structure.

## A3: Figure 1

![Figure 1](figures/fig1.png)

I used frame 9 (crack-like, distance 0.74) and frame 0 (moisture-like, distance 0.69).

The two curves have **opposite signs**: the crack-like frame is mostly positive and reaches about +0.09, while the moisture-like frame is mostly negative and reaches only about -0.04. Both are largest in the same readings (about 150 to 208), because it is the same part of the disc, and each is near zero elsewhere.

## B1: Figure 2

![Figure 2](figures/fig2.png)

## B2: numbers from Figure 2

- Defects closer than 0.3 to the centre (33 frames): median largest change **0.00361**.
- Defects farther than 0.7 (49 frames): median largest change **0.0503**.
- Ratio near/far = **0.0719**, i.e. the far defects give about **13.9 times** the signal of the near ones. This is lower than the "about 20 times" from the lecture, so the effect is a bit weaker in my dataset (but the same direction: signal grows strongly towards the edge).
- The near-centre median (0.0036) is only just above 3 x noise_std = 0.003.
- **21 of my 240 damaged frames** stay below 3 x noise_std (13 crack-like, 8 moisture-like). They are all near the centre: distances from 0.071 to 0.46 (14 of them below 0.3, and the other 7 between 0.33 and 0.46). None of the edge defects is below the line.

## C1: features = dv

![Figure 3](figures/fig3.png)

There are 168 training frames, 72 test frames and the baseline (always guess (0, 0)) is **0.5719**.

- Test error at the smallest lambda (1e-10): **1.742**, about three times worse than the baseline.
- Best test error: **0.5719** (at lambda = 100, the largest value), which is the baseline to four digits.

So the model cannot beat the baseline. The reason is in Figure 1: a crack and a moisture defect at the same spot give curves of roughly opposite sign. A linear model sees [x, y] = dv * theta, so flipping the sign of dv flips the predicted position as well, but the true position is the same for both kinds. Crack and moisture frames are about 50/50 in my data with the same spread of positions, so any theta that works for one kind is wrong for the other, and the best compromise is theta = 0, i.e. always guess the centre.

## C2: features = |dv|

![Figure 4](figures/fig4.png)

| lambda | train error | test error |
|---|---|---|
| smallest, 1e-10 | 0.0000 | 0.7447 |
| best, 6.31e-3 | 0.2520 | 0.2871 |
| largest, 100 | 0.5516 | 0.5709 |

Baseline: 0.5719. Taking the absolute value removes the sign difference between crack and moisture, and at the best lambda the test error (0.2871) is about half the baseline.

## C3: reading the U-curve

(a) At lambda = 1e-10 the training error is 0.0000: I have only **168 training frames but 208 unknowns** per output, so there are more free numbers than equations, and the fit can pass through every training point exactly (it memorises the noise). The test error at the same lambda is 0.7447, worse than the baseline.

(b) At the largest lambda (100) the penalty is so big that theta is pushed to almost zero, so the model almost always predicts (0, 0). Both curves therefore approach the "always guess the centre" level: train 0.5516 and test 0.5709, against the baseline of 0.5719 on the test frames. (Each curve goes to the error of guessing the centre on its own set of frames, which is why the train value is slightly different.)

(c) The **left** side (small lambda, train much lower than test: 0.0000 vs 0.7447) is **overfitting**. The **right** side (large lambda, both errors high and close to the baseline) is **underfitting**. The best lambda is in between.

## C4: predict, then check

My prediction (in `predictions.md`, written before running the cell) was that edge defects (distance > 0.6) would be found **more** accurately than near-centre ones (distance < 0.4), because their signal is much bigger than the noise.

Result on the test frames, at lambda = 6.31e-3:

- near the centre (distance < 0.4, 17 frames): mean position error **0.122**
- near the edge (distance > 0.6, 31 frames): mean position error **0.312**

**My prediction was wrong**: the edge defects are located about 2.5 times *worse*, not better. I only thought about signal versus noise, and in the end the signal strength is not what decides the error here.

Possible explanation, from the hint: the mean distance from the centre is **0.536 for the true positions but only 0.380 for my predictions**. By group, near-centre frames have true distance 0.244 and predicted 0.127, and edge frames have true distance 0.719 and predicted 0.530. So the model pulls everything towards the centre (it is shrunk because of the ridge penalty, and because the |dv| features carry no sign, so they only tell it roughly how far out the defect is). A prediction that is pulled inwards costs little for a defect that is already near the centre, but costs a lot for a defect near the edge, which is far from where the model puts it. This is an explanation consistent with these numbers; I did not test it separately, and with only 17 and 31 test frames the two averages are not very precise.
