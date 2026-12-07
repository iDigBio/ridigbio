# ridigbio ![](reference/figures/ridigbioLogo4.png)

[![Build
Status](https://api.travis-ci.com/iDigBio/ridigbio.svg?branch=master)](https://app.travis-ci.com/github/iDigBio/ridigbio)

**ridigbio** is an R package to access
[iDigBio](https://www.idigbio.org/) (Integrated Digitized
Biocollections) specimen records.

Since version 0.5.0 the records are retrieved from
[GBIF](https://www.gbif.org/) with
[rgbif](https://docs.ropensci.org/rgbif/), limited to the [iDigBio
network](https://www.gbif.org/network/68e8e67a-43e6-44a3-8817-dc0e6b70f973),
and returned with the same functions and iDigBio field names as before.
Record identifiers (`uuid`, `recordset`) are now GBIF occurrence and
dataset keys. See `NEWS.md` for the full list of changes.

## Installation

ridigbio is avaliable via [CRAN](https://cran.r-project.org/).

``` r

install.packages("ridigbio")
```

### Error Messages

If R says the package is unavailable, you may not have set a CRAN
mirror. You can do so with:

``` r

chooseCRANmirror()
```

If R says that a binary package is not available, your version of R may
be too old. Please review the versions of R that CRAN has built packages
for on the [CRAN ridigbio package
page.](https://cran.r-project.org/package=ridigbio)

You can download the source package and install manually if there is no
package built for your version of R. You may also need to install any
dependencies.

``` r

install.packages("ridigbio", type="source")
```

On Linux, you may encounter an error during the installation process if
you do not have `libcurl` installed. The method for installing libcurl
will vary between distributions, but on Ubuntu you can install the
latest version via:

    sudo apt install libcurl4

## Getting Started

There are several articles that can help get you started:

- Introduction to ridigbio:
  [`vignette("BasicUsage", package = "ridigbio")`](https://idigbio.github.io/ridigbio/articles/BasicUsage.md)
- Record API Demo:
  [`vignette("RecordAPIDemo", package = "ridigbio")`](https://idigbio.github.io/ridigbio/articles/RecordAPIDemo.md)
- Media API Demo:
  [`vignette("MediaAPIDemo", package = "ridigbio")`](https://idigbio.github.io/ridigbio/articles/MediaAPIDemo.md)
- Fields in ridigbio:
  [`vignette("Fields", package = "ridigbio")`](https://idigbio.github.io/ridigbio/articles/Fields.md)
- Tissue Samples Locator Demo:
  [`vignette("FindTissue", package = "ridigbio")`](https://idigbio.github.io/ridigbio/articles/FindTissue.md)
- Identification of Modified Data:
  [`vignette("ModifiedDataID", package = "ridigbio")`](https://idigbio.github.io/ridigbio/articles/ModifiedDataID.md)
- Identification of Suspicious Coordinates:
  [`vignette("BadCoordinateID", package = "ridigbio")`](https://idigbio.github.io/ridigbio/articles/BadCoordinateID.md)
- Identification of Data Flags:
  [`vignette("IDDataFlags", package = "ridigbio")`](https://idigbio.github.io/ridigbio/articles/IDDataFlags.md)

Most iDigBio users are interested in downloading occurrence records:

``` r

library("ridigbio")
idig_search_records(rq=list(genus="galax"))
idig_search_records(rq=list(family="diapensiaceae"), limit=1000)
idig_count_records(rq=list(scientificname="galax urceolata"))
```

For more than 100,000 records, use a GBIF download:

``` r

rgbif::occ_download(rgbif::pred("networkKey", "68e8e67a-43e6-44a3-8817-dc0e6b70f973"), ...)
```

# Meta

- [Please report any bugs or
  issues.](https://github.com/iDigBio/ridigbio/issues)
- License: MIT
