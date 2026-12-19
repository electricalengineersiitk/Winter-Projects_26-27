# Part D prediction (251066_SoniyaMina)

Written before any Part D code.

**Prediction:** if the probe noise doubles, the standard deviation of the estimate of σ1 will
grow by a factor of 2 (very nearly, not necessarily exactly).

**Reasoning:** the least-squares solution is linear in the data, so the error in ρ1 is a fixed
matrix times the noise, and doubling the noise doubles the spread of ρ1. σ1 = 1/ρ1 is not linear,
but for small errors δσ1 ≈ −δρ1/ρ1², so the spread of σ1 should double too.
