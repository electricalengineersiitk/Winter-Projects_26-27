# Week 1 – Part D prediction

**Prediction:** If the probe noise doubles, the spread (standard deviation) of my estimate of σ₁ will **double** (grow by a factor of 2).

**Reasoning:** The fit is linear least squares, θ̂ = (AᵀA)⁻¹Aᵀv, so the error in θ̂ is a fixed linear map of the noise. The matrix A depends only on my probe positions, which do not change, so std(ρ̂₁) is proportional to the noise std. Since σ₁ = 1/ρ₁ and the error is small compared with ρ₁, σ₁ is approximately linear in ρ₁ locally. So std(σ̂₁) is also proportional to the noise: twice the noise gives about twice the spread.
