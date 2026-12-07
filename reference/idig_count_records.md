# Count record endpoint

Count specimen records matching a query.

## Usage

``` r
idig_count_records(rq = FALSE, ...)
```

## Arguments

- rq:

  iDigBio record query in nested list format

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

count of specimen records matching the query(s)

## Details

Quickly return a count of the iDigBio specimen records on GBIF matching
the query provided.

## Author

Matthew Collins

## Examples

``` r
if (FALSE) { # \dontrun{
idig_count_records(rq = list(scientificname = "galax urceolata"))
} # }
```
