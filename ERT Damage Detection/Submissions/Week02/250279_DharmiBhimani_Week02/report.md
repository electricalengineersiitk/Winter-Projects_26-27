# Week 2 report

Dharmi Bhimani (250279)

# Part A

**A2** My dataset contains 60 intact, 127 crack-like and 113 moisture like frames.
A real experiment gives dv because real readings always have noise. Here dv_clean has no noise, therefore, not obtained through real experiment and we keep this one to see the physics clearly.

**A3**
![Figure 1](figures/fig1.png)
I have used frame 1 and 7 respectively for crack like and moisture like . The major difference the curves is that the crack curve is mostly going up(to about 0.11) while the moisture like is mostly going down (to about -0.06). This could be because the crack blocks the current while the moisture lets more current through it hence the voltage drop is more.

# Part B

**B1**
![Figure 2](figures/fig2.png)

**B2** Median of the largest change:

- defects closer than 0.3 to the centre: **0.00432**
- defects farther than 0.7: **0.0556**
- ratio: **12.9**
  The ratio ~13 shows that the edge defects give signals stronger than the central ones. The ration I got is much smaller than in comparision to lecture slides ( 20 times stronger) but it still shows a similar conclusion.
  18 of my damaged 240 frames stay below the 3×noise_std and all of themare near the centre.

# Part C

**C1**
![Figure 3](figures/fig3.png)

- test error at the smallest λ (1e-10): 1.587
- best test error: 0.5578 (at λ ≈ 1.6)
- baseline: 0.5583
  The best model is only 0.0005 better than the baseline, so in practice it cannot beat it.from Figure 1, a crack and a moisture defect at the same place give opposite signs. The model gives opposite answers for opposite signs, but both defects are at the same place. So the model gets confused and guesses near the centre, which is the baseline.

**C2**
![Figure 4](figures/fig4.png)
features = |dv|

**train error at smallest lambda (1e-10):** 1.833615797354021e-06

**test error at smallest lambda (1e-10):** 0.7606667725412275

**best lambda:** 0.015848931924611172

**train error at best lambda:** 0.24865351773429734

**test error at best lambda:** 0.2936951977135909

**train error at largest lambda (100):** 0.5350485879364503

**test error at largest lambda (100):** 0.5572603860952273

**C3**
a)The train error is almost zero because I have only 168 training frames but 208 unknowns. With more unknowns than equations, the model can fit every training frame perfectly, even the noise. But it fails on new frames (test error 0.761).
b) At the largest λ, both errors go to the baseline (train 0.535, test 0.557). A big λ pushes all the numbers in θ to zero, so every guess becomes (0, 0), the centre.
c) The left side (small λ) is overfitting. The right side (large λ) is underfitting. The best λ = 0.0158 is in between.

**C4**
My prediction from predictions.md was that the mean error will be less for boundary points and hencewill be more accurate at the boundary points.

**Results at the best λ (0.0158):**

mean position error, true distance < 0.4: 0.18671479231765478

mean position error, true distance > 0.6: 0.314003389617032

mean distance from centre of my predictions: 0.36365492231937724
mean distance from centre of the true positions: 0.5308852546866242

My prediction is incorrect. this might be because Ridge adds lambda that keeps theta small. Small theta means predictions are moved towards the centre. My predictions are on average 0.364 from the centre, but the true distances are 0.531 rom the centre. Hence the prediction is around 30% closer to the centre than the real defects.
