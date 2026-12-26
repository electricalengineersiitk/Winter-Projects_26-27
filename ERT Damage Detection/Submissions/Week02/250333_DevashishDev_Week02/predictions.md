# Week 2 — C4 Prediction

At the best $\lambda$, I predict the model will locate defects **near the edge** ($\text{distance} > 0.6$) more accurately than defects **near the centre** ($\text{distance} < 0.4$).

**Reason:** Defects near the edge produce much larger boundary voltage changes (far higher signal-to-noise ratio) than defects near the centre, whose signals are weak and often comparable to or below the $10^{-3}$ noise floor.
