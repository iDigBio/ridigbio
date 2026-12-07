# view specimen endpoint

View individual specimen records.

## Usage

``` r
idig_view_records(uuid, ...)
```

## Arguments

- uuid:

  GBIF occurrence key of the specimen record (the `uuid` column returned
  by
  [`idig_search_records`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md))

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

nested list with `uuid`, `type`, `data` (the verbatim Darwin Core record
as published, names prefixed with "dwc:"), `indexTerms` (the record in
iDigBio field names) and `attribution` (the GBIF dataset)

## Details

View all information about a specific specimen record.

## Author

Matthew Collins
