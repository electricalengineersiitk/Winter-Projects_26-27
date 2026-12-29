# Week 2 report: 250569_KrishnaSharma

All numbers below come from `week02.ipynb` run on `250569_KrishnaSharma_week02.npz` (300 frames, 208 readings each, `noise_std` = 0.001).

## Q-A2

My file has **60 intact**, **117 crack-like** and **123 moisture-like** frames (60 + 117 + 123 = 300). That is 240 damaged frames, matching the 20 % intact share in `make_dataset.py`.

A real experiment gives `dv` (damaged minus intact, **with** measurement noise), because every real voltmeter reading is noisy. We keep `dv_clean` because it has the same physics without the noise, so we can study what ERT can physically see (Parts A3 and B) without the noise hiding it. We can only have it because this is a simulation.

## Q-A3

![Figure 1](figures/fig1.png)

I used frame 29 (crack-like, distance 0.664 from the centre, r = 0.19, conductivity 0.042) and frame 11 (moisture-like, distance 0.709, r = 0.11, conductivity 77.8).

The main difference is the **sign**. The crack-like frame gives mostly positive changes (up to +0.065 at reading 41), while the moisture-like frame gives mostly negative changes (down to -0.037 at reading 69). Both are mirror-like, localised bursts in the readings whose electrodes are near the defect, but the crack-like one is also larger here.

## Q-B1

![Figure 2](figures/fig2.png)

Figure 2 plots the largest |`dv_clean`| of each damaged frame against the defect's distance from the centre (log y-axis). The dashed line is `noise_std` = 0.001 and the dotted line is 3 x `noise_std` = 0.003. The points rise by about two orders of magnitude from the centre to roughly 0.7. Crack-like (blue) and moisture-like (orange) points overlap heavily, so the size of the signal depends mainly on position and not on the kind.

## Q-B2

- Defects closer than 0.3 to the centre (36 frames): median largest change = **0.00317**.
- Defects farther than 0.7 (52 frames): median largest change = **0.0543**.
- Ratio far / near = **17.1**. The lecture said about 20 times, so my data agree in size, just a bit lower.
- **21 of my 240 damaged frames** stay below 3 x `noise_std` (0.003); the weakest are close to `noise_std` itself. They are all near the centre: every one has distance **at most 0.449**, and 16 of the 21 are closer than 0.3. They all have small defects (r between 0.08 and 0.19, most below 0.12); 13 are moisture-like and 8 are crack-like. These frames are essentially hidden by noise.

One more thing visible in Figure 2: the trend stops at about 0.7. For defects beyond 0.8 (13 frames) the median is 0.043, lower than the 0.059 for 0.6 to 0.8. A defect that far out has to be small (the script keeps every defect inside the disc), so it disturbs the current less.

## Q-C1

![Figure 3](figures/fig3.png)

With features = `dv`, the test error at the smallest lambda (1e-10) is **2.222**, the best test error is **0.5831** (at lambda = 0.398) and the baseline (always guess the centre) is **0.5851**. So the best this model does is essentially the baseline (an improvement of only about 0.3 %), and at small lambda it is almost 4 times worse than guessing the centre.

The reason is in Figure 1: a crack and a moisture defect at the same spot give **opposite-sign** patterns in `dv`. A linear model `[x, y] = dv . theta` has to turn one pattern into a position and its mirror image into the *same* position, which is impossible: it gets the opposite output. Since both kinds are about equally common, the best linear compromise is theta close to 0, which means always predicting about (0, 0). The sign carries the information about the kind of damage but none about where it is, so a linear fit on the signed values cannot use it.

## Q-C2

![Figure 4](figures/fig4.png)

With features = |`dv`| (taking the absolute value removes the sign difference):

| lambda | train error | test error |
|---|---|---|
| smallest, 1e-10 | 0.0000 | 0.9730 |
| best, 0.0631 | 0.2980 | **0.3236** |
| largest, 100 | 0.5565 | 0.5839 |

The best lambda is **0.0631** (about 6e-2). The test error 0.3236 is clearly below the baseline 0.5851, about 45 % lower, so this model does find the defect.

## Q-C3

**(a)** At the smallest lambda the penalty is practically zero, so ridge is plain least squares. I have only **168 training frames** but **208 unknowns** per output, so there are more unknowns than equations. The system is underdetermined and theta can pass through every training point exactly, so the training error is zero (0.0000 for |`dv`|; 2.7e-6 for `dv`). That tells us nothing about new frames: the same model has a test error of 0.973 for |`dv`|, worse than the baseline 0.585, because it fitted the noise.

**(b)** At the largest lambda (100) both curves approach the **baseline** (about 0.58): train 0.5565 and test 0.5839 for |`dv`|, against the baseline 0.5851. A huge penalty pushes theta towards 0, so the prediction becomes (0, 0) for every frame, i.e. "always guess the centre". The train value is slightly lower than the test value only because it is the same guess measured on the training positions.

**(c)** The **left side** (small lambda) is **overfitting**: training error is near zero while test error is high. The **right side** (large lambda) is **underfitting**: the model is so constrained that both errors are high and the model cannot use the data. The best lambda, 0.0631, is in between, where the test error has its minimum.

## Q-C4

My prediction (in `predictions.md`, written before running the check) was that defects near the **edge** (distance > 0.6) would be located **more** accurately than those near the centre (< 0.4), because the signal from edge defects is much larger compared with the noise.

Result on the 72 test frames (16 with true distance < 0.4, 38 with true distance > 0.6, using best lambda = 0.0631):

- mean position error, true distance < 0.4: **0.2251**
- mean position error, true distance > 0.6: **0.3075**

So my prediction was **wrong**: the edge defects are located *less* accurately in absolute terms, which surprised me, since Figure 2 shows that the signal there is much stronger.

The hint explains it. The mean distance from the centre is **0.556** for the true test positions but only **0.337** for the predictions. The model is shrunk towards the centre (this is what ridge does, and the same lambda has to serve all frames). For the far group the true mean distance is 0.699 but the predicted one is 0.511, so the predictions are pulled inwards by almost 0.2 on average, which is already a large part of the error. For the near group, the true mean distance is 0.279 and the predicted one is 0.060, i.e. nearly everything is placed at the centre.

Looking at it fairly, my reasoning was partly right: relative to just guessing the centre, the far group improves a lot (about 0.699 to 0.308, roughly 56 % lower), but the near group improves little (about 0.279 to 0.225, roughly 19 % lower), which fits the weak signal near the centre seen in B2. But an edge defect has a larger room to be wrong in, because its position is further from the centre where the shrinkage pulls the guess, and so its absolute error is larger. I compared the wrong quantity in my prediction: I should have thought about the effect of shrinkage on the absolute error and not only about the signal strength.

End of report.
