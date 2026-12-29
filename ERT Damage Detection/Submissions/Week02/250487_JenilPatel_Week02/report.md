# Week 2 Report - ERT Damage Detection
**ID:** `250487_JenilPatel`  
**Branch:** `week2/jenil-ridge`  
**Dataset:** `250487_JenilPatel_week02.npz`

---

## Part A: Make and Look at Your Dataset

## Q-A2 Frame Counts and `dv` vs. `dv_clean`
In `250487_JenilPatel_week02.npz` (300 frames total):
- **Intact :** 60
- **Crack-like :** 126
- **Moisture-like:** 114
- **Total damaged:** 240

A real experiment gives us **`dv`** . We keep **`dv_clean`**  to study the underlying physics without having any measurement noise.

## Q-A3 Figure 1 - Baseline and Defect Curves
![Figure 1: v0 and dv_clean for crack-like vs moisture-like defects](figures/fig1.png)

**Main difference between the two curves  :**  
The two curves have opposite signs: the crack-like defect produces positive spikes (peaking near $+0.066$), while the moisture-like defect  produces  negative dips.
Both curves stay near zero away from their defect's nearest electrodes and peak in different index regions because the two defects sit at different positions on the disc.

---

## Part B: What ERT Can See

## Q-B2 Quantitative Summary of Figure 2
![Figure 2: Peak |dv_clean| vs radial distance for damaged frames](figures/fig2.png)

For damaged frames near the centre ($\rho < 0.3$, $n = 27$), the median $\max |\Delta v_{\text{clean}}|$ is $3.903 \times 10^{-3}$, whereas for defects near the boundary ($\rho > 0.7$, $n = 56$), the median is $5.688 \times 10^{-2}$, an **outer-to-inner ratio of 14.57**.
This is smaller than  the ~20× rule-of-thumb from lecture. 
Out of 240 damaged frames, **12 (5.0%)** stay below the $3 \times \text{noise\_std}$ threshold ($3.0 \times 10^{-3}$). All of them lie in the interior/mid-interior region ($\rho \in [0.095, 0.450]$, median $\rho = 0.229$), comprising **5 crack-like (`kind=1`)** and **7 moisture-like (`kind=2`)** defects.

---

## Part C: Ridge Regression - Where Is the Defect?

## Q-C1
![Figure 3: Ridge regression with raw dv features](figures/fig3.png)

- **Baseline `(0, 0)` test RMS error:** `0.5640`
- **Test RMS error at smallest λ (`1e-10`):** `1.3830`
- **Best test RMS error:** `0.5640` at `λ = 6.310e+00`

Ridge regression on raw signed `dv` cannot beat the `(0, 0)` baseline. As shown in Figure 1, a crack-like defect (`kind=1`) and a moisture-like defect (`kind=2`) at the same location produce opposite-signed voltage changes. Because the target `(x, y)` is identical in both cases while the input signs flip, a linear model trained on signed `dv` suffers sign cancellation and shrinks its predictions toward `(0, 0)`.
## Q-C2
![Figure 4: Ridge regression with |dv| features](figures/fig4.png)

- **Smallest $\lambda$ (`1.000e-10`):** train = `0.0000`, test = `0.8751`
- **Best $\lambda$ (`1.585e-02`):** train = `0.2803`, test = `0.2899` (baseline `(0, 0)`: `0.5640`)
- **Largest $\lambda$ (`1.000e+02`):** train = `0.5843`, test = `0.5626`

Switching from signed `dv` to `|dv|` removes the crack-versus-moisture sign cancellation and points towards the same location of defect,, allowing Ridge regression to beat the `(0, 0)` baseline around $\lambda = 1.585\times 10^{-2}$ before heavy shrinkage returns both curves toward the baseline at $\lambda = 10^{2}$.

## Q-C3
- **(a) Smallest $\lambda$ (`1e-10`):** With $n_{\text{train}} = \text{168}$ training frames (2 outputs each, so $2 \times 168 = 336$ scalar targets) and $p = 208$ features per output, the linear system has enough degrees of freedom to interpolate the training set almost exactly, driving training RMS error near zero (`0.0000`).
- **(b) Largest $\lambda$ (`1e+02`):** Both train and test RMS errors approach the `(0, 0)` baseline (`0.5640`) because the penalty $\lambda I$ dominates $A^\top A$, shrinking $\theta \to 0$ so every prediction collapses to `(0, 0)`.
- **(c) Overfitting vs. underfitting:** The **left side** (small $\lambda$) is **overfitting**, and the **right side** (large $\lambda$) is **underfitting**.

## Q-C4
At $\lambda = 1.585 \times 10^{-2}$, test localization is more accurate near the centre than near the edge:

- **Centre ($\rho < 0.4$, $n = 19$):** mean position error = `0.1653`, mean true $r = 0.2656$, mean predicted $r = 0.1033$
- **Edge ($\rho > 0.6$, $n = 34$):** mean position error = `0.2924`, mean true $r = 0.6972$, mean predicted $r = 0.5910$
- **Error ratio (edge / centre):** `1.77×`

This is the opposite of my prediction in `predictions.md` (that outer defects with $\rho > 0.6$ would be located more accurately because of stronger boundary voltage changes). Although boundary defects have higher signal-to-noise ratios in `|dv|`, the model's predicted radii are systematically pulled inward toward `(0, 0)`, from `0.6972` to `0.5910` for edge frames (a `0.1062` radial shortfall) and from `0.2656` to `0.1033` for centre frames (a `0.1623` shortfall). This makes the error at the edge to increase even though it was easier to detect the edge defects as compared to the centre defects.

End of report.
