# A2

- From make_dataset.py, there are 300 frames (16 electrodes, 208 readings each, noise_std = 0.001) with one circular defect per damaged frame. 
- My file has 60 intact, 115 crack-like, and 125 moisture-like frames. 
- A real experiment gives dv because real readings include noise, while dv_clean is kept just to study the physics without noise.

# A3

![Figure 1](figures/fig1.png)

Crack-like frame 5 gives mostly positive spikes, while moisture-like frame 0 gives mostly negative spikes. The main difference is that opposite sign, and frame 5 has bigger peaks since it is closer to the edge and at a different angle.

# B2

![Figure 2](figures/fig2.png)

- The median largest |dv_clean| is 0.003798 for dist < 0.3 and 0.054514 for dist > 0.7, so the ratio is 14.35 but in the lecture its roughly 20 times. That is somewhat below 20, which makes sense because random defect radii and conductivities add scatter across both groups.
-  There are 13 damaged frames below 3 * noise_std (0.003), at distances 0.053, 0.055, 0.076, 0.146, 0.148, 0.162, 0.201, 0.244, 0.244, 0.247, 0.26, 0.263, and 0.344. 
- All of them sit near the inner part of the disc where signals get lost in noise.

# C1

![Figure 3](figures/fig3.png)

- With dv, test error is 1.2787 at lambda = 10^-10, best test error is 0.5659 at lambda = 0.2512, and the (0, 0) baseline is 0.5685, so it barely improves on guessing the centre. 
- In Figure 1, crack and moisture defects change dv with opposite signs. Because the model is just A @ theta with no intercept, flipping the sign of dv flips the sign of the predicted position. So a crack and a moisture defect at the same spot pull the model in opposite directions, and it ends up guessing near (0, 0), right around the baseline.

# C2

![Figure 4](figures/fig4.png)

Using |dv|, train and test errors are  
0.0000 and 0.6929 at lambda = 10^-10,   
0.2718 and 0.3053 at the best lambda of 0.0251,  
0.5631 and 0.5670 at lambda = 0.01.  

# C3

- At 10^-10, there are only 168 training frames for 208 unknowns per output and almost no penalty, so the model fits the training targets and noise almost exactly.
- Below 0.0251 is overfitting with low train error and high test error  
above 0.0251 is underfitting as both errors rise toward the baseline.

# C4

I predicted edge defects would be located better than centre ones because Figure 2 shows their signals stand out more above noise. 
- On the 72 test frames at lambda = 0.0251,   
mean position error was 0.1394 for dist < 0.4 and 0.2890 for dist > 0.6. 
- Mean true vs predicted distance was 0.5311 vs 0.3814 overall (0.1928 vs 0.0606 for centre, and 0.6945 vs 0.5694 for edge). 
- This went against my prediction because regularization pulls guesses toward (0, 0),   
which keeps centre predictions close to the true spot while pulling edge predictions inward and hurting their error.
