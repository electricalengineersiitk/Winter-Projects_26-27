# Week 1 Part D Prediction

**Question:** If the probe noise doubled, how would the spread of your estimate of $\sigma_1$ change?

**Prediction:** The spread (standard deviation) of $\hat{\sigma}_1$ will **double** (increase by a factor of 2).

**Reasoning:** In least squares, we find the fitted parameters using $\hat{\theta} = (A^T A)^{-1} A^T V$, which just multiplies a fixed matrix by the measured voltages $V$. Because of this linear relation, doubling the noise in $V$ directly doubles the wobble (spread) in the fitted resistivity $\hat{\rho}_1$. Since $\hat{\sigma}_1 = 1/\hat{\rho}_1$ and the noise is very small compared to $\rho_1$, a tiny change in $\hat{\rho}_1$ changes $\hat{\sigma}_1$ almost linearly, so the spread of $\hat{\sigma}_1$ also doubles.