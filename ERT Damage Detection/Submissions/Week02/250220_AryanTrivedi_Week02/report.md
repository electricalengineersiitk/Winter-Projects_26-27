# Week 2 Assignment #  

**Name:**-Aryan Trivedi  

## Part A: Make and look at your dataset ##  

**A2:** In my file out of 300 frames,the number of intact frames are 60,the number of crack-like frames are 142, and the number of moisture-like frames are 98.  
Out of dv and dv_clean,real experiment will give readings like dv because real experiments always has some noise,we keep dv_clean for studying the physics only to see how the true ERT signal strength changes with defect position.  

**A3:** 
![Figure 1](figures/fig1.png)  
for crack-like,most of the dv_clean value is positive as we know that for crack-like conductivity decreases so resistivity increases and due to this voltage increase and as we define dv_clean is damaged-intact and since damaged voltage is more so this quantity is positive for crack-like,while on the other hand for moisture-like whose conductivity increases its voltage decreases so for moisutre-like dv_clean is negative which we can see in figure where most part of the graph is in negative side.

## Part B: What ERT can see ##  

**B1:**  

![Figure 2](figures/fig2.png)  

**B2:**  

median peak for defects near the centre(distance<0.3) is 0.004205306991934776 and the median peak fore defects near the edge(distance>0.7) is 0.05515791103243828, and the ratio of second to the first is 13.11626265055651,on comparing it with lecture value of 20 it is significantly smaller than that maybe because for two reason in lecture we compare a single point right at the center with the single point near the edge.But this calculation takes median of two broad groups which pulls the near values up and pulls the far down due to which ratio gets smaller than 20 and another reason is in lecture we take same defect type and same size while my dataset mixes different defect radii and types which adds spread to the peak voltage changes in both groups.but still the observation we conclude from this ration remains same that is ERT is more sensitive near the edge than near the center.  
out of 240 frames the number of damaged frames having peak<3*noise_std is 19 and all 19 of these frames are located near the centre—their distances range from 0.04497 to 0.41234

## Part C: Ridge - where is the defect?##  

**C1:Features = dv**  

![Figure 3](figures/fig3.png)   

the test error at the smallest lambda is  1.3661393519859233,test error at the best lambda is 0.5377181894519681,test error at the baseline is 0.555113022382261.the best test error is slightly better than baseline.As seen in Figure 1, a crack-like defect and a moisture-like defect at the same spot have dv of opposite signs.Because Ridge regression is strictly linear, opposite inputs $+X$ and $-X$ produce opposite predictions $+\hat{y}$ and $-\hat{y}$, so it cannot map both of them to same location (x,y).Any non zero theta that makes one defect better makes another one worse so the best compromise is theta=0(i.e. baseline).

**c2:Features = |dv|**  

![Figure 4](figures/fig4.png)   

train error at smallest lambda : 1.6619663313011076e-06 
test error at smallest lambda : 0.7591020333016146
train error at best lambda : 0.22844870548609136 
test error at best lambda : 0.28428075652718565 
train error at largest lambda : 0.5510425280887834
test error at largest lambda : 0.5541223377442918   

**C3:**  

**(a)**-we have **208 unknown weights** per output but since the number of training frames is 168 which is less than 208 our linear system is underdetermined.At the smallest lambda,penalty term is near to zero,so model fits nearly every training point even noisy ones which led to overfitting and as the result of this even though training error becomes very small close to zero but test error becomes high.  
**(b)-** at the largest lambda,both the train and test error curves approaches baseline,when lambda becomes very large,it shrinks every weight of theta towars zero so the model predict (0,0) for every frame regardless of voltage readings.  
**(c)-** left side of the curve is overfitting where lambda is small and model try to memorize the training data,the right side of the curve is underfitting where lambda is large so it shrinks the weights to zero which predicts (0,0) regardless of voltage readings.

**C4:**

**prediction-**i predicted that model would predict defect near the edge more accurately as compared to defect near the center because model is more sensitive near the edge than it is near the center and the lecture's ratio value of 20 and the above verification code also justified it.

**check-**  

mean position error for test frames with true distance<0.4 :  0.1281087841772963  
mean position error for test frames with true distance>0.6 :  0.3296338930869942
the mean distance from the center of my predictions :  0.3675865949809377   
the mean distance from the center of the true positions :  0.5160530204960945

the result did suprise because as per this error in position error is more for edges compared to center ones which is opposite of my prediction.and the hint helped me find the explanation of why this might happens.see the mean distance from the center for my prediction is 0.3676 when the mean distance from the center of the true position is 0.5161 so it tells us that ridge regularisation(penalty term) reduces the weight of theta towards zero,so it pulls predicted value towards (0,0).Defects near the centre are already close to (0,0), so this shrinkage keeps their error small (0.1281), while defects near the edge get pulled far inward, creating a large bias and higher error (0.3296).






