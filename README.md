# checkpoint

Install Packages from Snapshots on the Checkpoint Server for Reproducibility.

Compatibility updates by Renova.

## Changes in 1.0.2.9002

- Removes the unused direct jsonlite dependency from DESCRIPTION.

## Changes in 1.0.2.9001

- Repairs the help link to pkgdepends and aligns the vignette dependency description in `man/checkpoint.Rd`.
- The default historical snapshot service, Microsoft MRAN, was retired in 2023.

## Installation

```r
install.packages("checkpoint", repos = c(
  Renova = "https://renova-r.r-universe.dev",
  CRAN = "https://cloud.r-project.org"
))
```

Version `1.0.2.9001` is based on [CRAN 1.0.2](https://cran.r-project.org/package=checkpoint).

## Credit

Folashade Daniel [cre], Hong Ooi [aut], Andrie de Vries [aut], Gábor Csárdi [ctb] (Assistance with pkgdepends), Microsoft [aut, cph]

Original license `GPL-2`. The source DESCRIPTION retains the author's metadata.
