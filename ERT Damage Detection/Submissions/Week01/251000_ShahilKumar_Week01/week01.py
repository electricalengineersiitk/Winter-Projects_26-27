
"""Week 1 assignment: least squares on a two-layer composite bar.

Fill in every function marked TODO. Do not change the function names or
signatures: they are tested automatically on hidden cases.

Copy this file to Submissions/Week01/<ID>_Week01/week01.py
(your ID is your data file name, e.g. 250123_AryanSharma)
"""
import numpy as np


def design_matrix(x, d, L, J, offset=True):
    """Return the least-squares design matrix for the two-layer bar.

    Unknowns: rho1 = 1/sigma1, rho2 = 1/sigma2 and,
    if offset=True, v0.
    """
    x = np.asarray(x, dtype=float)

    c1 = J * np.maximum(d - x, 0)
    c2 = J * (L - np.maximum(x, d))

    if offset:
        return np.column_stack((c1, c2, np.ones_like(x)))

    return np.column_stack((c1, c2))


def solve_normal(A, b):
    """Solve least squares using the normal equations."""
    A = np.asarray(A, dtype=float)
    b = np.asarray(b, dtype=float)

    return np.linalg.solve(A.T @ A, A.T @ b)


def solve_lstsq(A, b):
    """Solve least squares using numpy.linalg.lstsq."""
    return np.linalg.lstsq(A, b, rcond=None)[0]


def fit_bar(x, v, d, L, current, area, offset=True):
    """Estimate the layer conductivities from probe voltages."""
    J = current / area
    A = design_matrix(x, d, L, J, offset=offset)
    theta = solve_lstsq(A, v)

    return {
        'sigma1': float(1.0 / theta[0]),
        'sigma2': float(1.0 / theta[1]),
        'v0': float(theta[2]) if offset else 0.0,
    }
