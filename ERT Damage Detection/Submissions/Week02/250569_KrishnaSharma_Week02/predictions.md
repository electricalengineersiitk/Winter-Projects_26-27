# C4 prediction (written before running the C4 cell)

**Prediction:** at the best lambda, the model will locate defects **near the edge (distance > 0.6) more accurately** than defects near the centre (distance < 0.4).

**Reason:** a defect near the edge changes the electrode readings much more than one near the centre (in the lecture the effect differs by about 20 times), so with |dv| as features the edge frames carry a much larger signal compared with the noise, and the position should be easier to read off.
