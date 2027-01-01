# Assignment_3: Coupled Coil Modelling and Misalignment

**Wireless Power Transfer · EEA Winter Projects 2026**

**Due:** Jan 04, Monday, 11:59 PM

**Submit:** pull request (see the end of this page)

Use the coupled-coil model from Lecture 4 to study how coil position affects load power and efficiency. No hardware is needed.

**Rules**

- Put a text comment with your **name and roll number** on every LTspice schematic (press `T`). It must be visible in every screenshot.
- Put your **roll number in the title** of every plot.
- Show your working for calculations. A final number with no steps is not enough.
- Use AI tools to learn, not to answer. You may be asked to explain any part of your submission.

---

## Q1. Solving the WPT link by hand

A series-series (SS) compensated WPT link operates at 85 kHz with the following parameters:

- Transmitter coil: L₁ = 50 µH, R₁ = 0.5 Ω
- Receiver coil: L₂ = 80 µH, R₂ = 0.8 Ω
- Load: R_L = 8 Ω
- Source: 10 V peak sine wave

Each coil is tuned individually to 85 kHz with a series capacitor. Use RMS phasors for the power calculations.

1. Find C₁, C₂ and the unloaded Q of each coil.
2. Write the two loop equations at resonance. Solve for I₁ and I₂ in terms of M, identifying the reflected resistance R_ref.
3. For k = 0.05, calculate M, R_ref, average input power, average load power and link efficiency. Check the power balance using the coil losses.

## Q2. Coupling and frequency splitting in LTspice

Build the Q1 link in LTspice using the exact capacitor values. Keep the inductors coupled with `K1 L1 L2 {k}` and include both coil resistances.

1. **Coupling sweep.** Use `SINE(0 10 85k)` and step k through 0.02, 0.05, 0.06, 0.1 and 0.2. Measure P_in, P_load and efficiency over 4–5 ms of a 5 ms transient run. Plot P_load and efficiency against k. Compare k = 0.05 with Q1.3. Explain why peak load power and peak efficiency occur at different k values in your sweep.
2. **Frequency splitting.** Use an AC amplitude of 10 V (peak) and `.ac lin 4000 65k 105k` for k = 0.05 and 0.2. Plot load power (|I(RL)|² R_L / 2) against frequency. Identify the peaks and explain the change when k increases in 3–4 lines.

## Q3. From coil position to transferred power

For the Q1 coils at an aligned gap of d₀ = 40 mm, suppose the open-circuit receiver voltage is 1.69 V RMS when the primary current is 1 A RMS at 85 kHz.

Assume L and R stay constant. Use the Lecture 4 dipole approximation for small, well-separated air-core coils, varying one quantity at a time:

- Axial separation: k(d) = k₀(d₀/d)³, with no lateral offset or tilt.
- Lateral offset: k(x)/k₀ = (2 − u²) / [2(1 + u²)^(5/2)], where u = x/d₀, at d = d₀ with parallel coils.
- Angular tilt: k(θ) = k₀ cos θ, with aligned coil centres at d = d₀. θ is the angle between the coil normals.

Write a short MATLAB or Python script using your equations from Q1. Submit the script and its output.

1. Find M₀ and k₀ from the open-circuit measurement.
2. Compute k, P_load and efficiency for d = 40, 60, 80 mm, x = 0, 20, 40 mm and θ = 0°, 30°, 60°, 90° in separate sweeps. Present a table and plot load power and efficiency against each physical quantity.
3. What happens to k and P_load when the gap doubles? State one limitation of the geometry model for real coils.

## Q4. Verify the geometry model in LTspice

Reuse the Q2 schematic and simulate these four positions at 85 kHz with R_L = 8 Ω:

- Reference: d = 40 mm, x = 0, θ = 0°
- Increased gap: d = 80 mm, x = 0, θ = 0°
- Lateral offset: d = 40 mm, x = 40 mm, θ = 0°
- Angular tilt: d = 40 mm, x = 0, θ = 60°

1. Run one transient sweep using `.step param k list ...` with the four k values from Q3. Measure P_load and efficiency using `.meas`, as in Q2.
2. Present a table comparing the simulated and analytical results from Q3. Explain how any decrease in transferred power relates to the change in coupling.

---

## How to submit

Open a pull request to the EEA repo that adds **only** this folder:

```
Wireless Power Transfer System/Assignments/Assignment3/<rollno>-<name>/
├── answers.pdf              ← all written answers, screenshots and plots for Q1–Q4, in question order
├── q2_tuned_link.asc
├── q3_coil_position.m       ← or q3_coil_position.py
└── q4_geometry_validation.asc
```

- PR title: `WPT_Assignment3_Roll_Name`
- Do not upload `.raw` or `.log` files.
- A PR that changes files outside your own folder will not be merged.
- *MAKE SURE TO ADD YOUR FILES IN THE CORRECT FOLDER ONLY, ASK MENTORS FOR ANY HELP NEEDED*

**Help:** Lecture 4 slides and Lectures 1–3 for revision. LTspice Help (F1) for `.ac`, `.tran`, `.step`, `.meas`. [MATLAB Online](https://matlab.mathworks.com/) or [Google Colab](https://colab.research.google.com/) for Q3. Ask doubts in the WhatsApp group or DM any mentor if required.
