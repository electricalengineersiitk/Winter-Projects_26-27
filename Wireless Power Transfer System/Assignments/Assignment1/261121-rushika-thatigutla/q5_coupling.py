"""
Q5: Coupling coefficient vs. distance for two identical coaxial circular coils.
Author: Rushika Thatigutla
Roll No: 261121
"""

import numpy as np
import matplotlib.pyplot as plt

# Given parameters
N = 10
r = 0.05          # 5 cm in meters
mu0 = 4 * np.pi * 1e-7
L = 25e-6         # 25 uH in Henrys

# Distance d from 5 cm to 30 cm
d_cm = np.linspace(5.0, 30.0, 500)
d_m = d_cm / 100.0

# Mutual inductance approximation
M = (mu0 * np.pi * (N ** 2) * (r ** 4)) / (2.0 * (r ** 2 + d_m ** 2) ** 1.5)
k = M / L

# Print sample values
for d_val in [5.0, 10.0, 15.0, 20.0, 25.0, 30.0]:
    d_meter = d_val / 100.0
    m_val = (mu0 * np.pi * (N ** 2) * (r ** 4)) / (2.0 * (r ** 2 + d_meter ** 2) ** 1.5)
    k_val = m_val / L
    print(f"d = {d_val:4.1f} cm | M = {m_val * 1e6:7.4f} uH | k = {k_val:.6f}")

# Estimate log-log slopes
def log_slope(d1_cm, d2_cm):
    d1, d2 = d1_cm / 100.0, d2_cm / 100.0
    k1 = ((mu0 * np.pi * (N ** 2) * (r ** 4)) / (2.0 * (r ** 2 + d1 ** 2) ** 1.5)) / L
    k2 = ((mu0 * np.pi * (N ** 2) * (r ** 4)) / (2.0 * (r ** 2 + d2 ** 2) ** 1.5)) / L
    return (np.log10(k2) - np.log10(k1)) / (np.log10(d2_cm) - np.log10(d1_cm))

slope_20_30 = log_slope(20.0, 30.0)
slope_5_10 = log_slope(5.0, 10.0)
print(f"\nSlope of log(k) vs log(d) between 20 cm and 30 cm: {slope_20_30:.4f}")
print(f"Slope of log(k) vs log(d) between  5 cm and 10 cm: {slope_5_10:.4f}")

# Plot k vs d on log-log axes
plt.figure(figsize=(8, 5.5))
plt.loglog(d_cm, k, linewidth=2.2, color="#1f77b4", label="k(d) = M(d) / L")

# Highlight the 20-30 cm and 5-10 cm points
for d_pt in [5.0, 10.0, 20.0, 30.0]:
    d_m_pt = d_pt / 100.0
    k_pt = ((mu0 * np.pi * (N ** 2) * (r ** 4)) / (2.0 * (r ** 2 + d_m_pt ** 2) ** 1.5)) / L
    plt.loglog(d_pt, k_pt, "o", color="#d62728", markersize=6)
    offset = (-88, 6) if d_pt == 30.0 else (6, 4)
    plt.annotate(
        f"({d_pt:.0f} cm, {k_pt:.4f})",
        xy=(d_pt, k_pt),
        xytext=offset,
        textcoords="offset points",
        fontsize=8.5,
    )

plt.xticks([5, 10, 15, 20, 25, 30], ["5", "10", "15", "20", "25", "30"])

plt.title("Coupling Coefficient k vs. Distance d (Log-Log) — Roll No: 261121", fontsize=12, fontweight="bold")
plt.xlabel("Coil Separation d (cm)", fontsize=11)
plt.ylabel("Coupling Coefficient k = M / L", fontsize=11)
plt.grid(True, which="both", linestyle="--", alpha=0.6)
plt.legend()
plt.tight_layout()
plt.savefig("q5_coupling_plot.png", dpi=200)
plt.show()
