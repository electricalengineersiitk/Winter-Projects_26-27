# C4 prediction (written before running the C4 cell)

**Prediction:** at the best lambda the model will locate defects near the **edge** (distance > 0.6) more accurately than defects near the centre (distance < 0.4).

**Reason:** from Figure 2, a defect near the edge produces a much larger voltage change (outer median about 16 times the inner median), so its signal stands well above the noise. Central defects give tiny signals, and 21 of my damaged frames are below 3 x noise, all of them at distance < 0.45, so the model has little to work with there.
