# **Week 2- ERT Damage Detection**

Riddhima Mittal

260846

## Part A: Make and look at your dataset

**A2**
As N=300 and we know that 0.2 of them are intact frames, there are 60 intact frames and 240 damaged frames. Out of the 240 damaged ones, 135 are crack-like and 105 are moisture-like frames.

A real experiment would give us dv as these contain the measurement noise which an actual experiment would also have. We use dv_clean to study how the noise measurement affects the voltages and isolate its effects.

**A3**
Figure 1 shows that the selected moisture-like defect produces substantially larger voltage perturbations (maximum absolute change ≈ 0.0780 V) than the selected crack-like defect (≈ 0.0153 V). The moisture-like response has prominent negative peaks, whereas the crack-like response is much smaller and remains closer to zero. The selected defects also have different radii, so their response magnitudes depend on both defect type and defect size.
<img width="989" height="590" alt="fig1" src="https://github.com/user-attachments/assets/83afa4eb-00dc-4de5-9e05-b4be6e6c9085" />


## Part B: What ERT can see

**B2**
Figure 2 shows that ERT is more sensitive to defects farther from the centre.

Near defects (dist < 0.3): Median peak change = 0.003515 V (31 frames).

Far defects (dist > 0.7): Median peak change = 0.053167 V (51 frames).

Ratio: (15.13), compared with approximately 20 times in the lecture. Our result is slightly lower but of the same order.
Using the threshold, 16 damaged frames fall below it. Their distances from the centre range from 0.0604 to 0.4195, showing that low-signal defects are concentrated closer to the centre.

<img width="690" height="440" alt="fig2" src="https://github.com/user-attachments/assets/6f3be550-05ef-4639-9b75-6efcd1d9109d" />


## Part C: Ridge where is the defect?

**C1**
Ridge regression using the noisy voltage readings achieved a minimum test RMS position error of 0.56549 at lambda approx 0.398. At the smallest lambda, the test error was 1.44525. The baseline error obtained by always predicting the centre was 0.56766. Since the best model only marginally outperforms the baseline (by approximately 0.38%), the noisy voltage readings provide very little improvement in predicting defect locations. As Figure 1 shows, crack-like and moisture-like defects at the same location can produce very different voltage changes because their conductivities differ significantly. Therefore, the voltage readings depend not only on the defect's position but also on its type and conductivity.

<img width="613" height="436" alt="fig3" src="https://github.com/user-attachments/assets/80c75d20-240d-4be5-8e76-b5931d5c3394" />


**C2**

| Lambda | Train RMS error | Test RMS error |
|---|---:|---:|
| samllest (10^{-10}) | 0.00000148 | 0.67010 |
| best (0.002512)  | 0.22852 | 0.31817 |
| largest (100) | 0.54923 | 0.56653 |

The minimum test error is 0.31817, achieved at lambda approx 0.002512. The very low training error at the smallest lambda, alongside its much higher test error, indicates overfitting. Increasing regularisation improves generalisation, while excessive regularisation at the largest lambda leads to underfitting.

<img width="613" height="436" alt="fig4" src="https://github.com/user-attachments/assets/cbc9b421-2f2b-4378-97c3-45967f247d5a" />


**C3**

(a) Smallest lambda:
At the smallest lambda, the training error is almost zero, while the test error is much higher (0.67010). There are 192 training frames but 208 unknowns per output. Since there are fewer training samples than unknowns, the model can fit the training data almost perfectly but fails to generalise well to unseen data. This is overfitting.

(b) Largest lambda:

At the largest lambda, the training and test errors approach 0.55 and 0.57, respectively. Strong regularisation shrinks the model coefficients towards zero, so predictions approach (0,0), equivalent to always guessing the centre. Therefore, both errors approach the baseline error of 0.56766.

(c) Overfitting and underfitting:
Left side of the U-curve (small lambda): Overfitting due to weak regularisation and very low training error.
Right side of the U-curve (large lambda): Underfitting due to excessive regularisation, which prevents the model from learning meaningful patterns.

**C4**
I initially predicted that defects near the edge would be located more accurately because ERT is generally more sensitive to boundary defects. However, the results show the opposite.
|Test frames	|Mean position |error|
|---|---:|---:|
|Near centre |dist < 0.4	|0.16037|
|Near edge |dist > 0.6	|0.35006|

The model performs better for defects near the centre, with a lower mean position error.

Comparing the average distances from the centre:
|Group	|Predicted distance	|True distance|
|---|---:|---:|
|Near centre	|0.15454	|0.29605|
|Near edge	|0.52163	|0.69053|

The model consistently predicts defects closer to the centre than their actual positions. For edge defects, the mean predicted distance is 0.52163, compared to the true distance of 0.69053. This underestimation explains the larger error near the edge and contradicts my initial prediction. Therefore, despite stronger signals near the boundary, the model's localisation bias results in larger errors for edge defects, contrary to my prediction.
