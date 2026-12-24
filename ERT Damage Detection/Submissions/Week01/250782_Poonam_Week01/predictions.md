# Week 1 – Part D prediction (250782_Poonam)

**Prediction:** if the probe noise doubles, the spread (standard deviation) of my estimate of σ1 will **double** (grow by a factor of 2).

**Reasoning:** the least-squares estimate is linear in the data, ρ̂ = (AᵀA)⁻¹Aᵀv, so the noise in ρ̂1 is a fixed linear combination of the probe noise and its standard deviation scales exactly with noise_std. σ1 = 1/ρ1 is nonlinear, but for small relative errors δσ1 ≈ σ1²·δρ1, so the spread of σ̂1 should also scale by ≈2 (maybe very slightly more than 2 because of the 1/ρ curvature).
