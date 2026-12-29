# Week 2 Assignment — ERT Damage Detection
## Q-A1 
Made 250186_AriktaSingh_week02.npz as instructed.

## Q-A2
Intact: 60
Crack-like: 116
Moisture-like: 124
(tOTAL=300)
dv would be provided by a real experiment as real experiment would inevitably contain noise.
We would still keep dv-clean as it would help study actual underlying effects of the defects present w/o measurement noise/interferences.

## Q-A3
![Figure 1](figures/fig1.png)
Main diff lies within the redistribution of current within the material due to defects.
Crack reduces local conductivity making lesser current and higher voltage peaks whereas Moisture increases the local conductivity which increases the current and lowers the voltage as compared to the baseline.

## Q-B1
![Figure 2](figures/fig2.png)

## Q-B2
Near from centre Median Peak= 0.004271178040653467
Far from centre Median Peak= 0.05569104850292206
Ratio(Far/Near)= 13.038802871912505
Ratio is approximately 13 which is slightly less than being approx 20 times as mentioned in lec but it shows the same trend of reduced ERT senditivity around closer to centre than the boundaries.
Number below 3*noise_std= 25(out of 240 damaged frames)
Mostly these weak response defects are concentrated near the centre due to less voltage changes.

## Q-C1
![Figure 3](figures/fig3.png)
Test error at smallest lambda: 1.3866012145894748
Best test error: 0.5378007728571642
Baseline error: 0.5448373603011492
Model cant beat the baseline as we are using signed voltage changes(dv).Hence if defects are at same location but their voltage responses point to diff dirn making it unclear for model to learn.
Even one can see from the fig that at small lambda even though training error is almost zero  but testing error is quite high.Increasing the lambda  decreases the testing error.At lamba=0.1(giving the least testing error) test error reaches 0.5378007728571642 closer to baseline 0.5448373603011492 .Hence the model only improves slightly over just guessing the centre.

## Q-C2
![Figure 4](figures/fig4.png)
Smallest lambda: 1e-10
Train error at smallest lambda: 2.480957536861955e-06
Test error at smallest lambda: 0.8530525010736313
Best lambda: 0.015848931924611172
Train error at best lambda: 0.27041025227117893
Test error at best lambda: 0.3136394766753574
Largest lambda: 100.0
Train error at largest lambda: 0.5590286782465319
Test error at largest lambda: 0.5437164074150954

## Q-C3
**(a)**
At smallest lambda(1e-10) training error is almost zero(2.480957536861955e-06).
We have 168 training frames and 208 unknown coefficients for each output.As unknowns are more than training samples, the model can fit the training data almost perfectly hence when λ is very small we get almost zero error called overfitting as well.

**(b)**
Very large lambda heavily restricts the model.Let predicted position of defect be X* theta.Increasing lambda large makes theta almost zero( predicted position (0,0)) i.e. Model predicts that almost every defect is at centre.
Since 0.5448373603011492 is our baseline error ,model mirroring baseline method only makes both training and testing error approx 0.54.

**(c)**
For small λ, the model fits the training data too closely, resulting in overfitting and poor test performance.
For large λ, the model becomes too simple to capture the patterns in the data, resulting in underfitting.
Hemce, at an optimal λ of 0.015848931924611172, the model achieves a training error of 0.27041025227117893 and a minimum test error of 0.3136394766753574.

## Q-C4
Results obtained
Best lambda: 0.015848931924611172
Near-centre mean error: 0.16718858505796377
Near-edge mean error: 0.3736579853626073
Number of near-centre test defects: 21
Number of near-edge test defects: 27
The model predicts near-centre defects more accurately because their mean position error (0.16718858505796377) is lower than that of near-edge defects (0.3736579853626073).
Near-centre group:
Mean true distance: 0.24375928312040712
Mean predicted distance: 0.0777335705234609
Near-edge group:
Mean true distance: 0.7029343250169511
Mean predicted distance: 0.5599537802858557
The model tends to predict positions closer to the centre than the actual positions in both groups. This is particularly noticeable for edge defects as their actual average distance is 0.7029343250169511, but the model predicts 0.5599537802858557.

End of report.