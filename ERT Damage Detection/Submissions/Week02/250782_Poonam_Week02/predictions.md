# C4 prediction (written before running the C4 cell)

**Prediction:** at my best lambda the model will locate defects **near the centre (distance < 0.4) more accurately** than defects near the edge (distance > 0.6).

**Reason:** the best lambda is chosen on the whole test set and ridge shrinks the predictions towards (0, 0), and the |dv| features lose the sign information, so predictions will tend to be pulled inwards. A pull towards the centre costs little for a defect that is already near the centre, but a lot for a defect near the edge. This works against the other effect I see in Figure 2: the edge defects have a much bigger signal (median 0.048 for distance > 0.7, about 14 times the 0.0034 for distance < 0.3), while 20 of my 240 damaged frames are below 3 x noise_std and all of those are inside distance 0.5. I am not sure which effect wins, but I expect the shrinkage to win.
