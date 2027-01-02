import numpy as np
import matplotlib.pyplot as plt

STUDENT_NAME = "Sarthak Vatsal"
ROLL_NO = "260944"

# Circuit Parameters (from Q1)
f0 = 85e3
w0 = 2 * np.pi * f0
L1, R1 = 50e-6, 0.5
L2, R2 = 80e-6, 0.8
RL = 8.0
V1_rms = 10.0 / np.sqrt(2)

# Q3.1: Reference M0 and k0 at d0 = 40 mm
d0 = 40.0
Voc = 1.69
I1_test = 1.0
M0 = Voc / (w0 * I1_test)
k0 = M0 / np.sqrt(L1 * L2)

print(f"Student: {STUDENT_NAME} ({ROLL_NO})")
print(f"Q3.1 Reference Values: M0 = {M0*1e6:.4f} uH, k0 = {k0:.5f}\n")

def evaluate_link(k_arr):
    M = k_arr * np.sqrt(L1 * L2)
    Rref = (w0 * M)**2 / (R2 + RL)
    I1 = V1_rms / (R1 + Rref)
    I2 = (w0 * M / (R2 + RL)) * I1
    Pin = I1**2 * (R1 + Rref)
    Pload = I2**2 * RL
    eta = np.where(Pin > 0, (Pload / Pin) * 100.0, 0.0)
    return Pload, eta

# Q3.2 Sweeps
d_vals = np.array([40, 60, 80])
k_d = k0 * (d0 / d_vals)**3
Pload_d, eta_d = evaluate_link(k_d)

x_vals = np.array([0, 20, 40])
u = x_vals / d0
k_x = k0 * (2 - u**2) / (2 * (1 + u**2)**2.5)
Pload_x, eta_x = evaluate_link(k_x)

th_vals = np.array([0, 30, 60, 90])
k_th = k0 * np.cos(np.radians(th_vals))
Pload_th, eta_th = evaluate_link(k_th)

print("--- Sweep 1: Axial Separation ---")
for d, k, p, e in zip(d_vals, k_d, Pload_d, eta_d):
    print(f"d = {d:2d} mm | k = {k:.5f} | Pload = {p:6.3f} W | eta = {e:5.2f} %")

print("\n--- Sweep 2: Lateral Offset ---")
for x, k, p, e in zip(x_vals, k_x, Pload_x, eta_x):
    print(f"x = {x:2d} mm | k = {k:.5f} | Pload = {p:6.3f} W | eta = {e:5.2f} %")

print("\n--- Sweep 3: Angular Tilt ---")
for th, k, p, e in zip(th_vals, k_th, Pload_th, eta_th):
    print(f"theta = {th:2d} deg | k = {k:.5f} | Pload = {p:6.3f} W | eta = {e:5.2f} %")

# Plotting
fig, axes = plt.subplots(1, 3, figsize=(15, 4.5))
fig.suptitle(f"WPT Misalignment Analysis - Roll No: {ROLL_NO}", fontsize=13, fontweight="bold")

sweeps = [
    (d_vals, Pload_d, eta_d, "Axial Gap d (mm)"),
    (x_vals, Pload_x, eta_x, "Lateral Offset x (mm)"),
    (th_vals, Pload_th, eta_th, "Angular Tilt theta (deg)")
]

for ax, (xdata, pdata, edata, xlabel) in zip(axes, sweeps):
    ax2 = ax.twinx()
    l1 = ax.plot(xdata, pdata, "b-o", label="Pload (W)")
    l2 = ax2.plot(xdata, edata, "r--s", label="Efficiency (%)")
    ax.set_xlabel(xlabel)
    ax.set_ylabel("Load Power (W)", color="b")
    ax2.set_ylabel("Efficiency (%)", color="r")
    ax.grid(True, alpha=0.3)

plt.tight_layout()
plt.savefig("q3_misalignment_plots.png", dpi=300)
plt.show()
