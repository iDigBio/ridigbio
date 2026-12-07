# Translate an iDigBio media query into GBIF parameters and local filters.

Not exported.

## Usage

``` r
mq_to_gbif(mq)
```

## Arguments

- mq:

  iDigBio media query in nested list format

## Value

list with `params` (for occ_search) and `filters` (applied to the media
table after download)
