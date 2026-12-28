import argparse
import json
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
from sklearn.linear_model import LinearRegression

from week01 import design_matrix, fit_bar

SCRIPT_DIR = Path(__file__).resolve().parent
DATA_FILENAME = "251150_UtkarshGupta.npz"


def resolve_data_path(explicit_path):
    """Locate the dataset either from --data or standard repository/workspace paths."""
    if explicit_path is not None:
        p = Path(explicit_path)
        if not p.exists():
            raise FileNotFoundError(f"Dataset not found: {p}")
        return p

    candidates = [
        SCRIPT_DIR.parents[2] / "Assignments" / "Week01" / "data" / DATA_FILENAME,
        SCRIPT_DIR.parents[2] / DATA_FILENAME,
        SCRIPT_DIR / DATA_FILENAME,
        Path(DATA_FILENAME),
    ]
    for candidate in candidates:
        if candidate.exists():
            return candidate
    searched = ", ".join(str(c) for c in candidates)
    raise FileNotFoundError(f"Dataset {DATA_FILENAME} not found. Checked: {searched}")


def load_dataset(path):
    """Load an .npz probe dataset supporting both lowercase (x, v) and uppercase (X, V) keys."""
    with np.load(path) as D:
        x_key = "x" if "x" in D else "X"
        v_key = "v" if "v" in D else "V"
        return {
            "x": np.asarray(D[x_key], dtype=float),
            "v": np.asarray(D[v_key], dtype=float),
            "d": float(D["d"]),
            "L": float(D["L"]),
            "area": float(D["area"]),
            "current": float(D["current"]),
            "noise_std": float(D["noise_std"]),
        }


def forward_model(x, d, L, J, sigma1, sigma2, v0=0.0):
    """Compute ideal voltages phi(x) + v0 along the two-layer bar."""
    A = design_matrix(x, d, L, J, offset=False)
    return A @ np.array([1.0 / sigma1, 1.0 / sigma2], dtype=float) + v0


def compute_residuals(x, v, d, L, J, fit_res, offset):
    """Compute prediction residuals v - v_hat and RMS error in Volts."""
    A = design_matrix(x, d, L, J, offset=offset)
    if offset:
        theta = np.array([1.0 / fit_res["sigma1"], 1.0 / fit_res["sigma2"], fit_res["v0"]], dtype=float)
    else:
        theta = np.array([1.0 / fit_res["sigma1"], 1.0 / fit_res["sigma2"]], dtype=float)
    residuals = v - A @ theta
    rms = float(np.sqrt(np.mean(residuals ** 2)))
    return residuals, rms


def plot_residuals(x, residuals, d, noise_std, title, save_path):
    """Plot residuals in mV against probe position with interface and noise references."""
    res_mV = residuals * 1e3
    noise_mV = noise_std * 1e3
    rms_mV = float(np.sqrt(np.mean(res_mV ** 2)))

    fig, ax = plt.subplots(figsize=(8, 4.5))
    ax.axhline(0.0, color="black", linewidth=1.0)
    ax.axhline(noise_mV, color="gray", linewidth=0.9, linestyle=":", label=f"+/- noise_std ({noise_mV:.3f} mV)")
    ax.axhline(-noise_mV, color="gray", linewidth=0.9, linestyle=":")
    ax.axvline(d, color="crimson", linewidth=1.5, linestyle="--", label=f"Interface x = d ({d:.4f} m)")
    ax.scatter(x, res_mV, s=28, color="steelblue", zorder=3, label=f"Residuals (RMS = {rms_mV:.3f} mV)")

    ax.set_xlabel("Probe position x [m]")
    ax.set_ylabel("Residual (v_i - v_hat_i) [mV]")
    ax.set_title(title)
    ax.grid(True, alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig(save_path, dpi=200)
    plt.close(fig)


def run_part_d(data, fit_3p, n_trials=500, seed=42):
    """Run Monte Carlo simulation for Part D at 1x and 2x probe noise."""
    rng = np.random.default_rng(seed)
    x, d, L = data["x"], data["d"], data["L"]
    area, current, noise_std = data["area"], data["current"], data["noise_std"]
    J = current / area

    v_true = forward_model(x, d, L, J, fit_3p["sigma1"], fit_3p["sigma2"], v0=fit_3p["v0"])

    results = {}
    for label, mult in [("1x_noise", 1.0), ("2x_noise", 2.0)]:
        sigma1_samples = np.empty(n_trials, dtype=float)
        for i in range(n_trials):
            v_sim = v_true + rng.normal(0.0, mult * noise_std, size=x.shape)
            sigma1_samples[i] = fit_bar(x, v_sim, d, L, current, area, offset=True)["sigma1"]
        results[label] = float(np.std(sigma1_samples, ddof=1))

    results["ratio_2x_over_1x"] = results["2x_noise"] / results["1x_noise"]
    return results


def main():
    parser = argparse.ArgumentParser(description="Run Week 1 ERT Least-Squares Assignment.")
    parser.add_argument("--data", type=str, default=None, help="Path to .npz dataset.")
    parser.add_argument("--outdir", type=str, default=str(SCRIPT_DIR), help="Output folder for figures/ and JSON.")
    parser.add_argument("--skip-part-d", action="store_true", help="Skip Part D simulation.")
    parser.add_argument("--seed", type=int, default=42, help="Random seed for Part D.")
    args = parser.parse_args()

    data_path = resolve_data_path(args.data)
    data = load_dataset(data_path)

    outdir = Path(args.outdir)
    fig_dir = outdir / "figures"
    fig_dir.mkdir(parents=True, exist_ok=True)

    x, v = data["x"], data["v"]
    d, L, area, current, noise_std = data["d"], data["L"], data["area"], data["current"], data["noise_std"]
    J = current / area

    print(f"=== Running on: {data_path.name} ({len(x)} probes, J={J:.2f} A/m^2, noise_std={noise_std*1e3:.4f} mV) ===")

    # Part C1 & C2: 2-param fit (offset=False)
    fit_2p = fit_bar(x, v, d, L, current, area, offset=False)
    res_2p, rms_2p = compute_residuals(x, v, d, L, J, fit_2p, offset=False)
    plot_residuals(
        x, res_2p, d, noise_std,
        "Residuals vs. Position (offset=False, 2-param)",
        fig_dir / "residuals_no_offset.png",
    )
    print("\n--- Part C1 & C2 (offset=False) ---")
    print(f"sigma1 (2-param) = {fit_2p['sigma1']:.6f} S/m")
    print(f"sigma2 (2-param) = {fit_2p['sigma2']:.6f} S/m")
    print(f"residual RMS     = {rms_2p*1e3:.4f} mV ({rms_2p/noise_std:.2f}x noise_std)")
    print(f"residual range   = [{res_2p.min()*1e3:.4f}, {res_2p.max()*1e3:.4f}] mV")

    # Part C3: 3-param fit (offset=True)
    fit_3p = fit_bar(x, v, d, L, current, area, offset=True)
    res_3p, rms_3p = compute_residuals(x, v, d, L, J, fit_3p, offset=True)
    plot_residuals(
        x, res_3p, d, noise_std,
        "Residuals vs. Position (offset=True, 3-param)",
        fig_dir / "residuals_with_offset.png",
    )
    E1 = J / fit_3p["sigma1"]
    E2 = J / fit_3p["sigma2"]
    print("\n--- Part C3 (offset=True) ---")
    print(f"sigma1 (3-param) = {fit_3p['sigma1']:.6f} S/m")
    print(f"sigma2 (3-param) = {fit_3p['sigma2']:.6f} S/m")
    print(f"v0               = {fit_3p['v0']*1e3:.4f} mV ({fit_3p['v0']:.6e} V)")
    print(f"residual RMS     = {rms_3p*1e3:.4f} mV ({rms_3p/noise_std:.2f}x noise_std)")
    print(f"E1 = J / sigma1  = {E1:.6f} V/m")
    print(f"E2 = J / sigma2  = {E2:.6f} V/m")

    # Part C4: scikit-learn LinearRegression() check
    A_2p = design_matrix(x, d, L, J, offset=False)
    sk = LinearRegression().fit(A_2p, v)  # default: fit_intercept=True
    sigma1_sk = float(1.0 / sk.coef_[0])
    sigma2_sk = float(1.0 / sk.coef_[1])
    print("\n--- Part C4 (sklearn LinearRegression on offset=False matrix) ---")
    print(f"fit_intercept = {sk.fit_intercept}")
    print(f"sigma1 = {sigma1_sk:.6f} S/m | sigma2 = {sigma2_sk:.6f} S/m | v0 = {sk.intercept_*1e3:.4f} mV")

    # Part D: Monte Carlo Check
    if not args.skip_part_d:
        part_d = run_part_d(data, fit_3p, n_trials=500, seed=args.seed)
        print("\n--- Part D (500 Monte Carlo trials each) ---")
        print(f"std(sigma1_hat) at 1x noise = {part_d['1x_noise']:.6f} S/m")
        print(f"std(sigma1_hat) at 2x noise = {part_d['2x_noise']:.6f} S/m")
        print(f"Ratio (2x / 1x)             = {part_d['ratio_2x_over_1x']:.4f}")

    # Save JSON matching Assignments/Week01/answers_template.json in SI units
    out = {
        "sigma1_2param": fit_2p["sigma1"],
        "sigma2_2param": fit_2p["sigma2"],
        "sigma1": fit_3p["sigma1"],
        "sigma2": fit_3p["sigma2"],
        "v0": fit_3p["v0"],
        "residual_rms_3param": rms_3p,
        "sigma1_sklearn": sigma1_sk,
        "sigma2_sklearn": sigma2_sk,
        "E1": E1,
        "E2": E2,
    }

    json_path = outdir / "answers.json"
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(out, f, indent=2)
    print(f"\nSaved plots in {fig_dir}/ and numbers in {json_path}")


if __name__ == "__main__":
    main()
