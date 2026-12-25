# colors.py
# Samay's color definitions
# LaTeX reads this file too (see style.tex): keep one color per line as name = '#RRGGBB'

# Base color
maincolor = '#FF7070'

# Go-to red and blue
red = '#C80202'
blue = '#00A0BE'

# Maincolor ramp (dark to light, 7 steps)
mc0 = '#910707'
mc1 = '#BE1212'
mc2 = '#E02727'
mc3 = '#DF5E5E'
mc4 = '#E39292'
mc5 = '#EBC1C1'
mc6 = '#F7ECEC'
mc_ramp = [mc0, mc1, mc2, mc3, mc4, mc5, mc6]

# IBM colorblind-safe palette
# https://davidmathlogic.com/colorblind/#%23648FFF-%23785EF0-%23DC267F-%23FE6100-%23FFB000
ibm0 = '#648FFF'  # blue
ibm1 = '#785EF0'  # purple
ibm2 = '#DC267F'  # magenta
ibm3 = '#FE6100'  # orange
ibm4 = '#FFB000'  # yellow
ibm_palette = [ibm0, ibm1, ibm2, ibm3, ibm4]
