# Count media endpoint

Count media records matching a query.

## Usage

``` r
idig_count_media(rq = FALSE, mq = FALSE, ...)
```

## Arguments

- rq:

  iDigBio record query in nested list format

- mq:

  iDigBio media query in nested list format (see
  [`idig_search_media`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md);
  fields matched after download are ignored here)

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

count of records with media matching the query(s)

## Details

Quickly return a count matching the query(s) provided. GBIF counts
occurrences rather than individual media files, so this is the number of
matching iDigBio specimen records that have media.

## Author

Matthew Collins
