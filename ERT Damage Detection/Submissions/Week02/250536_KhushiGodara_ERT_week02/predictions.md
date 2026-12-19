# C4 Prediction

At my best lambda (`best_lam`), I predict the model will locate defects near the **edge (`dist > 0.6`)** more accurately than defects near the **centre (`dist < 0.4`)**.

Reason: Boundary electrodes sense edge defects much more strongly than centre defects, so noise has far less impact on edge signals.