# Week 2, C4 prediction (written before running the C4 cell)

At the best lambda I expect the model to locate defects near the edge (distance > 0.6) more accurately than defects near the centre (distance < 0.4).
Reason: from Part B, an edge defect changes the readings much more (larger peak |dv|, well above the noise), while a central defect gives small changes that are closer to the noise level, so the position information is partly buried.

I also expect the predictions to be pulled towards the centre: the mean distance from the centre of my predictions should be smaller than that of the true positions. Ridge shrinks the weights, and when the signal is weak the model falls back towards guessing (0, 0).
