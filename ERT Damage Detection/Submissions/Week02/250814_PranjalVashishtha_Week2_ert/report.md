# Week 2 Report: 250814_PranjalVashishtha

All numbers come from my notebook run.

---

**Part A: Make and look at your dataset**

## Q-A2
- Intact (kind 0): 60
- Crack-like (kind 1): 104
- Moisture-like (kind 2): 136
- A real experiment gives `dv`: the damaged-minus-intact readings with measurement noise (`NOISE_STD = 1e-3` in `make_dataset.py`).
- We keep `dv_clean` because it exists only in simulation: a real measurement always contains noise. It lets us study the true physics (signal size, sign, how it falls off with distance) without noise hiding weak defects.

## Q-A3
![Figure 1](figures/fig1.png)

Frames used (index, distance): crack-like frame 4 (distance 0.70), moisture-like frame 0 (distance 0.63).

Both curves have their large excursions at the same readings (roughly 95 to 155). The main difference is the sign: the crack-like curve goes positive (peak about +0.065) and the moisture-like curve goes negative (trough about -0.035).

---

**Part B: What ERT can see**

## Q-B2
![Figure 2](figures/fig2.png)

- Frames in each group (damaged only): 32 with dist < 0.3, 45 with dist > 0.7.
- Median peak, dist < 0.3: 0.00339922 (n = 32)
- Median peak, dist > 0.7: 0.0493536 (n = 45)
- Ratio: 0.0689 as near / far, which is 14.52 times larger for far than for near (1 / 0.0689). Defects near the edge give the larger signal.
- Comparison with "about 20 times": 14.52 is about 0.73 of 20, the same order of magnitude but lower. The near-centre median (0.0034) sits only just above the 3 x noise_std line (0.003) in Figure 2, so the central defects are close to the noise floor, and each group has only 32 and 45 frames, so the medians depend on the random sizes and contrasts that happened to fall in them.
- Damaged frames below 3 x noise_std: 18 out of 240 damaged frames (frame numbers 18, 19, 32, 57, 88, 117, 131, 136, 137, 151, 157, 162, 180, 184, 199, 216, 248, 249). All 18 are within 0.314 of the centre (smallest 0.073, largest 0.314): the defects too close to the middle to be seen above the noise.

---

**Part C: Ridge, where is the defect?**

Train frames: 168, test frames: 72, unknowns per output: 208. Baseline (always guess the centre): 0.5402.

## Q-C1
![Figure 3](figures/fig3.png)

- Test error at smallest lambda (1e-10): 1.5112
- Best test error: 0.5398 (at lambda about 2.5, shown as 3e+00 in Figure 3)
- Baseline: 0.5402

With signed `dv` as features the model cannot beat the baseline: the best test error (0.5398) is only 0.0003 below it, which is no real improvement. In Figure 3 the test curve starts at about 1.5, nearly three times the baseline, and only comes down to the dashed line around lambda of 1 and above. The train curve rises to meet it, so the model gets there by shrinking towards "predict the centre".

The reason is in Figure 1. A crack-like and a moisture-like defect give curves of opposite sign. A defect at the same spot therefore produces readings with the same shape but opposite sign depending on its kind. A ridge model is linear in the features, so it can only map one sign pattern to one position. With roughly equal numbers of crack-like (104) and moisture-like (136) frames, the two cases cancel, and the best linear answer is about the centre, which is the baseline.

## Q-C2
![Figure 4](figures/fig4.png)

| | train error | test error |
|---|---|---|
| smallest lambda (1e-10) | 0.0000 | 0.8825 |
| best lambda (6.3e-03) | 0.2578 | 0.2769 |
| largest lambda (1e+02) | 0.5577 | 0.5391 |

Using `|dv|` removes the sign difference, and the test error at the best lambda (0.2769) is about half the baseline (0.5402).

## Q-C3
(a) At the smallest lambda the training error is 0.0000 because there are 168 training frames but 208 unknowns per output. With more unknowns than equations, the model can pass exactly through every training position, noise included. That is why the test error at the same lambda is 0.8825, worse than the baseline.

(b) At the largest lambda (1e+02) the penalty forces theta towards zero, so every prediction goes to (0, 0). Both curves then flatten out near the error of always guessing the centre: train 0.5577 and test 0.5391, against a baseline of 0.5402. The two values differ slightly because they are measured on different sets of frames.

(c) The small-lambda side (left of the minimum) overfits: train error near 0 while test error is 0.8825. The large-lambda side (right) underfits: the model is so constrained that both errors sit near the baseline, around 0.54 to 0.56. The best lambda, 6.3e-03, is where train (0.2578) and test (0.2769) are close and the test error is lowest.

## Q-C4
(`predictions.md` was written before running the C4 cell)

- Mean position error, test frames with true distance < 0.4 (24 frames): 0.1287
- Mean position error, test frames with true distance > 0.6 (26 frames): 0.2912
- Mean distance from centre of my predictions: 0.3710
- Mean distance from centre of the true positions: 0.5020
- Honest comparison with my prediction: I predicted that the model would locate defects near the edge more accurately, because Figure 2 shows edge defects give a much larger signal (median 0.0493 against 0.0034). The result did not match: the mean position error was 0.2912 for the 26 test frames with true distance > 0.6, against 0.1287 for the 24 frames with true distance < 0.4. I was surprised.
- Explanation of the result: the model locates defects near the centre more accurately (0.1287 against 0.2912, about 2.3 times smaller). The two mean distances show why: predictions sit on average at 0.371 from the centre while the true positions sit at 0.502, so the model pulls its answers towards the centre. Ridge shrinks theta, and the shrinkage is strongest on the far defects, whose true positions are largest. Defects near the centre also have little room to be wrong, since guessing near (0, 0) is already close. Figure 2 shows the edge defects give the larger signals (ratio 14.52), so one might have expected the opposite result: the strong signal does not rescue them from shrinkage.

End of report.
