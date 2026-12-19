
# Week 2 – ERT damage detection

ID: 250006_AadyaVR



## Q-A2

My dataset has 300 frames, each with 208 voltage readings. 60 frames are intact, 122 are crack-like and 118 are moisture-like. The noise standard deviation is 0.001. A real experiment would only give the noisy `dv`. This simulation also provides `dv_clean`, which holds the pure effect of the defect, so I can compare the defect signal directly against the noise level.

## Q-A3

![Figure 1: Intact and defect voltage patterns](figures/fig1.png)

I picked the first crack-like frame (index 2, defect distance 0.797 from the centre) and the first moisture-like frame (index 0, defect distance 0.717) with defect distance above 0.6. The top panel shows `v0`, the intact-frame voltage pattern. It repeats regularly, ranging from about 0.012 to about 0.096, with sharp peaks every 13 readings or so.

In the bottom panel, the crack-like frame is mostly positive and reaches its largest value of +0.0872 at reading 13. The moisture-like frame is mostly negative and reaches its largest excursion of −0.0403 at reading 25. So the two defect types shift the voltages in opposite directions. The curves are not exact mirror images: the crack response is more than twice as large at its peak, and the defects sit at different locations, so they affect different readings by different amounts. Both strongest responses fall on readings where `v0` is high.

## Q-B2

![Figure 2: Defect signal strength versus distance](figures/fig2.png)

Peak |dv_clean| grows with distance from the centre. The median peak is 0.00384 for damaged frames with distance < 0.3 (45 frames) and 0.05277 for distance > 0.7 (57 frames). The ratio is 0.05277 / 0.00384 = **13.74**.

The lecture's example gave about 20× (0.039 at the edge against 0.002 at the centre). My ratio is lower but similar in kind: the edge signal is more than ten times the centre signal. The gap is probably because my numbers are medians over wide distance bands. The "centre" band goes out to 0.3 and the "edge" band starts at 0.7, so neither is the exact centre or the exact boundary. My frames also contain defects of different sizes and kinds, while the lecture compared one defect at two positions. This is my explanation and I have not tested it. The physical reason is the one from the lecture: current mostly flows near the electrodes, so a central defect barely changes the boundary voltages.

22 of the 240 damaged frames have a peak below 3 × noise_std (0.003). Their distances range from 0.036 to 0.497. 17 of them lie within 0.4 of the centre and 5 lie between 0.4 and 0.5. So the weakest signals mostly come from central defects, but a few frames are weak at larger distances too, so a central location does not always mean a small signal.

## Q-C1

![Figure 3: Ridge regression errors using raw dv](figures/fig3.png)

With the raw noisy readings `dv` as features, the test RMS error at λ = 1e-10 is 1.1463, about twice the centre-guess baseline of 0.5574. The training error there is about 2e-6. The best test error is 0.5446 at λ = 0.1 (training error 0.5342), which beats the baseline by only 0.0128 (about 2%). At λ = 100 the model is essentially the same as guessing the centre (train 0.5557, test 0.5573). So with raw `dv`, ridge regression barely beats simply guessing the centre.

Figure 1 shows why. A crack-like and a moisture-like defect produce voltage changes of opposite sign. Imagine two defects at the same location, one of each kind. Their `dv` vectors would point in roughly opposite directions, but the target (x, y) is identical. A linear model maps `dv` to position, so it would have to predict opposite coordinates for them. It cannot do this for both defect types at once, so the signed `dv` is a poor feature for a linear fit.

## Q-C2

![Figure 4: Ridge regression errors using absolute dv](figures/fig4.png)

| Lambda | Train RMS error | Test RMS error |
|---|---:|---:|
| 1e-10 | ≈ 0.0000 | 0.7055 |
| 6.3e-3 (best test value) | 0.2726 | 0.2795 |
| 100 | 0.5545 | 0.5562 |

Using |dv| as the features removes the sign, so the crack/moisture sign problem from C1 no longer matters. The best test error drops to 0.2795, about half the centre-guess baseline of 0.5574. Ridge regression now clearly beats guessing the centre.

## Q-C3

(a) At λ = 1e-10 the training error is essentially zero, but the test error is 0.7055. There are 168 training frames and 208 unknowns per output coordinate, so the system is underdetermined. With almost no regularisation the model can fit the training targets exactly, noise included, and the fit does not carry over to new frames.

(b) At λ = 100 the train and test errors are 0.5545 and 0.5562, almost the same as the centre-guess errors (0.5557 and 0.5574). The penalty forces the coefficients towards zero, so every prediction lands close to (0, 0).

(c) The left side of the U-shaped test curve is overfitting: very low training error but high test error. The right side is underfitting: too much regularisation removes the useful location information, and both errors approach the baseline. The best sampled value is λ ≈ 6e-3, where the train and test errors are close (0.2726 and 0.2795).

## Q-C4

My prediction, written in `predictions.md` before running this check: the model will be more accurate for defects near the edge, because the edge signals are stronger than the noise.

At λ = 6.3e-3, on the 72 test frames:

| True location group | Test frames | Mean position error | Mean predicted radius | Mean true radius |
|---|---:|---:|---:|---:|
| Centre (distance < 0.4) | 18 | 0.1430 | 0.1207 | 0.2565 |
| Edge (distance > 0.6) | 28 | 0.3056 | 0.5529 | 0.7147 |

My prediction was wrong. The mean error for edge defects (0.3056) is about twice that for central defects (0.1430). Figure 2 shows that edge defects give much stronger signals, but stronger signals did not make their locations more accurate in this test.

Across all 72 test frames the mean predicted radius is 0.382 against a true mean of 0.522, so predictions are pulled towards the centre. In relative terms the picture is slightly different. The centre error is about 56% of the true radius (0.143 / 0.2565), while the edge error is about 43% (0.3056 / 0.7147). So central defects are not located more accurately relative to their size, even though their absolute error is smaller. Part of the small centre error is simply that guessing near the origin is already close to a central defect. For edge defects, a prediction whose radius is too short (0.553 against 0.715) or that points in the wrong direction produces a large miss. These group averages cannot separate the radius error from the direction error.

End of report.
