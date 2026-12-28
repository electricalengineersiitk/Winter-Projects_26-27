# Week 2 report: ridge regression on a disc

## Part A: Make and look at your dataset
### Q-A2:
**how many intact, crack-like and moisture-like frames does your file have?**
* intact frames = 60
* crack-like frames = 121
* moisture-like frames = 119

**Of `dv` and `dv_clean`, which would a real experiment give you, and why do we keep the other one?**

`dv` represents noisy voltage measurements, whereas `dv_clean` represents the refined voltage measurements(ideal), that contains no noise and is easier to read, understand and interpret.

The electrical measurements from a real experiment are never perfect/accurate. They contain measurement noise, sometimes due to instruments, electrical interference/disturbance or experimental conditions. Thus, they give `dv` values. We keep `dv_clean` values just because these values are easier to observe and interpret, and work with to understand the underlying physics. With these values, we get cleaner graphs which are easier to study. Essentially, `dv_clean` acts as a reference against which we can compare actual or noisy measurements.

### Q-A3:
![Figure 1](figures/fig1.png)
The major difference in the curves is that all voltage change values are positive for crack-like frames, but negative for moisture-like frames. Another key difference is that shape of the curves - in which the curve for crack-like frames peaks around after 100 readings(at around centre of the plot), while for moisture-like frames it peaks initially and after around 200 readings(at the ends of the plot).

## Part B: What ERT can see
### Q-B1:
![Figure 2](figures/fig2.png)

### Q-B2:
The ratio (near/far) is 0.0763, which means that the voltage change for defects farther from the centre is approximately 13.1 times higher than for defects closer to it. This is different from the approximately 20 times difference mentioned in the lecture, and the trend in our dataset is opposite to what we expected.

A total of 19 damaged frames have their largest voltage change below 3 × `noise_std`. Their distances from the centre range from approximately 0.164 to 0.395, so all these defects are relatively close to the centre and produce weak voltage changes. Since their signals are below the 3 × `noise_std` threshold, they may be difficult to distinguish from measurement noise in a real experiment.

## Part C: Ridge where is the defect?
### Q-C1:
![Figure 3](figures/fig3.png)
In Figure 3, the training error starts almost at zero and increases with lambda, while the testing error starts high and gradually decreases. The testing error reaches its minimum at $\lambda$ = 2 (best $\lambda$), and shows only a slight, or negligible, improvement when compared to the baseline (0.57902<0.57919). This shows that the model using the original voltage readings (`dv`) cannot perform any better than simply guessing the centre. This may be because crack-like and moisture-like defects at the same location produce opposite changes in voltage readings, which can cancel each other out. Therefore, the model struggles to identify the defect location, and hence conclude to centre ultimately.

### Q-C2:
![Figure 4](figures/fig4.png)

### Q-C3:
**(a)** As explained in lecture notes, when $\lambda$ is tiny (tending towards zero), ridge regression turns into plain least squares, meaning there is almost no penalty keeping the model's weights ($\theta$) small or calm. We have 208 unknowns per output (one for each voltage reading). Because the number of training frames is 168 (smaller than 208), the model has enough flexibility to memorize every single training frame (including its noise) almost perfectly. That is why the training error drops to near zero, even though it fails badly on unseen test data.

**(b)** At the largest $\lambda$, the training error is 0.563 and the test error is 0.578, ie, both the curves approach the baseline error of 0.579 (the dashed line). As $\lambda$ tends to infinity, $\theta$ gets squashed towards zero (too flat). Since $[\hat{x}, \hat{y}]$ = features of the frame $\cdot \theta$, a near-zero $\theta$ makes the prediction stay near (0, 0), which is the same as the baseline that always guesses the centre. So both the train and test errors approach the baseline error.

**(c)** We have the best $\lambda$ = 3 $\times 10^{-2}$, minima of the curve. To its left, we have overfitting curve, and to the right we have underfitting curve.
* **Left side: Overfitting.** Here $\lambda$ is too small, so the model has more freedom and learns the noise as well as the signal. On the graph, the training error keeps falling toward 0, while the test error rises up to 0.755, for $\lambda$=0.
* **Right side: Underfitting.** Here $\lambda$ is too large, so the answer gets squashed towards zero and flattens the real shape away. Both the training and test curves rise together toward the baseline error (0.579).

### Q-C4:
Before running the code, I predicted that defects near the edge (distance > 0.6) would be located more accurately than defects near the centre (distance < 0.4).

But, my actual results showed the opposite: at the best $\lambda$ ($3 \times 10^{-2}$), the mean position error near the centre was 0.201, while near the edge it was 0.314. On comparing the average distance from the centre, we see that the true defects sit at an average distance of 0.549, while the model's predictions sit at only 0.366.

**Possible reasoning:** Even though the edge gives a stronger voltage signal, ridge regression adds a penalty ($\lambda\Vert{}\theta\Vert{}^2$) that keeps the weights $\theta$ small (for a comparatively large $\lambda$ = $3 \times 10^{-2}$) and squashes predictions toward zero, ie $(0, 0)$, the centre of the disc. Thus, the model makes a guess closer to the middle than where the defect really is. This pull towards $(0, 0)$ helps when the defect is already near the centre (keeping the error small), but when the defect is near the edge, it creates a larger error (leaving a large gap between the true edge position and the inward-pulled prediction).

END OF REPORT.