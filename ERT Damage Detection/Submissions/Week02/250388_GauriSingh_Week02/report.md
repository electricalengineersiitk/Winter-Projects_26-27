## A1: (committed dataset)
## A2: How many intact, crack-like and moisture-like frames does your file have? 
How many intact, crack-like and moisture-like frames does your file have? 
Since total 300 files are there, and as per make_dataset.py file, 
```python
FRAC_INTACT = 0.2     # share of frames with no defect
```
Hence 0.2 is the fraction of frames intact =60 intact.
Using the Python notebook, we get the other two values:
 115 of kind 1 (crack-like)
 125 of kind 2 (moisture-like)

## Of dv and dv_clean, which would a real experiment give you, and why do we keep the other one?
Real experiment gives dv (as mentioned in the assignment pdf also, it has the noise values obtained from the measirement. It occurse due to electronic noise, electrode contact variations, temperature fluctuations, etc)
We keep the other one for studying the physics. For intact frames:
- dv_clean = 0 (as there is no defect)
- dv = noise.. because measurement noise still exists.
This is important because damage detection algorithm must distinguish actual damage from measurement noise.

## A3: Figure 1: on top, v0; below it, dv_clean for one crack-like and one moisture-like frame, both with the defect more than 0.6 from the centre. In two lines: what is the main difference between the two curves?

![Figure 1: Intact and damaged disc readings](figures/fig1.png)

Main difference in the two defects is the polarity. We can see the crack-like defects have +ve peaks in voltage (due to decrease in conductivity in the cracks. Air is a poor conductor) whereas moisture-like defects have -ve voltage peaks(increased conductivity as moisture contains dissolved ions). 

## B1:
![Figure 2](figures/fig2.png)

## B2: Describe Figure 2 with numbers from it: the median of that largest change for defects closer than 0.3 to the centre and for those farther than 0.7, and their ratio. Compare it with the "about 20 times" from the lecture. How many of your damaged frames stay below 3×noise_std, and where are they?


The median peak voltage change for defects closer than 0.3 to the centre is 0.003691065590828657, while for defects farther than 0.7, it is 0.05532865226268768. Their ratio is approximately 15.

This agrees with the trend discussed in the lecture, where the signal near the edge was ~20 times stronger than at the centre. The difference in ratios is because in the lecture the same defect was simulated in different locations, whereas our dataset contains defects of varying sizes, conductivities and positions.

18 out of 240 damaged frames have a peak below 3*noise_std. Their distances from the centre is from 0.019 to 0.414.

Since current is concentrated near the electrodes, defects closer to the centre produce weaker voltage changes. Hence, they are more difficult to detect in the presence of noise.

## C1: Report the test error at the smallest λ, the best test error, and the baseline. You should find this model cannot beat the baseline. Using Figure 1, explain why.

![Figure 3](figures/fig3.png)

- Test error at smallest lambda: 1.5248785903128597
- Best test error: 0.5279573173421069
- Baseline: 0.5279477772993375

The best test error is slightly greater than the baseline.
Therefore, the model cannot perform better than always
guessing the centre.

As observed in Figure 1, crack-like and moisture-like
defects produce opposite voltage-change graphs. For defects at the same location, these opposite
signs can cause the linear regression model to predict
opposite coordinates instead of the same location.

So raw voltage readings are unsuitable here to reliably locate both types of defects.


## C2: Features = |dv|. Report train and test error at the smallest λ, at the best λ (and its value), and at the largest λ. 

![Figure 4](figures/fig4.png)

| Lambda | Training error | Test error |
|---|---:|---:|
| Smallest (1e-10) | 0.0000024441032966 | 0.7910697127682133 |
| Best (0.02512) | 0.2771371832905885 | 0.2975284890049 |
| Largest (100) | 0.5481712729697593 | 0.5269946085277472 |

Taking the absolute value removes the polarity difference
between crack-like and moisture-like voltage graphs
while retaining information about their magnitudes.

The minimum test error decreases to 0.29753, which is
much lower than the baseline of 0.52795.

## C3: Interpretation of the U-curve

### (a)
At the smallest lambda (1e-10), the training error is
almost zero (2.44e-6), while the test error is 0.79107.

There are 168 training frames and 208 unknown weights
per output. Since the no. of unknowns> no. of training samples, the model can closely
fit the training data, including measurement noise.
So the model fits almost all the training samples, including their noise. But performs poorly on new data. (Overfitting, as explained in class also)

### (b)
A large λ forces the weights towards zero. When the weights become very small, the predicted coordinates also become very small.

The model behaves almost like one that always guesses the centre (0,0).
- Training error: 0.54817
- Test error: 0.52699
- Test baseline: 0.52795 (both errors approaching their respective centre-guessing baselines)

### (c)
The left side of the curve represents overfitting, where
the training error is very small but the test error is high.

The right side represents underfitting, where excessive
regularisation prevents the model from learning useful
relationships. The weights become excessively small

At the optimal lambda of 0.02512, the model achieves
a training error of 0.27714 and its minimum test error
of 0.29753.

## C4: Predict, then check

- Mean position error near centre: 0.17378
- Mean position error near edge: 0.34342
- Mean predicted distance: 0.29822
- Mean true distance: 0.48357

Contrary to my prediction, the model locates defects near
the centre more accurately than those near the edge.

The mean predicted distance is smaller thanthe true distance, indicating that the modelunderestimates the distance of defects from the centre.
This may be caused by regularisation shrinkingthe model weights.

Therefore, although edge defects produce stronger voltage
signals, they're located less accurately
by the ridge regression model.