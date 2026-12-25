"""
Project colors and plot style.

    import style
    style.apply()          # use pretty_plots.mplstyle in matplotlib
    style.maincolor        # any color or list from colors.py
"""
from pathlib import Path

from .colors import *

MPLSTYLE = str(Path(__file__).with_name("pretty_plots.mplstyle"))


def apply():
    """Use pretty_plots.mplstyle for every matplotlib figure made after this."""
    import matplotlib.pyplot as plt

    plt.style.use(MPLSTYLE)
