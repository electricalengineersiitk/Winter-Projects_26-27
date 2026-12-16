"""Week 2: make your personal stand-in ERT dataset with pyEIT.

Usage (from the folder you want the file in):
    python make_dataset.py 250123_AryanSharma

This writes 250123_AryanSharma_week02.npz next to where you run it.
Your roll number is the random seed, so your dataset is yours alone, and
running the script again gives exactly the same file.

You do not need to change this script. Read it: Part A asks about it.

What is inside the .npz (load with D = np.load(path)):
    v0        (208,)    readings of the intact disc, no noise
    dv        (N, 208)  damaged minus intact, WITH measurement noise
    dv_clean  (N, 208)  the same, without noise
    kind      (N,)      0 = intact (no defect), 1 = crack-like (sigma drops),
                        2 = moisture-like (sigma rises)
    x, y      (N,)      defect centre [disc radius = 1]; nan if intact
    r         (N,)      defect radius; nan if intact
    perm      (N,)      defect conductivity (background is 1); 1 if intact
    noise_std           standard deviation of the noise on every reading
"""
import sys
import time

import numpy as np
import pyeit.mesh as mesh
import pyeit.eit.protocol as protocol
from pyeit.eit.fem import EITForward
from pyeit.mesh.wrapper import PyEITAnomaly_Circle

N_FRAMES = 300        # total frames
FRAC_INTACT = 0.2     # share of frames with no defect
NOISE_STD = 1e-3      # same noise level as the live demo
H0 = 0.06             # same mesh size as the live demo
R_MIN, R_MAX = 0.08, 0.25
EDGE_GAP = 0.05       # keep every defect fully inside the disc


def parse_id(arg):
    roll = arg.split("_")[0]
    if not roll.isdigit():
        sys.exit("Give your ID as <roll>_<Name>, e.g. 250123_AryanSharma")
    return arg, int(roll)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    sid, seed = parse_id(sys.argv[1])
    rng = np.random.default_rng(seed)

    m = mesh.create(16, h0=H0)
    proto = protocol.create(16, dist_exc=1, step_meas=1, parser_meas="std")
    fwd = EITForward(m, proto)
    v0 = fwd.solve_eit()

    n = N_FRAMES
    kind = np.zeros(n, dtype=int)
    n_dmg = n - int(round(FRAC_INTACT * n))
    kind[:n_dmg] = rng.integers(1, 3, n_dmg)       # 1 or 2, half each on average
    rng.shuffle(kind)

    x = np.full(n, np.nan)
    y = np.full(n, np.nan)
    r = np.full(n, np.nan)
    perm = np.ones(n)
    dv_clean = np.zeros((n, v0.size))

    t0 = time.time()
    for i in range(n):
        if kind[i] == 0:
            continue
        r[i] = rng.uniform(R_MIN, R_MAX)
        # uniform over the allowed disc: sqrt makes the area density even
        rho = (1 - r[i] - EDGE_GAP) * np.sqrt(rng.uniform())
        ang = rng.uniform(0, 2 * np.pi)
        x[i], y[i] = rho * np.cos(ang), rho * np.sin(ang)
        # crack-like: 10 to 100 times less conductive; moisture-like: 10 to 100 times more
        factor = 10 ** rng.uniform(1, 2)
        perm[i] = 1 / factor if kind[i] == 1 else factor
        defect = PyEITAnomaly_Circle(center=[x[i], y[i]], r=r[i], perm=perm[i])
        m1 = mesh.set_perm(m, anomaly=defect, background=1.0)
        dv_clean[i] = fwd.solve_eit(perm=m1.perm) - v0
        if (i + 1) % 50 == 0:
            print(f"  {i + 1}/{n} frames ({time.time() - t0:.0f} s)")

    dv = dv_clean + rng.normal(0, NOISE_STD, dv_clean.shape)
    out = f"{sid}_week02.npz"
    np.savez_compressed(
        out, v0=v0, dv=dv.astype(np.float32), dv_clean=dv_clean.astype(np.float32),
        kind=kind, x=x, y=y, r=r, perm=perm, noise_std=NOISE_STD, seed=seed,
    )
    print(f"Saved {out}: {n} frames ({n - n_dmg} intact), {v0.size} readings each")


if __name__ == "__main__":
    main()
