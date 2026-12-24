Week 2 Assignment- ridge
Yashika Choudhary
251211

Q-A2
total - 300
intact- 60
crack-like - 133
moisture-like - 107
 Experimental voltage measurements contain noise, hence a real experiment would give dv. We keep dv_clean to study the actual voltage changes caused by defects without the influence of measurement noise.

Q-A3
the crack-like defect majorly produces positive voltages changes (reaching approximately +0.04), whereas the moisture-like defect majorly produes negative changes( approx. -0.06). This difference happens because cracks decrease conductivity while moisture increases conductivity.
![Figure 1](figures/fig1.png)

Q-B2
Median peak for distance < 0.3 -> 0.00343945
Median peak for distance > 0.7 -> 0.05588279
Ratio -> 16.24759
 The median voltage change near the edge is approximately 16.25 times that near the centre. In the lecture, the voltage changes near the edge and centre were 0.039 and 0.002, respectively, giving a ratio of approximately 20.This difference may be due to varying defect sizes and conductivities in my dataset.
Out of 240 damaged frames,20 fall below the noise threshold of 0.003, all located at distances between 0.04995 and 0.40208 from the centre.
![Figure 2](figures/fig2.png)

Q-C1
Test error at smallest λ -> 1.325428
Best test error -> 0.522892
Baseline error -> 0.540038
For my dataset, the best test error is slightly lower than the baseline, although the improvement is small.
The best test error (0.522892) is slightly lower than the baseline (0.540038). As shown in Figure 1, crack-like and moisture-like defects produce predominantly opposite voltage changes. Thus, defects at the same location can give opposite signals, making accurate position prediction difficult using dv.
![Figure 3](figures/fig3.png)

Q-C2
λ                  training RMS error    testing RMS error
1e-10 (smallest)    0.000001712           0.721308
0.001 (best)        0.233465              0.302984
100 (largest)       0.574334              0.538725
![Figure 4](figures/fig4.png)

Q-C3
(a) At the smallest λ, the training error is approximately 0.000001712. Since there are 168 training frames and 208 unknowns per output, the model can fit the training data almost exactly, including the noise.

(b) At the largest λ, the training and test errors are 0.574334 and 0.538725, respectively. Increasing λ forces the regression coefficients towards zero, causing the predicted positions to approach (0,0). Therefore, both errors approach their respective centre-guess baseline errors.

(c) The left side represents overfitting due to insufficient regularisation, while the right side represents underfitting due to excessive regularisation.

Q-C4

Mean position error near centre  -> 0.142911
Mean position error near edge    -> 0.306807
Average predicted distance       -> 0.362215
Average true distance            -> 0.498317
The results contradict my prediction, as the mean position error near the centre is smaller than that near the edge.
The average predicted distance (0.362215) is smaller than the average true distance (0.498317), indicating that the model tends to predict positions closer to the centre. This may be due to regularisation, resulting in smaller errors for near-centre defects and larger errors for near-edge defects.




End of report.

