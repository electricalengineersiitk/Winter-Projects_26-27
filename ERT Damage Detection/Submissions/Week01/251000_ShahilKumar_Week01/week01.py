"""Provisional Week 01 implementation.

IMPORTANT: The official starter was not supplied. The four mathematical
implementations below work, but check names, argument order, defaults and
return types against Assignments/Week01/week01.py before submission.
"""
import numpy as np


def forward_voltage(x, d, L, area, current, sigma1, sigma2, v0=0.0):
    """Evaluate the two-layer voltage (V), including an optional offset."""
    x = np.asarray(x, dtype=float)
    J = current / area
    return J * (np.maximum(d - x, 0.0) / sigma1
                + (L - np.maximum(x, d)) / sigma2) + v0


def design_matrix(x, d, L, area, current, offset=False):
    """Columns multiply rho1, rho2, and (if requested) v0."""
    x = np.asarray(x, dtype=float)
    J = current / area
    columns = [J * np.maximum(d - x, 0.0),
               J * (L - np.maximum(x, d))]
    if offset:
        columns.append(np.ones_like(x))
    return np.column_stack(columns)


def least_squares(A, b):
    """Return the least-squares parameter vector, without an explicit inverse."""
    return np.linalg.lstsq(A, b, rcond=None)[0]


def fit_bar(x, v, d, L, area, current, offset=False):
    """Return (sigma1, sigma2, v0); v0 is zero for a two-parameter fit."""
    M = design_matrix(x, d, L, area, current, offset=offset)
    p = least_squares(M, np.asarray(v, dtype=float))
    return float(1.0 / p[0]), float(1.0 / p[1]), float(p[2]) if offset else 0.0
