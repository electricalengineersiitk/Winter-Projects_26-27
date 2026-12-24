**Week 1: Least Squares on a Two-Layer Composite Bar**  
**Student/ID : Budur Navya Reddy (260288_BudhurNavyaReddy)**

**Part A: Physics**

A1. Current Density Uniformity (∇⋅J=0)  
at steady state ,whatever current flows into a small piece of material must flow out(charge will not pile up) & the area is same across the rod so,J=I/A is constant hence ∇.J=0

A2. at the interface voltage (∅) & current density (J) are continuous but E jumps  
as we know J=σE and J1=J2  
σ1E1=σ2E2 hence, E2/E1=σ1/σ2

**Part C: Least-Squares Fitting and Residual Analysis**

C1. The two-parameter fit (no offset) gives σ1 = 0.5818940232 S/m and σ2 = 0.3133008183 S/m.

![Figure 1](media/image1.png)

C2. Discussion of Residuals (offset = False)

For the two parameter model without a voltage offset, the residual RMS was found to be 37.971 mV, which is much larger than the measurement noise standard deviation of 5 mV.

The residuals range approximately from −44.991 mV to 111.903 mV. The residual versus position plot also shows a clear systematic pattern rather than random fluctuations around zero.

This indicates that the model without a voltage offset does not adequately explain the measured data. The large residual RMS suggests that the model is missing an important contribution, possibly a constant voltage offset. Therefore, the two-parameter model without an offset is not a good representation of the measurements.

C3. Fit with Voltage Offset (offset = True)

After including a constant voltage offset in the model, the estimated parameters are:

- σ₁ = 0.581894 S/m

- σ₂ = 0.313301 S/m

- Voltage offset (v₀) = 0.122925 V

The residual RMS becomes:

Residual RMS = 0.004576 V = 4.576 mV

The residual RMS(4.576 mV) is close to the measurement noise standard deviation of 5 mV. This shows that the three-parameter model explains the measured data much better than the model without an offset.

I would trust the three-parameter model more because it accounts for the constant voltage offset and produces residuals that are consistent with the expected measurement noise.

![Figure 1](media/image2.png)

C4.  
Scikit-learn's LinearRegression gives results similar to the three-parameter model (offset=True). This is because fit_intercept=True by default, which automatically includes a constant voltage offset. Hence, its results agree with the model that includes the voltage offset.  
with J=20 A/m2 , E1=34.37052 V/m , E2=63.83637 V/m

**Part D: Monte Carlo Noise Sensitivity (500 Trials)**

the prediction was ,If the probe noise doubles,then the standard deviation of my estimated σ1 will approximately double.

Simulation Results:

Probe noise - Estimated 1 SD  
5 mV - 0.001131 S/m  
10 mV - 0.002301 S/m

Ratio of SDs:  
0.002301\0.001131=2.034

This is because the uncertainty in the measured voltages increases proportionally with the noise. Since the least-squares fit is linear in the measured voltages, doubling the noise should approximately double the uncertainty in the estimated parameters.

**Part E: AI Use and Hygiene**

I used chatgpt to help me understand the assignment,understand the least-squares fitting procedure and it is my first time doing python so it helped me in implementing the required python functions.It also helped me in plotting the graphs for final report.  
one mistake I noticed was that AI initially considered the ground value at (x=0),whereas in the assignment the ground value was at (x=L).i have corrected it to ensure the consistency with the assignment.
