Week 2 Report

A2

In my dataset (251150_Utkarsh_Gupta_week02.npz), there are 300 frames total:

Intact (0): 60

Crack-like (1): 118

Moisture-like (2): 122

In a real experiment we only get dv because real readings always have noise (noise_std = 0.001). We keep dv_clean just to see the actual physics and compare the real signal with the noise.

A3

The main difference is the sign of the curves. The crack-like defect (frame 0, dist 0.744) goes mostly positive (up to +0.0733), while the moisture-like defect (frame 3, dist 0.758) goes mostly negative (down to -0.0276).

B2

Median max |dv_clean| for dist < 0.3: 0.004524

Median max |dv_clean| for dist > 0.7: 0.047321

Ratio (far / near): 10.46

The lecture said that  which was for the same defect at the exact centre vs the edge. My ratio is 10.46 because the defects have random sizes and conductivities and are grouped in < 0.3 and > 0.7, but it still shows that ERT sees the edge much better than the centre.

There are 14 damaged frames below 3 * noise_std (0.003). All of them are near the inside of the disc, between distance 0.041 and 0.463.

C1

Test error at smallest lambda (1e-10): 1.6533

Best test error: 0.5902 (at lambda = 1.0)

Baseline: 0.5906

This model does not beat the baseline. From Figure 1, a crack and a moisture defect at the same place give dv with opposite signs. A linear model using raw dv gets confused because +dv and -dv have the same (x, y) target, so they cancel out and the model just guesses near (0, 0).

C2

Using |dv| fixes the sign issue and beats the baseline (0.5906):

Smallest lambda (1e-10): train = 0.000002, test = 0.8912

Best lambda (3.98e-02): train = 0.2958, test = 0.3269

Largest lambda (1e+02): train = 0.5507, test = 0.5895

C3

(a) There are 168 training frames and 208 unknowns for each output (x and y). Since there are more unknowns than training examples, at lambda = 1e-10 the model can fit every training point (including noise) almost perfectly, so train error is 0.000002.

(b) At lambda = 1e+02, test error goes to 0.5895 (almost the baseline 0.5906) and train error goes to 0.5507. Big lambda forces the weights theta close to zero, so the model just predicts (0, 0) for everything.

(c) Left side (lambda < 3.98e-02) is overfitting (low train error, high test error up to 0.8912). Right side (lambda > 3.98e-02) is underfitting (both errors go up toward the baseline).

C4

Mean position error for dist < 0.4: 0.1715

Mean position error for dist > 0.6: 0.3409

Mean true distance: 0.5613

Mean predicted distance: 0.3546

My prediction was wrong. I thought edge defects would have lower error because their signal is stronger, but centre defects actually have lower error (0.1715 vs 0.3409).

Looking at the average distances explains why: the predicted distance (0.3546) is much smaller than the true distance (0.5613). Ridge shrinks predictions toward (0, 0), which helps when the defect is already near the centre (< 0.4), but hurts when the defect is near the edge (> 0.6).
