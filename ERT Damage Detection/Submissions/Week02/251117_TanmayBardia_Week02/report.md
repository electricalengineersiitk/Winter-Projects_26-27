### Part A
## A1 
committed 251117_TanmayBardia_week02.npz as week 2 checkpoint
## A2
A2: number of frames of each kind:\
**intact:** 60\
**crack-like:** 116\
**moisture-like:** 124
## A3
![fig1](figures/fig1.png)
Conductivity is **higher** than normal in **moisture-like**, which makes current flow easier and **decreases voltage**.\
Conductivity is **lower** than normal in **crack**, which makes current flow harder, **increasing voltage**.

### Part B
## B1
![fig2](figures/fig2.png)
## B2
**median peak for `dist < 0.3`:** 0.0030421135015785694\
**median peak for `dist > 0.7`:** 0.04743584431707859\
**ratio:** 0.06413111319878627\
**ratio (`0.7 / 0.3`):** **15.59** (~in range of 20 times told in the lecture)
**number of damaged frames with `peak < 3 * noise_std`:** **25** (out of 240 frames)\
current flow is strongest near the edge and it weakens towards the center.
`J outer >> J center`\
`delta_V_clean is directly proportional to J_defect` ( from ohms law)\
so median (`dv_clean`) is greater when dist > 0.7

**number of damaged frames with peak < 3 * noise_std**=  25\
**25** out of 240 frames satisfy this condition. \
we can see in figure attached, that majority of these occur very close to center.

### Part C

## C1
![fig 3](figures/fig3.png)

C1: features = dv \
**test error at smallest lambda:** 1.1804909049294345\
**best test error:** 0.5666738900853433\
**baseline:** 0.5699595887612069

The best test error is just slighlty better then baseline. Raw dv should not be better than baseline, as crack produces a positive curve and moisture produces a negative curve, and in a linear model, y hat flips its output, and hence the best result is when thetha hat approaches 0 which is baseline case.

## C2

![fig 4](figures/fig4.png)

C2: features = |dv|
**train error at smallest lambda:** 2.308448624687483e-06

**test error at smallest lambda:** 0.8488874918458167

**train error at best lambda:** 0.25181582264649943

**test error at best lambda:** 0.25544444046432285

**train error at largest lambda:** 0.5539615581815928

**test error at largest lambda:** 0.5689413201889675

## C3
- we have **208 unknowns** vs **168 training frames**, since the model has more freedom, it fits almost perfectly to training data.
- both curves are tending towards **baseline** as we increase lambda, as lambda is large, `theta_hat = inv(A.T * A + lambda * I) @ A.T * b` tends to **0**, which means `y_hat` is predicted as **(0, 0)** which is the same as **baseline**.
- **right side underfitting**, both training and testing errors are large 
- **left side overfitting**, very low training error, very high testing error.

## C4
committed predictions.md to my local
# MY PREDICTION
I think that predictions will be more accurate at edges, as edge defects have stronger signals (~20 times in lecture, ~ 16 times in my data.) and they also sit above the 3*noise_std line. 

Near the center, the readings will be below the 3*noise_std line and get mixed with the noise.
# Actual
**mean position error for test frames with true distance < 0.4:** 0.1329797162282406\
**mean position error for test frames with true distance > 0.6:** 0.266033786531216\
**mean distance from center of predictions:** 0.3918239650751134\
**mean distance from center of true positions:** 0.5386537986911301

mean position error for test frames closer to center is less.

wrong prediction:(

the lambda penalty keeps the prediction closer to the center\
see mean distance from center of prediction\
so the predictions for near the center are pulled close to their original place and for near the edges they are pulled far away, leading to worse predictions.\
Ridge basically acts as a penalty, so the model predictions keep weights smaller.




