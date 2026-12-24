Week 1 Report: Least Squares on a Two-Layer Composite Bar

Part A: PhysicsA1. Why is current density J the same in both layers?
In steady state, charge cannot pile up so $\nabla \cdot \mathbf{J} = 0$, and with insulated sides $\frac{dJ}{dx} = 0$, making $J = I/A$ constant across both layers.A2. What is continuous and what jumps at $x = d$? Write $E_2 / E_1$.
Voltage $\varphi$ and current density $J$ are continuous at $x = d$, while electric field $E$ jumps, giving $\frac{E_2}{E_1} = \frac{J/\sigma_2}{J/\sigma_1} = \frac{\sigma_1}{\sigma_2}$.

Part C: Fit and ExplainC1. 2-Parameter Fit (offset=False)
Fitting without an offset gives $\sigma_1 = 120.44\text{ S/m}$, $\sigma_2 = 44.86\text{ S/m}$, and residual RMS $= 5.99\text{ mV}$ (plot saved in figures/residuals_no_offset.png).
C2. Residual Plot Analysis
The residuals are not random noise—they show a clear trend from $-4.71\text{ mV}$ to $+15.79\text{ mV}$ with an RMS of $5.99\text{ mV}$ ($5.99\times$ noise_std of $1.00\text{ mV}$), proving the model is missing a physical offset.C3. 3-Parameter Fit (offset=True)
Adding $v_0$ gives $\sigma_1 = 119.97\text{ S/m}$, $\sigma_2 = 45.01\text{ S/m}$, $v_0 = 15.37\text{ mV}$, $E_1 = 4.17\text{ V/m}$, $E_2 = 11.11\text{ V/m}$, and residual RMS $= 0.76\text{ mV}$ (plot saved in figures/residuals_with_offset.png).
I trust this 3-parameter model because the trend disappears and the residual RMS ($0.76\text{ mV}$) matches noise_std ($1.00\text{ mV}$).C4. scikit-learn Comparison
LinearRegression() on the offset=False matrix matches my 3-parameter fit ($\sigma_1 = 119.97\text{ S/m}$, $\sigma_2 = 45.01\text{ S/m}$, $v_0 = 15.37\text{ mV}$) because it has fit_intercept=True by default.
Part D: Predict, Then CheckPrediction: Doubling the probe noise will double the standard deviation of $\hat{\sigma}_1$ (factor of $2.0$) since least-squares uncertainty scales linearly with noise.
Result: Across 500 simulated datasets each, $\text{std}(\hat{\sigma}_1)$ went from $0.03955\text{ S/m}$ ($1\times$ noise) to $0.07961\text{ S/m}$ ($2\times$ noise), giving a ratio of $2.01$.
Takeaway: The simulation confirms my prediction closely, with the tiny $0.01$ difference coming from finite (500-trial) random sampling.
Part E: AI UseI explained and solved all the questions in my copy first, using AI to understand the questions and what was required, and then used AI to help write the Python code and understand how each part works; one thing I had to fix was adjusting the function signatures and JSON keys from the AI's code to match the official template.