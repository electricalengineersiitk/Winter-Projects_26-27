# Assignment_2: Resonant Circuits and Modelling the WPT Link

**Wireless Power Transfer · EEA Winter Projects 2026**

**Due:** [Dec 22, Tue, 11:59 PM]

**Submit:** pull request (see the end of this page)


**Rules**

- Put a text comment with your **name and roll number** on every LTspice schematic (press `T`). It must be visible in every screenshot.
- Put your **roll number in the title** of every plot.
- Show your working for calculations. A final number with no steps is not enough.
- Use AI tools to learn, not to answer. You may be asked to explain any part of your submission.

---

## Q1. Designing a resonant coil by hand

A transmitter coil has L = 60 µH and a resistance of R = 0.6 Ω. You want it to resonate at f₀ = 100 kHz in a series RLC circuit driven by an 8 V peak sine wave.

1. Find the capacitor C needed for resonance at 100 kHz.
2. Find the coil's reactance at f₀, the quality factor Q and the bandwidth.
3. At f₀, find the peak current, the average power dissipated, and the peak voltage across the capacitor. Comment on what this voltage means for choosing a real capacitor.
4. Capacitors are sold in standard values. Using the nearest E12 value below your answer to part 1 (39 nF), find the new resonant frequency. If the source is still at 100 kHz, what is the current now, as a fraction of the current at perfect tuning?

## Q2. The same circuit in LTspice

Build the Q1 circuit in LTspice with your exact capacitor value from Q1.1.

1. **Frequency sweep.** Use an AC source and `.ac lin 4000 80k 120k`. Plot the current. Measure f₀ and the −3 dB bandwidth, and work out Q. Compare all three with Q1.
2. **Voltage magnification.** On the same sweep, plot the voltage across the capacitor. Read its peak value and compare it with Q1.3.
3. **Detuning.** Step the capacitor between your exact value and 39 nF (`.step param C list ...`). Measure the current at exactly 100 kHz in each case and compare with Q1.4.
4. **Start-up.** Run a `.tran` of 2 ms with the source at 100 kHz, starting from zero. Plot the current envelope and estimate how many cycles it takes to reach about 99% of its final amplitude. Explain in 3–4 lines why a high-Q circuit takes longer to settle. Hint: the envelope rises with a time constant τ = 2L/R.

## Q3. Parallel resonance

Now connect the same coil (60 µH in series with its 0.6 Ω resistance) **in parallel** with the capacitor from Q1.1.

1. Show that the impedance of the tank at resonance is approximately Z = L / (RC), and compute it. Compare it with Q²R.
2. In LTspice, drive the tank with an AC current source of 1 A and sweep the frequency around 100 kHz. Read the tank voltage at the peak; this equals the tank impedance in ohms. Does it match part 1?
3. In 3–4 lines: how does the behaviour of a parallel tank at resonance differ from the series circuit of Q1? Which quantity is large in each?

## Q4. How coil parameters and frequency affect Q

You are designing a transmitter coil of fixed size. For this coil, the inductance and resistance depend on the number of turns N and the frequency f as follows:

- L = 0.6 µH × N²
- R = 0.03 Ω × N × √(f / 100 kHz)  (the √f term models the skin effect)

Write a short MATLAB or Python script to answer both parts. Submit the script and its output.

1. At f = 100 kHz, compute L, R, Q and the capacitor needed for resonance for N = 5, 10 and 20 turns. Present a table.
2. For N = 10, compute Q and the capacitor needed for f = 50, 100 and 200 kHz. Present a table.
3. From your tables, how does Q scale with N and with f under this model? In 4–5 lines, explain why you can't simply keep increasing N or f to get a better coil.

## Q5. Two tuned coils: modelling the link

Two identical coils, each with L = 60 µH and R = 0.6 Ω, are each tuned with the capacitor from Q1.1 in series. The primary is driven by 8 V peak at 100 kHz. The secondary feeds a load R_L = 8 Ω. The coils are coupled with `K1 L1 L2 {k}`.

1. Write the two loop (KVL) equations for this circuit with all the numbers filled in, at 100 kHz, keeping M as a symbol. You do not need to solve them.
2. In LTspice, for k = 0.05, 0.1 and 0.2, find the average input power, the average load power and the efficiency. Present a table.
3. Repeat k = 0.1 with both capacitors removed. By what factor does the load power change compared with the tuned case?
4. In your table, the load power **decreases** as k increases from 0.05 to 0.2, even though the coils are more tightly coupled. Using your equations from part 1, explain why in 4–5 lines. Hint: think about what the secondary does to the current drawn from the source.
5. For k = 0.1, step R_L from 1 Ω to 50 Ω. Plot efficiency and load power against R_L on the same figure. Report the R_L that gives the highest efficiency and the R_L that gives the highest load power. Are they the same?

## Q6. Short research

1. Qi phone chargers operate over a range of frequencies (roughly 110–205 kHz) rather than at one fixed frequency. Find out why, and explain in 4–5 lines how changing the frequency is used to control the power delivered. Cite your source.
2. High-Q coils are very efficient but easily detuned. Explain in 4–5 lines why, and describe one way a practical WPT system can stay in tune. Cite your source.

---

## How to submit

Open a pull request to the EEA repo that adds **only** this folder:

```
Wireless Power Transfer System/Assignments/Assignment2/<rollno>-<name>/
├── answers.pdf        ← all written answers, screenshots and plots, in question order
├── q2_series_rlc.asc
├── q3_parallel_tank.asc
├── q4_coil_design.m   ← or q4_coil_design.py
└── q5_tuned_link.asc
```

- PR title: `WPT_Assignment2_Roll_Name`
- Do not upload `.raw` or `.log` files.
- A PR that changes files outside your own folder will not be merged.
- *MAKE SURE TO ADD YOUR FILES IN THE CORRECT FOLDER ONLY, ASK MENTORS FOR ANY HELP NEEDED*

**Help:** Lecture 2 and 3 slides; LTspice Help (F1) for `.ac`, `.tran`, `.step`, `.meas`; [MATLAB Online](https://matlab.mathworks.com/) or [Google Colab](https://colab.research.google.com/) for Q4. Ask doubts in the WhatsApp group or DM any mentor if required.
