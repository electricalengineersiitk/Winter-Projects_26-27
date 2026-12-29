## Q-A2
- Intact (`kind == 0`): 60
- Crack-like (`kind == 1`): 117
- Moisture-like (`kind == 2`): 123

A real experiment gives `dv` (with noise). We keep `dv_clean` (without noise) to study the physics without noise masking the signal.

## Q-A3
Crack-like (lower conductivity) and moisture-like (higher conductivity) defects produce opposite-sign voltage shifts across the same electrode pairs.

## Q-B2
- Median `peak` (`dist < 0.3`): 0.00390697
- Median `peak` (`dist > 0.7`): 0.0517906
- Ratio (outer / inner): 13.26 (lower than the lecture's ~20x single-defect example, showing the same trend that edge defects are sensed much more strongly than centre defects)
- Damaged frames below `3 * noise_std`: 21 / 240
- Distances: `[0.435, 0.133, 0.283, 0.335, 0.326, 0.231, 0.1, 0.236, 0.364, 0.319, 0.156, 0.231, 0.138, 0.247, 0.074, 0.197, 0.362, 0.159, 0.141, 0.104, 0.154]`

## Q-C1
- Baseline: 0.5454
- Test error at smallest `lambda` (`1e-10`): 1.2665
- Best test error: 0.5448 (`lambda = 1.00e+00`)

Raw signed `dv` cannot beat the baseline because crack and moisture defects at the same location produce opposite-sign voltage changes, so a linear model cannot map both to the same `(x, y)`.

## Q-C2
- Smallest `lambda` (`1e-10`): train = 0.0000, test = 0.8115
- Best `lambda` (`1.00e-02`): train = 0.2801, test = 0.2848
- Largest `lambda` (`1e+02`): train = 0.5610, test = 0.5443

## Q-C3
(a) At the smallest `lambda`, training error is `0.0000` because there are 208 unknowns per output for only 168 training frames, so the model memorizes the training data.
(b) At the largest `lambda`, both curves approach the baseline error (`~0.5443` test, `~0.5610` train) because the penalty shrinks the weights toward zero, predicting near `(0, 0)`.
(c) Left side (small `lambda`): overfitting. Right side (large `lambda`): underfitting.

## Q-C4
Prediction: edge defects (`dist > 0.6`) would be located more accurately than centre defects (`dist < 0.4`) due to higher boundary sensitivity.
- Mean error (`dist < 0.4`, `n=22`): 0.1352
- Mean error (`dist > 0.6`, `n=32`): 0.2870
- Mean radius: predicted 0.3539 vs. true 0.5047

The result contradicted my prediction. Ridge shrinks predictions toward `(0, 0)` (mean radius 0.3539 vs. 0.5047), so centre defects land closer to the shrunk predictions while edge defects suffer larger errors.

End of report.
