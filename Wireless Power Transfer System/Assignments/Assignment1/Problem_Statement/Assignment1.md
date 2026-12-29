# Assignment_1: Simulation Tools and Electromagnetic Principles

**Wireless Power Transfer · EEA Winter Projects 2026 ·**
**Due:** [Dec 18, Sat, 11:59 PM] · **Submit:** pull request (see the end of this page)

Everything here can be done online or on your laptop: LTspice, MATLAB Online (or Python / Google Colab), and a web browser. No hardware needed.

**Rules**

- Put a text comment with your **name and roll number** on every LTspice schematic (press `T`). It must be visible in every screenshot.
- Put your **roll number in the title** of every plot.
- Show your working for calculations. A final number with no steps gets half marks.
- Use AI tools to learn, not to answer. You may be asked to explain any part of your submission.

---

## Q1. AC circuit by hand

A series RLC circuit has R = 8 Ω, L = 120 µH and C = 47 nF. It is driven by a 12 V peak sine wave at f = 50 kHz.

1. Find the reactances X_L and X_C, and the total impedance Z (magnitude and phase angle). Is the circuit inductive or capacitive at 50 kHz? 
2. Find the peak current, the power factor, and the average power dissipated in R. 
3. At what frequency f₀ is the current largest? What are the peak current and average power at f₀? 

## Q2. The same circuit in LTspice

Build the Q1 circuit in LTspice.

1. **Transient.** Run `.tran` at 50 kHz long enough to see a steady sine. Plot the source voltage and the circuit current together. Measure the time shift between them and convert it to a phase angle. Does it match Q1.1? 
2. **Frequency sweep.** Use an AC source and `.ac dec 200 10k 300k`. Plot the current magnitude. Mark f₀ and the two −3 dB points, then report the bandwidth and Q = f₀ / BW. 
3. **Power.** Back in `.tran` at 50 kHz, find the average power in R using either Alt + click / Ctrl + click on the trace, or a `.meas` statement. Compare it with Q1.2. Explain how you made sure you were averaging over whole cycles. 
4. **Effect of R.** Add `.step param R list 2 8 20` (set the resistor's value to `{R}`) and repeat the AC sweep. How do the height and width of the peak change? Explain in 3–4 lines. 

## Q3. Mutual inductance by hand

Two coils have self-inductances L₁ = 40 µH and L₂ = 90 µH. When they are connected in series so that their fields add (series-aiding), the total inductance measures 160 µH.

1. Find the mutual inductance M and the coupling coefficient k. 
2. What total inductance would you expect if one coil were reversed (series-opposing)? 
3. A 3 A peak, 100 kHz current flows in coil 1. What open-circuit voltage appears across coil 2? 
4. The gap between the coils is increased from 5 cm to 7.5 cm. Assuming k falls as 1/d³, find the new k and the new open-circuit voltage. State one reason this 1/d³ assumption might be inaccurate at these distances. 

## Q4. Coupled coils in LTspice

Build two coupled coils with the Q3 values: L₁ = 40 µH and L₂ = 90 µH, coupled with `K1 L1 L2 {k}`. Drive L₁ with `SINE(0 10 100k)` through a 2 Ω resistor. Connect a 20 Ω load across L₂. Use no capacitors.

1. Step `k` through 0.05, 0.1, 0.25, 0.5 and 0.9. For each value, find the average power delivered by the source and the average power in the 20 Ω load. Present the results as a table. 
2. Plot load power against k (MATLAB Online, Python or a spreadsheet; log scale on the power axis). What happens to efficiency (P_load / P_in) as k falls? 
3. Now add a capacitor in series with L₂ chosen to resonate with it at 100 kHz (calculate its value). Repeat for k = 0.1 only. By roughly what factor does the load power change? Explain in 2–3 lines why. 

## Q5. How fast does coupling fall with distance?

For two identical coaxial circular coils (N turns each, radius r) separated by a distance d much larger than r, a useful approximation is:

$$M \approx \frac{\mu_0 \pi N^2 r^4}{2\,(r^2 + d^2)^{3/2}}$$

Take N = 10, r = 5 cm, μ₀ = 4π × 10⁻⁷ H/m, and L₁ = L₂ = 25 µH.

1. Write a short MATLAB or Python script that computes M and k = M/L for d from 5 cm to 30 cm. Plot k against d on log–log axes. Submit the script and the plot. 
2. From your plot, estimate the slope of log k against log d between 20 cm and 30 cm. Is it close to −3? Why is it less steep between 5 cm and 10 cm? 

## Q6. Short research

1. Find one real product, other than a phone charger, that uses wireless power transfer (for example an electric toothbrush, a medical implant, an EV charger or an RFID system). State its operating frequency, power level and gap distance, with a link to your source. 
2. A coin placed on a wireless charger gets hot. Explain why in 4–5 lines, using Faraday's law and Lenz's law. 

---

## How to submit

Open a pull request to the EEA repo that adds **only** this folder:

```
WPT/Assignments/Assignment1/<rollno>-<name>/
├── answers.pdf        ← all written answers, screenshots and plots, in question order
├── q2_rlc.asc
├── q4_coupled.asc
└── q5_coupling.m      ← or q5_coupling.py
```

- PR title: `[WPT][Week 01] <Name> <Roll No>`
- Do not upload `.raw` or `.log` files.
- A PR that changes files outside your own folder will not be merged.

**Help:** Lecture 1 slides; LTspice Help (F1) for `.tran`, `.ac`, `.step`, `.meas`; [MATLAB Online](https://matlab.mathworks.com/) or [Google Colab](https://colab.research.google.com/) for Q5. Ask doubts in the WhatsApp group.
