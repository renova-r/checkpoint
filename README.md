# checkpoint

Install Packages from Snapshots on the Checkpoint Server for Reproducibility.

Compatibility updates by Renova.

## Restore a project by date

Run the following command from the project directory.

```r
checkpoint::checkpoint("2019-03-01")
```

The default is Posit Public Package Manager. Its CRAN snapshots start on
2017-10-10. Dates without a snapshot use the most recent preceding snapshot.
Snapshots can differ from the original MRAN snapshot for the same date.
The `mran_url` argument and `checkpoint.mranUrl` option still accept
MRAN-compatible mirrors. Existing local checkpoints can still be opened.

## Changes in 1.0.3

- Uses the CRAN package `prettyunits` in the tutorial and project-scanning tests.

## Changes in 1.0.2.9003

- Restores date-based installation using Posit Public Package Manager.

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

This release is based on [CRAN 1.0.2](https://cran.r-project.org/package=checkpoint).

## Credit

Folashade Daniel [cre], Hong Ooi [aut], Andrie de Vries [aut], Gábor Csárdi [ctb] (Assistance with pkgdepends), Microsoft [aut, cph]

Original license `GPL-2`. The source DESCRIPTION retains the author's metadata.
