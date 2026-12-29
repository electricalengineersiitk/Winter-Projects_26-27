## A2.

My file has,

* Intact: 60
* Crack-like: 117
* Moisture-like: 123

Out of `dv` and `dv\_clean`, a real experiment will give me `dv` as real experiment contains noise and `dv` is the set containing the noise. `dv\_clean` is kept in the file to understand the physics and can also be used to check how good our model is, as noiseless data is the ideal case for our model.

## A3.

![Figure 1](figures/fig1.png)

The main difference between the two curves is that one defect is driving the voltage change in one direction while the other in opposite direction. From graph the crack like is creating positive voltage difference while moist like is creating negative voltage difference.

## B2.

![Figure 2](figures/fig2.png)

* Median of largest change with defects closer than $0.3$ to the centre: `0.004340382292866707`
* Median of largest change with defects farther than $0.7$ to the centre: `0.046820661053061485`

Althogh lecture example shows that the ration of median with defect farther from centre to the defect closer to centre is  about 20 times smaller but my dataset produces about 10.8 times smaller.

The damaged frames that stay below $`3 \times \text{noise\_std}`$ is 19.
Their positions are:

```
\[0.15328349 0.38999606 0.33228733 0.28731421 0.20605946 0.15778426
 0.39162035 0.20270359 0.15703682 0.03497271 0.1669656  0.12311716
 0.17299014 0.44300667 0.3088388  0.26171998 0.27547877 0.39246612
 0.14808669]
```

## C1.

![Figure 3](figures/fig3.png)

* Test error at smallest $\\lambda$: `1.3584220536257805`
* Best test error: `0.5785658019053089`
* Baseline: `0.5785163024403819`

Our model can't beat the baseline because as from figure 1 we can see that the 2 different type of defect is taking the voltage difference in 2 opposite direction one in positive other in negative so if both the defect is present at the same position say $(x\_0, y\_0)$ then if for one defect it guesses $(x\_0, y\_0)$ then for other it will guess its opposite $(-x\_0, -y\_0)$ due to our linear nature of our model. So to minimize the error our model will ultimately approaches $\\theta \\to 0$ and hence the baseline. Due to this our model can't never beat baseline.

## C2.

![Figure 4](figures/fig4.png)

Train and test error respectively at:

* Smallest $\\lambda$: `1.8615317838895981e-06`, `0.8573047855214599`
* Best $\\lambda$: `0.2891326481353446`, `0.3456384983729896`
* Largest $\\lambda$: `0.5676106698296541`, `0.5775096412723051`

## C3.

**a.)** The training error is almost zero ($1.86 \\times 10^{-6}$) because at small $\\lambda$ ($10^{-10}$) the penalty term remains negligible, and since the number of training frames (168) is less than the number of unknowns per output (208), the model memorizes the training data and performs very well on training data but poorly on test data ($0.8573$). This is the case of overfitting.

**b.)** At largest $\\lambda$ both curves approaches the baseline as due to large $\\lambda$ the penalty term dominates so the model approaches $\\theta \\to 0$ and hence always guesses the centre of disc to $(0, 0)$ and hence approaches baseline.

**c.)** The side with small $\\lambda$ is overfitting and side with large $\\lambda$ is underfitting.

## C4.

I predict that my model will detect the defects far from the edges more accurately as due my model best $\\lambda$ is fairly large so it shrinks the $\\theta \\to 0$ and hence the defect lying closer to centre produces less error than the one far away.

Mean position error of test frames:

* Near the edge ($\\text{distance} > 0.6$): `0.36116955983834853`
* Far from edge ($\\text{distance} < 0.4$): `0.23262580096358765`

As my prediction the mean position error of far from edge is less than the near the edge one. But honestly I expected the the difference between the mean error to be more this.

