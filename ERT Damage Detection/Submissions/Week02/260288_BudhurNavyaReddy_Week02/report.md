Week 2 – ERT damage detection
ID: 250221_AryanVats

A2
Of the 300 frames, 60 are intact, 112 are crack-like and 128 are moisture-like. A real experiment gives us noisy measurements(dv). The simulation also gives us dv_clean, so we can isolate the effect of the defect and evalute how accurately our ERT algorithms works under realistic conditions

A3

![Figure 1](figures/fig1.jpeg)

The largest excursion is positive for crack-like frame 18 (+0.09487 at radius 0.657) and negative for moisture-like frame 4 (−0.06865 at radius 0.602).
The curves are not exact mirror images: the two defects are at different locations.


B2

![Figure 2](figures/fig2.jpeg)

The median of largest absolute voltage rises from 0.00254467 near the centre (distance < 0.3, 38 frames) to 0.0473531 near the edge (distance > 0.7, 43 frames). Dividing the second by the first gives 18.61, close to the lecture estimate of 20.

Of the 240 damaged frames, 33 fall below the 0.003 threshold,these frames are concentrated near the centre , where defects produce weaker voltage changes

C1

![Figure 3](figures/fig3.jpeg)

At λ = 1e-10, the test RMS error is 1.136207.The best test error is 0.547006 at λ=0.158489.the centre base line error is 0.549390.therefore,the signed dv model performs only slightly better than simply guessing the centre

Figure 1 shows a sign reversal in the dominant peaks.  switching between a crack and a moisture defect at the sign of the voltage changes . a linear model using signed dv features may therefore struggle to learn a consistent relationship between voltage changes and defect coordinates

C2

![Figure 4](figures/fig4.jpeg)

Lambda              	Train RMS error	 Test RMS error
1e-10  	                 0.000001892 	  0.724313
0.01 (best test value) 	 0.246665	      0.294581
100	                     0.527224	      0.539805
Taking absolute values makes the feature representation less sensitive to whether the conductivity change is positive or negative. The best test error is substantially lower than the centre baseline.

C3
(a) At lambda = 1e-10, the training error is almost zero. There are only 168 training frames but 208 coefficients per output coordinate.Since the number of unknown coefficients is greater than the number of training frames, the system is underdetermined. The model can nearly interpolate the training targets, including the effects of noise.

(b) At very large λ both the train and test RMS errors reach the centre guess base line .strong regularisation pushes the model cofficients towards zero,so the predicted coordinates approach (0,0).

(c) The left side of U-curve where λ is very small represents overfitting .the model fits the training data very well but perform poorly on testing data . the right side , where λ is very large , represents underfitting because strong regularisation makes the model too simple.

C4
the prediction was that hte model would locate the defects at the centre more accurately than defects near the edge because current tends to concentrate near the edges

using the best lambda (λ=0.0251189) the results are:
True location group 	Number of test frames	Mean position error 	Mean predicted radius	Mean true radius
Centre (distance <0.4)   	18                     0.202565	             0.083776	             0.284752
Edge (distance >0.6)	    27	                   0.293424	             0.525237                0.694604
The position error is higher for defects near the edges than for defects near the centre. Therefore, my prediction that the centre would have a higher mean position error was incorrect. The model also tends to predict defect positions closer to the centre than their actual locations.

Across all 72 test frames, the mean predicted radius was 0.335091, compared with a true mean of 0.521727. Predictions tended to fall inward. A guess close to the origin can still be fairly close to a central defect. For outer defects, even a good estimate of radius can miss the location if the direction is wrong. The group averages alone cannot tell us how much of the error came from direction.

End Of Report..