# Run a search on GBIF limited to the iDigBio network.

Thin wrapper around
[`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)
that always adds the iDigBio network key and includes both present and
absent records (as iDigBio did). Not exported.

## Usage

``` r
gbif_occ_search(...)
```

## Arguments

- ...:

  parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

the
[`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)
result
