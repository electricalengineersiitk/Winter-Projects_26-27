# C4 prediction (written before running the C4 cell)

**Prediction:** at my best lambda the model will locate defects **near the edge (distance > 0.6) more accurately** than defects near the centre (distance < 0.4).

**Reason:** in my Figure 2 the median largest change for defects with distance > 0.7 is about 0.050, roughly 14 times the median for distance < 0.3 (about 0.0036, barely above 3 x noise_std = 0.003). Edge defects therefore give a strong signal compared with the 1e-3 noise, while central defects sit close to the noise level, and 21 of my 240 damaged frames (all with distance < 0.5) are below 3 x noise_std. A model cannot locate a defect that it can hardly see.
