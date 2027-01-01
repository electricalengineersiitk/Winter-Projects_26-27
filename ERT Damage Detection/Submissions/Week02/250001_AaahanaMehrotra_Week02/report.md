# Week 02
ID: 250001_AaahanaMehrotra

## Part A

### A1
commited the data to the Github repo.

### A2
intact: 60
crack-like 112
moisture-like 128


A real experiment would give dv i.e. the actual signal with the noise. dv_clean is the signal with noise removed which makes it analysis more accurate, and easier to make observations.

### A3
![Figure 1](figures/fig1.png)
The main diference between the two curves is of the sign of the spike values. The curve for the crack-like effect has positive spikes while that for the moisture-like defect has negative spikes. Additionally, the magnitude of spike for the crack-like defects increases as the reading number increases while that for moisture-like defect does not show any such pattern

## Part B
### B1
![Figure 2](figures/fig2.png)
Median peak (dist < 0.3): 0.003069
Median peak (dist > 0.7): 0.047572
Ratio (edge / centre):    15.50

Damaged frames with peak < 3 * noise_std: 19
Their distances: [0.169 0.392 0.3   0.287 0.272 0.22  0.17  0.171 0.161 0.19  0.214 0.398 0.142 0.095 0.208 0.227 0.062 0.105 0.296]

The ratio of 15.5 is slightly less that 20 but still indicates that the voltage signals are much stronger near the edge compared to that near the center

## Part C
### C1

![Figure 3](figures/fig3.png)

test error (smallest lambda = 1e-10): 1.3138
best test error (lambda = 1e+02): 0.5442
baseline (always guess centre): 0.5441

The model does not beat the baseline as it is a linear model trying to fit two features with opposite signs i.e. one positive and one negative and the defects get cancelled if both are present at the same spot.

### C2

![Figure 4](figures/fig4.png)
smallest lambda (1e-10):  train = 0.0000, test = 0.7036
best lambda (6e-03):      train = 0.2767, test = 0.2718
largest lambda (1e+02):   train = 0.5634, test = 0.5432

### C3
(a) The training error is almost 0 as the model has already seen all the data present in the training set. 
The number of parameters is larger than the training samples, which makes the error relatively larger on the test data.

(b) At the largest lambda, both curves approach the baseline (always guess the center) due to the high penalty of having larger weights that the model's prediction go closer to the baseline

(c) At the left side, i.e. when lambda is considerably low, the model is overfit as the training error is nearly 0 and test error is considerably high. 
The right side i.e. when both training and testing errors are high is underfitting

### C4
Even though the signals are much stronger near the edge, the error is lower near the center and the prediction is more accurte near the center.
The prediction i made in my predictions.md file was incorrect.
The average distance from the center of the predictions of the model is less than the that of the true positions.
This is probably because of the penalty on high weights.

