# C4 prediction (written before running the C4 check)

**Prediction:** near-edge defects (true distance > 0.6) will be located more accurately than near-centre defects (true distance < 0.4).

**Reason:** I expect the model to predict defect positions more accurately near the edge than near the centre. Defects near the centre produce weaker voltage changes, making their positions harder to distinguish from noise. Edge defects generally produce stronger signals, which should make their positions easier to estimate.
