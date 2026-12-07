# Translate an iDigBio record query into rgbif::occ_search() parameters.

Not exported.

## Usage

``` r
rq_to_gbif(rq)
```

## Arguments

- rq:

  iDigBio record query in nested list format

## Value

named list of parameters. If the query cannot match any GBIF record the
list has the attribute `no_match = TRUE`.
