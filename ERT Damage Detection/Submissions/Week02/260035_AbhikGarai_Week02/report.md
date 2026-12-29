# Report for week 2 assignment

## Part A: Make and look at your dataset

A2: After reading the file, we can understand that in the file we have 60 number of intact frames and the number of crack like frames is 117 and the number of moisture-like frames is 123.

Of dv and dv_clean , a real experiment would give us dv as it contains the necessary noise and we will get a bit of different readings everytime in an experiment. the other file dv_clean is provided to just study and understand the physics involving these defects and their detection.

A3: The main difference between the two curves is that the first curve is the voltage readings of the intact disc with no error while the second curve is the voltage difference between the damaged frame and the intact disc for the two kinds of defects(crack-like and moisture-like).
![Figure 1: Two graphs with v0 on top and dv_clean at the bottom for both types of defects](figures/fig1.png)

## Part B: What ERT can see

B2: We can see that the median of peaks(largest changes) of the defects farther than 0.7 is 0.0442 and for those closer than 0.3 is 0.0041 and the ratio is about 11 times(exact value = 10.8243). The ratio is not about 20 times as in the lecture because these values here are calculated in dv_clean with no noise , so there is a difference in the ratios.

![Figure 2: Plot of largest dv_clean against the distance from centre](figures/fig2.png)

Also , we can see that the number of damaged frames with peak < 3 * noise_std is 20 and there distances from the centre is given in this list: [0.16952709 0.36900107 0.12940172 0.21023414 0.39193476 0.28434169
 0.2384461  0.11428181 0.20776914 0.33184248 0.24666735 0.30954751
 0.38200972 0.28610809 0.02122306 0.39924049 0.37015099 0.38229932
 0.21159315 0.16766206]

## Part C: Ridge -where is the defect?

C1: The test error at the smallest lambda = 1.4184
    The best test error = 0.5717
    The baseline error: 0.5783

We can find that this model cannot beat the baseline as we can see from figure 1 that the crack-like and the moisture-like defects give the difference with opposite signed values.So, if we have a crack and moisture defect at the same spot, being a linear model, it cannot predict the same position.The model learns from the magnitude and will bw best trained if the absolute values are given in the training data.4

![Figure 3: train and test error against lambda for X_raw](figures/fig3.png)

C2: The train and test error at smallest lambda, best lambda and the largest lambda is given below:
Train error at smallest lambda: 1.4246286768165744e-06
Test error at smallest lambda: 0.7655664087106091
Train error at best lambda: 0.3005853607015874
Test error at best lambda: 0.33270257856500657
Train error at largest lambda: 0.5457795627993441
Test error at largest lambda: 0.5773383003646402
The best lambda is: 0.03981071705534969

![Figure 4: train and test error against lambda for X_abs](figures/fig4.png)

C3: a) At the smallest lambda, the model memorises the training data along with its noise, so it can exactly predict the position with negligible error.
The number of training frames is 168 and the number of unknowns per output is 208.

b)At the largest lambda, both the curves approach the baseline as on increasing the lambda , the error function depends entirely on the lambda*norm of theta^2 and so the minimum would be zero position.((the norm of A*theta -b)^2 term become negligible to the lambda term)

c)The left side of the curve is overfitting as it chases the noise of the training data and the right side of the curve is underfitting as it is too flat.

C4: The mean position errors for the two groups are :
mean position error for test frames with true distance < 0.4: 0.3627
mean position error for test frames with true distance > 0.6: 0.2700

This is in accordance with my predictions that accuracy will be more(less error) near the edge(error = 0.2700) than near the centre(error= 0.3627).