# view media endpoint

View individual media records.

## Usage

``` r
idig_view_media(uuid, ...)
```

## Arguments

- uuid:

  GBIF occurrence key of the specimen record

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

list with one element per media item, each a list of the media fields
described in
[`idig_search_media`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md)

## Details

View the media attached to a specimen record. GBIF has no stand-alone
media records, so media are looked up by the GBIF occurrence key of the
specimen they belong to.

## Author

Matthew Collins
