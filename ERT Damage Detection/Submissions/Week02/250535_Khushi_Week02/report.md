## Q-A2
The dataset contains 60 intact frames, 116 crack-like frames, and 124 moisture-like frames.

## Q-A3
The selected crack-like frame is frame 9, at distance 0.6373 from the centre. The selected moisture-like frame is frame 1, at distance 0.6813 from the centre.

![Baseline voltage and clean voltage changes](figures/fig1.png)

## Q-B1
The peak scatter is shown below.

![Peak against distance for damaged frames](figures/fig2.png)

## Q-B2
The median peak for damaged frames with distance below 0.3 is 0.0034244823. The median peak for damaged frames with distance above 0.7 is 0.0460092276. The near/far ratio is 0.0744303367. There are 22 damaged frames below `3 * noise_std`; their distances are:

`[0.34763989, 0.09761961, 0.37968218, 0.12085790, 0.12106384, 0.11301287, 0.11609193, 0.24637618, 0.10349273, 0.15678217, 0.23043089, 0.38674456, 0.14183731, 0.26005466, 0.13817839, 0.22756125, 0.21611814, 0.10799979, 0.20443652, 0.40846431, 0.29714072, 0.12128266]`

## Q-C1
Using `dv` features, the smallest-lambda test RMS error is 1.3178946350, the best test RMS error is 0.5670206977 at lambda = 0.1, and the baseline always-centre RMS error is 0.5711576462.

![C1 ridge lambda sweep with dv features](figures/fig3.png)

## Q-C2
Using `|dv|` features:

- Smallest lambda 1e-10: train 2.2013867057e-06, test 0.7929203802.
- Best lambda 0.01: train 0.2484486685, test 0.3065748172.
- Largest lambda 100: train 0.5368083572, test 0.5703030136.

![C2 ridge lambda sweep with absolute dv features](figures/fig4.png)

## Q-C4
At the best `|dv|` lambda, the mean test position error is 0.1389932872 for true distance below 0.4 and 0.3547512841 for true distance above 0.6. The mean predicted distance from the centre is 0.3645092336, while the mean true distance is 0.5370908401.

End of report.
