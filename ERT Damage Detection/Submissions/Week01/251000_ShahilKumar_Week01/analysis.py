"""Reproduce the report, JSON and residual plots using the assigned NPZ.

Run: python run_analysis.py [path/to/251000_ShahilKumar.npz]
Requires numpy, matplotlib, scikit-learn.
"""
import argparse
import json
from pathlib import Path

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
from sklearn.linear_model import LinearRegression

HERE = Path(__file__).resolve().parent
ID = '251000_ShahilKumar'


def default_data_path():
    # Works from ERT Damage Detection/Submissions/Week01/<ID> Week01/.
    return HERE.parents[2] / 'Assignments' / 'Week01' / 'data' / (ID + '.npz')


def matrix(x, d, L, J, offset=False):
    # Self-contained so analysis remains rerunnable even if official starter
    # functions use a different argument order or return convention.
    columns = [J * np.maximum(d - x, 0), J * (L - np.maximum(x, d))]
    if offset:
        columns.append(np.ones_like(x))
    return np.column_stack(columns)


def fit(M, v):
    p = np.linalg.lstsq(M, v, rcond=None)[0]
    return p, v - M @ p


def rms(r):
    return float(np.sqrt(np.mean(r ** 2)))


def residual_plot(x, r, d, noise_std, title, path, limit):
    fig, ax = plt.subplots(figsize=(8.2, 4.5), layout='constrained')
    ax.axhspan(-noise_std * 1000, noise_std * 1000, color='#d9e6ef',
               alpha=0.8, label='±1 noise SD')
    ax.axhline(0, color='#444444', lw=1)
    ax.axvline(d, color='#bb502b', ls='--', lw=1.5,
               label=f'Interface d = {d:.4f} m')
    ax.scatter(x, 1000*r, s=35, color='#174a73', zorder=3,
               label='Measured − fitted')
    ax.set(xlabel='Probe position x (m)', ylabel='Residual (mV)',
           title=title, ylim=(-limit, limit))
    ax.grid(alpha=0.2)
    ax.legend(loc='upper left', fontsize=9)
    fig.savefig(path, dpi=180)
    plt.close(fig)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('data', nargs='?', type=Path, default=default_data_path())
    args = parser.parse_args()
    if args.data.name != ID + '.npz':
        raise ValueError(f'Use only your assigned dataset: {ID}.npz')
    with np.load(args.data, allow_pickle=False) as D:
        x, v = D['x'], D['v']
        d, L, area, current, noise_std = (float(D[k]) for k in
                                         ('d', 'L', 'area', 'current', 'noise_std'))
    J = current / area
    M2 = matrix(x, d, L, J)
    M3 = matrix(x, d, L, J, offset=True)
    p2, r2 = fit(M2, v)
    p3, r3 = fit(M3, v)
    s2 = 1 / p2[:2]
    s3 = 1 / p3[:2]
    lr = LinearRegression().fit(M2, v)
    np.testing.assert_allclose(lr.coef_, p3[:2], rtol=1e-10)
    np.testing.assert_allclose(lr.intercept_, p3[2], rtol=1e-10)
    lr_no = LinearRegression(fit_intercept=False).fit(M2, v)
    np.testing.assert_allclose(lr_no.coef_, p2, rtol=1e-10)

    # Part D: independent ensembles of 500 Gaussian-noise realisations.
    # The simulation was written after the prediction commit in the draft workspace.
    rng = np.random.default_rng(42)
    truth = M3 @ p3
    spreads = []
    for multiplier in (1, 2):
        estimates = np.empty(500)
        for i in range(500):
            fake_v = truth + rng.normal(0, multiplier * noise_std, size=x.size)
            p_fake, _ = fit(M3, fake_v)
            estimates[i] = 1.0 / p_fake[0]
        spreads.append(float(np.std(estimates, ddof=1)))
    print('Part D: sample SDs (S/m) and ratio:', spreads, spreads[1]/spreads[0])

    # These key names are inferred from the PDF. Reconcile them with the
    # official answers_template.json before submitting.
    answers = {
        'sigma1': float(s3[0]), 'sigma2': float(s3[1]), 'v0': float(p3[2]),
        'residual_rms_3param': rms(r3), 'E1': float(J / s3[0]),
        'E2': float(J / s3[1]), 'sigma1_2param': float(s2[0]),
        'sigma2_2param': float(s2[1]), 'residual_rms_2param': rms(r2),
    }
    (HERE / 'answers.json').write_text(json.dumps(answers, indent=2) + '\n')
    figures = HERE / 'figures'
    figures.mkdir(exist_ok=True)
    # Identical vertical scales for direct comparison; an additional zoom
    # reveals the noise-scale variation of the offset fit.
    limit = float(np.ceil(max(np.abs(r2).max(), np.abs(r3).max()) * 1000 / 5) * 5 + 5)
    residual_plot(x, r2, d, noise_std, 'Two-parameter fit (no voltage offset)',
                  figures / 'residuals_2param.png', limit)
    residual_plot(x, r3, d, noise_std, 'Three-parameter fit (with voltage offset)',
                  figures / 'residuals_3param.png', limit)
    residual_plot(x, r3, d, noise_std, 'Three-parameter residuals — zoomed',
                  figures / 'residuals_3param_zoom.png', 15)
    print(json.dumps(answers, indent=2))
    print('sklearn coefficients:', lr.coef_, 'intercept:', lr.intercept_)
    print('Residual extrema (mV):', r2.min()*1000, r2.max()*1000, r3.min()*1000, r3.max()*1000)
    print('Predicted E2/E1:', s3[0]/s3[1])


if __name__ == '__main__':
    main()
