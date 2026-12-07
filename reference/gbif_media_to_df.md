# Convert an rgbif occurrence search result to an iDigBio-style media table.

One row per media item. Not exported.

## Usage

``` r
gbif_media_to_df(res)
```

## Arguments

- res:

  result of
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

data.frame with every media field
