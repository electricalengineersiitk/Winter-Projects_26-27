# Week 2 Report - ERT Damage Detection
**ID:** `250980_Saniya Chandrakar`  

---
# Answers
I think the defects will be more accurate near the edges because defects near the boundary produces stronger voltagesignals.
# A1. 
Committed 250980_SaniyaChandrakar.npz 

# A2. 
Number of frames of each kind:
intact: 60
crack-like: 127
moisture-like: 113
A real experiment gives us dv . We keep dv_clean to study the physics without noise.

# A3.
<img width="1129" height="697" alt="fig1" src="https://github.com/user-attachments/assets/2d3b954d-5f0c-48b8-9ddf-9af8c831e987" />

The two curves have opposite signs: the crack-like defect produces positive spikes, while the moisture-like defect produces negative dips.But,the curves are not exact mirror images: the two defects are at different locations.

# B2
<img width="837" height="543" alt="fig2" src="https://github.com/user-attachments/assets/1234f1ad-e1f6-41f5-a959-1d1c699760a7" />

The median near the centre (distance < 0.3, 38 frames) is 0.00413427734747529 and 0.054214466363191605 near the edge (distance > 0.7, 43 frames). The ratio is  13.113408174296568 which is smaller than the ~20× rule-of-thumb from lecture.

number of damaged frames with peak < 3 * noise_std= 19
distance of damaged frames: [0.39247298 0.20298593 0.09666674 0.2104632  0.19512964 0.19830277
 0.14625674 0.29784483 0.24370702 0.20622383 0.37548737 0.2285464
 0.4753828  0.33898093 0.2336503  0.35249827 0.21535143 0.28418162
 0.38392664]
 
# C1
<img width="823" height="577" alt="fig3" src="https://github.com/user-attachments/assets/8d1001f7-f65b-43f2-b4e3-f8213b17c710" />

Baseline (0, 0) test RMS error: 0.5472569070984933
Test RMS error at smallest λ (1e-10): 1.4893554876709185
Best test RMS error: 0.5640 at λ = 0.5372639224901915

Figure 1 shows a sign reversal in the dominant peaks. Imagine switching a crack for a moisture defect at the same location. If the voltage changes reverse sign, a linear model must reverse the predicted coordinates too, even though the target coordinates have not moved.

# C2
<img width="823" height="580" alt="fig4" src="https://github.com/user-attachments/assets/4e7aaff6-85a9-465a-ba60-eb27c23e53e4" />

lambda: 1e-10 train: 1.4643724659595745e-06 test: 0.8062529832421547
lambda: 0.015848931924611172 train: 0.26601034844758914 test: 0.25777230815398594
lambda: 100.0 train: 0.5437558789452339 test: 0.5462211436461

Taking absolute values makes the feature representation less sensitive to whether the conductivity change is positive or negative. The best test error is substantially lower than the centre baseline.

# C3
(a) Smallest $\lambda$ (1e-10): With 168 training frames and 208 features per output coordinate, the model has more parameters than training examples. Since the regularization penalty is practically zero, the system is unconstrained enough to memorize the training data (including noise), pushing the training RMS error down to about 1.46e-06.
(b) Largest $\lambda$ (100.0): When $\lambda$ is this large, the penalty term outweighs the actual data term in the loss function. This shrinks the model weights close to zero, so the predictions collapse toward the origin (0, 0). As a result, both the training error (0.5438) and test error (0.5462) hover right near the (0, 0) baseline (0.5640).
(c) Overfitting vs. underfitting: Moving to the left (small $\lambda$) causes overfitting—the model nails the training data (1.46e-06) but generalizes poorly on unseen data (0.8063). Moving to the right (large $\lambda$) causes underfitting, where heavy smoothing discards useful spatial details. Among the tested values, $\lambda \approx 0.0158$ hits the sweet spot, keeping both train (0.2660) and test (0.2578) errors low.  

# C4

Before computing these group errors, I recorded my prediction in predictions.md expecting outer defects to be localized more accurately due to stronger boundary voltage changes. At $\lambda = 1.585 \times 10^{-2}$, the actual results show the opposite—test localization is much more accurate near the centre than near the edge:
Centre ($\rho < 0.4$, $n = 17$): mean position error = 0.1686, mean true radius = 0.2581, mean predicted radius = 0.0917 (a radial shortfall of 0.1665)
Edge ($\rho > 0.6$, $n = 25$): mean position error = 0.2770, mean true radius = 0.6991, mean predicted radius = 0.5678 (a radial shortfall of 0.1313)
Error ratio (edge / centre): 1.64x   
My initial prediction was wrong. Even though boundary defects produce stronger signals in $\vert{}dv\vert{}$, the mean error near the edge (0.2770) is substantially larger than near the centre (0.1686). Across all test frames, the overall mean predicted radius is 0.3707 compared to a true mean radius of 0.5179, showing that predictions are systematically pulled inward toward the origin (0, 0). A guess near the origin naturally stays relatively close to a central defect, whereas for outer defects, inward shrinkage and potential directional errors lead to much larger position errors. Note that these group averages alone cannot separate how much of the edge error comes from radial shrinkage versus getting the angle/direction wrong.
