"""Week 1 assignment: least squares on a two-layer composite bar."""
import numpy as np


def design_matrix(x, d, L, J, offset=True):
    """Return the least-squares design matrix for the two-layer bar.

    Unknowns (in this order): rho1 = 1/sigma1, rho2 = 1/sigma2 and, if offset=True, v0.
    """
    x = np.asarray(x, dtype=float).ravel()
    col1 = J * np.maximum(d - x, 0.0)
    col2 = J * (L - np.maximum(x, d))
    if offset:
        return np.column_stack([col1, col2, np.ones_like(x)])
    return np.column_stack([col1, col2])


def solve_normal(A, b):
    """Solve min ||A theta - b|| with the normal equations (A^T A) theta = A^T b."""
    A = np.asarray(A, dtype=float)
    b = np.asarray(b, dtype=float)
    return np.linalg.solve(A.T @ A, A.T @ b)


def solve_lstsq(A, b):
    """Solve min ||A theta - b|| with np.linalg.lstsq."""
    return np.linalg.lstsq(np.asarray(A, dtype=float), np.asarray(b, dtype=float), rcond=None)[0]


def fit_bar(x, v, d, L, current, area, offset=True):
    """Estimate the layer conductivities from probe voltages."""
    J = current / area
    A = design_matrix(x, d, L, J, offset=offset)
    theta = solve_lstsq(A, v)
    return {
        "sigma1": float(1.0 / theta[0]),
        "sigma2": float(1.0 / theta[1]),
        "v0": float(theta[2]) if offset else 0.0,
    }
