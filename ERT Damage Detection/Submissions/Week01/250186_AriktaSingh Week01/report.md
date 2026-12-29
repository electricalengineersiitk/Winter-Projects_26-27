**PART-A**

**A1.** Why is the current density J the same in both layers? (Two or three lines, using ∇·J = 0.)

The sides of the bar are insulated, making current flow only along x direction.
Applying continuity eq.(∇·J = 0) we obtain dJ_x/dx=0.Hence, the current density remains constant throughtout the bar.
Hence, J1=J2=I/A.


**A2.**At the interface x = d, which of φ, E and J is continuous, and which jumps? Write E2/E1 in
terms of σ1 and σ2.

At the interface, potential (φ) and current density (J) are continuous, while electric field (E) can jump.
Potential is continuous because a finite electric field cannot cause a sudden jump in potential. From the given voltage equation, at x = d, φ(d) = Jρ₂(L − d), giving the same potential from both sides.
J is continuous as proved in A1.
Using Ohm's law, J = σE. Since J remains constant but conductivity changes,
E₁ = J/σ₁ and E₂ = J/σ₂.
Therefore, E₂/E₁ = σ₁/σ₂.



**PART-C**

**C1.** Fit your data with offset=False. Report σ1 and σ2. Plot the residuals vi − ˆvi (in mV)
against x, with a vertical line at x = d.

Using the two-parameter model (offset=False), the estimated conductivities are:

sigma1 =1.87447 S/m

sigma2 =0.35252 S/m

The residuals are plotted against probe position, with a vertical line marking the interface x = d.

![Residuals without offset](figures/residuals_without_offset.png)


**C2.** Look at your residual plot. Is it random noise, or is there a pattern? Describe it using
numbers from your plot, and compare its size with noise
std.

Without the offset, residuals range approximately from -30 mV to +74 mV and show a clear pattern. After including the offset, they range roughly from -14 mV to +12 mV and are more randomly scattered around zero. The noise standard deviation is 5 mV.
.
**C3**Something is missing from the model. Refit with offset=True, which adds a constant v0 to
every reading. Report σ1, σ2, v0 and the residual RMS, plot the residuals again, and compare
the RMS with noise
std. Which model do you trust, and why?

With the offset included sigma1 = 1.70287 S/m, sigma2 = 0.37816 S/m and v0 = 0.11123 V. The residual RMS is 6.915 mV, slightly higher than the noise level of 5 mV. The offset model gives a better fit Hence is more preferable.

![Residuals with offset](figures/residuals_with_offset.png)


**C4** Fit the same data with scikit-learn’s LinearRegression() with its default settings, on
design
matrix(..., offset=False). Which of your two fits does it agree with? Find the
setting that explains why.

The Scikit-learn results match the offset fit because LinearRegression() includes an intercept by default.

Current = 0.002 A
Area = 0.0001 m²
Current density, J = Current / Area = 20 A/m²
Using your offset fit:
σ1 =1.7028735734 S/m
σ2 =0.3781595624 S/m
Therefore:
E_1 =11.74485
E_2 =52.88773


**PART-D**
Results using 500 simulated datasets
Sd at original noise: 0.013825 S/m
Sd at double noise: 0.028207 S/m
Ratio comes out to be 2.04 approx.
Hence,prediction was correct that doubling the noise would double the estimated conductivity uncertainity.

**PART-E**
Used Gpt to understand the entire problem and lec slides cause was running short on time to read and understand everything from scratch.Along with used it to implement and other ai tools to debug the python functions.
Initially, the simulation approach added noise to already noisy measured data had to correct this by generating simulated datasets from the fitted model and then adding fresh noise, so that the uncertainty comparison performed correctly.
