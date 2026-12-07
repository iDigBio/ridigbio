# Convert an rgbif occurrence search result to an iDigBio-style data.frame.

Not exported.

## Usage

``` r
gbif_records_to_df(res, fields)
```

## Arguments

- res:

  result of
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

- fields:

  iDigBio field names to return

## Value

data.frame
