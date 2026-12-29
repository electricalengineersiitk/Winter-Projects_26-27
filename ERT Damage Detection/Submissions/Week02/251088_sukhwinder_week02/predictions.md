# Week 2 — C4 prediction (written BEFORE running the C4 cell)

At my best lambda I predict the model will locate defects **near the edge (distance > 0.6) more accurately** than defects near the centre (distance < 0.4).

Reason: defects near the boundary change the electrode readings much more (Figure 2), so their signal-to-noise ratio is far higher, whereas central defects produce changes close to the noise level.
