# Top records endpoint

Top specimen records summaries.

## Usage

``` r
idig_top_records(rq = FALSE, top_fields = FALSE, count = 0, ...)
```

## Arguments

- rq:

  iDigBio record query in nested list format

- top_fields:

  vector of field names to summarize by, defaults to "scientificname"

- count:

  maximum number of results to return, defaults to 10 and is capped at
  1000

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

nested list of field values with counts of specimen records

## Details

Summarize the count of specimen records in iDigBio according to unique
values in the fields passed. This operates similarly to a SELECT
DISTINCT count(field_name) query in SQL. When multiple fields are
passed, the summaries are nested eg fields=c("country", "genus") would
result in counting the top 10 genera in each of the top 10 countries for
a total of 100 counts.

Summaries use GBIF facets. Taxon summaries (`kingdom` to `genus`) are
based on the GBIF Backbone taxonomy, and `scientificname` values include
the authorship as GBIF reports it. Nested summaries make one GBIF
request per value, so keep `count` small when nesting.

## Author

Matthew Collins

## Examples

``` r
if (FALSE) { # \dontrun{
idig_top_records(rq = list(genus = "acer"), top_fields = "country")
} # }
```
