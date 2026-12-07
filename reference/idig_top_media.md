# Top media endpoint

Top media records summaries.

## Usage

``` r
idig_top_media(rq = FALSE, mq = FALSE, top_fields = FALSE, count = 0, ...)
```

## Arguments

- rq:

  iDigBio record query in nested list format

- mq:

  iDigBio media query in nested list format

- top_fields:

  vector of field names to summarize by

- count:

  maximum number of results to return, capped at 1000

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

nested list of field values with counts of media records

## Details

Summarize the count of media records in iDigBio according to unique
values in the fields passed. This operates similarly to a SELECT
DISTINCT count( field_name) query in SQL. When multiple fields are
passed, the summaries are nested eg fields=c("country", "genus") would
result in counting the top 10 genera in each of the top 10 countries for
a total of 100 counts.

Counts are of specimen records with media (see
[`idig_count_media`](https://idigbio.github.io/ridigbio/reference/idig_count_media.md)).
`top_fields` can be any field supported by
[`idig_top_records`](https://idigbio.github.io/ridigbio/reference/idig_top_records.md),
plus `mediatype`.

## Author

Matthew Collins
