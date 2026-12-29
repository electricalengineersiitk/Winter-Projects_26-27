part A

A1 --> In steady state, charge can't pile up anywhere, so ∇·J = 0.The sides are insulated, so current only flows along x. In    1D, ∇·J = 0 becomes dJ/dx = 0, which means J is constant along the bar.
A2 --->φ is continuous as A jump in voltage would need an infinite field.
        J is continuous as Charge can't accumulate at the glue line.
        Since J₁ = J₂, σ₁E₁ = σ₂E₂, so:
$$\frac{E_2}{E_1} = \frac{\sigma_1}{\sigma_2}$$

part C

C1. Fit without offset
σ1 = 0.5440 S/m, σ2 = 0.2588 S/m

c2. the residual shows a clear pattern ,not random noise 

 C3. Fit with offset
σ1 = 0.5567 S/m, σ2 = 0.2474 S/m, v0 = −144.7 mV, residual RMS = 6.3 mV 

The residuals now scatter randomly between about −13 and +10 mV, with no runs or trend
on either side of the interface

 C4. scikit-learn
LinearRegression() with default settings on the 2-column design matrix gives
σ1 = 0.5567, σ2 = 0.2474 and intercept = −144.7 mV — the same as my offset fit.
The reason is the default fit_intercept=True: scikit-learn adds its own constant
column, so it fits v0 even though I passed only two columns. With fit_intercept=False
it gives σ1 = 0.5440, σ2 = 0.2588, matching my 2-parameter fit.
E1 = J/σ1 = 35.93 V/m, E2 = J/σ2 = 80.83 V/m. E2/E1 = 2.250 = σ1/σ2



part D
> **Note on commit order:** I wrote my prediction and staged it (`git add`)
> before running the simulation, but I forgot the `git commit -m` part of the
> command, so it ended up in the same commit as part_d.py (commit 4a133bb).
> The prediction text is unchanged from what I wrote before running the code.

as predicted the spread of σ1 would double, because the least-squares estimate is a fixed
matrix times the data, so the error in ρ1 scales exactly with the noise, and
σ1 = 1/ρ1 is almost linear over the small range ρ1 varies.

Spread of σ₁ at 1× noise (5 mV) --- 0.001175 S/m
Spread of σ₁ at 2× noise (10 mV)---	0.002207 S/m
ratio---1.879 

the ratio is not exactly 2 as predicted i think this is sampling luck the two runs are independent and the sd is itself uncertain . 

part E
use of ai
i took help of claude while writing the four functions of part B. and also for the syntax of graph generation in part c 