# Realisation of an FMCW Radar Using a Software-Defined Radio (SDR) Platform

**Electrical Engineering Association (EEA), IIT Kanpur — Winter Projects 2026–27**

| Role | Name |
| :--- | :--- |
| **Project Advisor** | Professor Nagaditya Poluri |
| **Mentors** | Marut Garg, Utham, Lalit Meena |


---

## 1. Project Overview & Objective

This project introduces the fundamentals of **Frequency-Modulated Continuous-Wave (FMCW)** radar systems while building practical, hands-on skills in **signal generation**, **digital signal processing (DSP)**, and **Software-Defined Radio (SDR)**.

Designed as a **simulation-to-hardware** engineering project, it takes participants from foundational signal-processing tools to building a complete end-to-end radar simulation pipeline—modelling transmitted chirps, target reflections, and beat-frequency extraction to estimate target distance—and finally validating the system on laboratory SDR hardware during one or two supervised lab visits (subject to equipment availability).

---

## 2. How FMCW Radar Works (Technical Background)

Traditional pulsed radars measure distance by sending a short, high-power pulse and timing its round-trip echo directly. At short ranges, light travels across a room in nanoseconds, making direct time-of-flight measurement expensive and hardware-intensive.

**FMCW radar** solves this by transmitting a continuous signal whose frequency sweeps linearly over time—a **linear chirp**—turning tiny time delays into easily measurable **frequency differences**.

```text
  TX Chirp s_tx(t) ──┬──► [ Antenna / Channel ] ──► Target (Distance R)
                     │                                     │
                     │                              Echo delayed by τ = 2R/c
                     ▼                                     │
                 [ Mixer ] ◄──── RX Echo s_rx(t) ──────────┘
                     │
                     ▼
        Beat Signal s_beat(t) = s_tx(t) · s_rx*(t)
                     │
                     ▼
               [ Range-FFT ] ──► Peak at Beat Frequency f_b ──► Distance R
```

### Core Equations

**1. Transmitted Linear Chirp:** A complex baseband chirp sweeping across bandwidth $`B`$ over sweep duration $`T_c`$ has slope $`k = B / T_c`$:

$$
s_{\text{tx}}(t) = \exp\left(j 2\pi \left(f_0 t + \frac{1}{2} k t^2\right)\right)
$$

**2. Round-Trip Propagation Delay:** A stationary target at distance $`R`$ reflects the signal back after a delay (where $`c \approx 3 \times 10^8\,\text{m/s}`$ is the speed of light):

$$
\tau = \frac{2R}{c}
$$

**3. Mixing (Dechirping) & Beat Frequency:** Multiplying the transmitted chirp with the complex conjugate of the received echo ($`s_{\text{beat}}(t) = s_{\text{tx}}(t) \cdot s_{\text{rx}}^{\ast}(t)`$) produces a sinusoid at a constant **beat frequency** $`f_b`$:

$$
f_b = k\tau = \frac{2BR}{c T_c} \quad \Longrightarrow \quad R = \frac{c T_c f_b}{2B}
$$

**4. Range Resolution:** Applying a Fast Fourier Transform (FFT) to the beat signal reveals spectral peaks corresponding to target distances. The minimum separation required to distinguish two adjacent targets depends solely on the chirp bandwidth:

$$
\Delta R = \frac{c}{2B}
$$

### Why Use a Software-Defined Radio (SDR)?
Instead of building fixed-function analog RF radar hardware, an **SDR platform** implements waveform synthesis, mixing, filtering, and spectral analysis in software. This lets us design, visualize, and verify the entire radar transceiver in Python and GNU Radio before deploying the same signal-processing workflow onto physical RF hardware.

---

## 3. What We Aim to Achieve

By the end of the project, participants will have:
1. **Software & DSP Proficiency:** Comfortably use Python (`NumPy`, `SciPy`, `Matplotlib`) and block-based simulation tools (GNU Radio Companion) for complex IQ signal synthesis, spectral analysis, noise/SNR modeling, and real-time visualization.
2. **FMCW Radar Intuition:** Understand radar fundamentals, chirp parameters (bandwidth, duration, slope), aliasing, dechirping, beat frequencies, and range resolution trade-offs.
3. **A Complete Radar Simulation Pipeline:** Build and verify a software FMCW radar simulator that models transmitted chirps and target reflections, extracts beat frequencies via dechirping and FFTs, and visualizes estimated target distances.
4. **Experimental Hardware Validation:** Configure laboratory SDR hardware during supervised lab visit(s), transmit and receive real FMCW signals to detect a stationary target and estimate its distance, and compare experimental results against simulation to understand practical hardware limitations.

---

## 4. Project Roadmap

The project is organized into six progressive stages:

| Phase | Module | Scope & Key Deliverables |
| :--- | :--- | :--- |
| **1** | **Getting Handy with Software Tools** | • Learning Python and DSP libraries (`NumPy`, `SciPy`, `Matplotlib`).<br>• Exploring **GNU Radio Companion** (or MATLAB/Simulink, as available) for signal generation and system simulation.<br>• Building intuition for time-domain plots, FFTs, aliasing, spectrograms, and real-time flowgraphs. |
| **2** | **Understanding Radar & FMCW Principles** | • Fundamentals of radar systems and the working principle of FMCW radar.<br>• Understanding linear chirp signals, bandwidth ($`B`$), chirp duration ($`T_c`$), and frequency variation.<br>• Studying the relationship between chirp parameters and radar range resolution ($`\Delta R`$). |
| **3** | **Understanding FMCW Signal Processing** | • Understanding the round-trip time delay ($`\tau`$) between transmitted and received signals.<br>• Learning signal mixing/dechirping and beat-frequency ($`f_b`$) generation.<br>• Exploring FFT-based frequency analysis to estimate target distance. |
| **4** | **FMCW Radar System Modelling & Simulation** | • Generating FMCW chirp waveforms and modelling reflections from stationary targets.<br>• Simulating the received signal (including noise) and implementing beat-frequency extraction.<br>• Developing a complete software pipeline to estimate and visualize target distance. |
| **5** | **Introduction to Software-Defined Radio** | • Understanding SDR architecture and its role in RF transmission and reception.<br>• Exploring the available laboratory SDR platform and its software environment.<br>• Preparing and adapting the simulated signal-generation and DSP workflow for hardware deployment. |
| **6** | **Hardware Demonstration & Experimental Validation** | • Understanding and configuring the laboratory's available SDR hardware.<br>• Transmitting and receiving FMCW signals during one or two supervised laboratory visits.<br>• Processing received signals to detect a stationary target and estimate its distance.<br>• Comparing simulation results with hardware observations and analyzing practical limitations. |

---

## 5. Repository Structure

```text
FMCW Radar using SDR/
├── Assignments/                                                  # Weekly problem statements and assignment PDFs
├── Lectures/                                                     # Session slides, notes, and lecture materials
├── Resources/                                                    # Weekly resource guides, reading lists, and setup docs
├── Submissions/                                                  # Mentee submissions organized by assignment
│   └── Assignment_1/
│       └── RollNo_Name_Week1/
├── FMCW Radar using a SDR Platform - Prof. Nagaditya Poluri.pdf  # Official project overview & syllabus
├── FMCW_Radar_Recruitment_task.pdf                               # Mentee recruitment task
└── README.md
```

---

## 6. Software Stack & Environment Setup

Our primary development stack uses **Radioconda** to bundle Python, DSP libraries, GNU Radio Companion, and SDR drivers into a single conflict-free environment (MATLAB/Simulink may also be explored optionally where available):

* **Python DSP Stack:** `numpy`, `scipy`, `matplotlib` (run via **VS Code Jupyter Notebooks**)
* **Real-Time Flowgraph Simulation:** **GNU Radio Companion** (`gnuradio-companion`, QT GUI)

### Quick Setup & Verification
Refer to the **Week 1 Resource & Implementation Guide** inside [`Resources/`](./Resources) for OS-specific Radioconda installers and VS Code kernel configuration. Once installed, verify your environment from the Radioconda Prompt / terminal:

```bash
# Verify Python DSP libraries
python -c "import numpy, scipy, matplotlib; print('Ready!')"

# Install Jupyter kernel support for VS Code
pip install ipykernel

# Launch GNU Radio Companion
gnuradio-companion
```

---

## 7. Submission Guidelines (For Mentees)

* Upload an **unzipped** folder named `RollNo_Name_WeekX` into the relevant subfolder under [`Submissions/`](./Submissions) (e.g., `Submissions/Assignment_1/RollNo_Name_Week1/`).
* **Do not upload `.zip` archives**—keeping files unzipped allows Jupyter notebooks (`.ipynb`) and screenshots to render directly in the browser on GitHub.
* Ensure notebooks are **fully executed** before uploading, with all plots (labeled axes with units, titles, legends, and grids) and short Markdown explanations visible.
* Set a fixed random seed (e.g., `np.random.seed(42)`) whenever generating noise so results are reproducible.
* For GNU Radio tasks, upload the `.grc` flowgraph file along with clearly labeled screenshots in a `screenshots/` subfolder.

---

## 8. Contact & Support

For questions about the project, setup troubleshooting, or weekly assignments, reach out to the project mentors (**Utham**, **Marut Garg**, or **Lalit Meena**) through the Electrical Engineering Association (EEA) project group.
