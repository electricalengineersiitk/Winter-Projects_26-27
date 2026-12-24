# Part D: prediction (committed before any Part D code)

Question: If the probe noise doubled, how would the spread of my estimate of σ₁ change?

Prediction: the spread (standard deviation) of σ̂₁ would approximately double, a factor of 2.**

Reasoning.
The least-squares estimate θ̂ = (AᵀA)⁻¹Aᵀv is linear in the measured data v, and A stays fixed because the probe positions do not change.
So the error in ρ̂₁ is a linear combination of the measurement noise, and its standard deviation grows in direct proportion to the noise level.
Since σ̂₁ = 1/ρ̂₁ is not exactly linear, I use a first-order approximation for small errors: std(σ̂₁) ≈ std(ρ̂₁) / ρ₁². This also scales with the noise.
So doubling the noise should make std(σ̂₁) roughly twice as large. Any small deviation from 2 would likely come from the nonlinearity of the reciprocal.