# Basic searching of iDigBio records

Base function to query iDigBio records through GBIF

## Usage

``` r
idig_search(
  type = "records",
  mq = FALSE,
  rq = FALSE,
  fields = FALSE,
  max_items = 1e+05,
  limit = 0,
  offset = 0,
  sort = FALSE,
  ...
)
```

## Arguments

- type:

  string type of records to query, "records" (default) or "media"

- mq:

  iDigBio media query in nested list format

- rq:

  iDigBio record query in nested list format

- fields:

  vector of fields that will be contained in the data.frame

- max_items:

  maximum number of results allowed to be retrieved (fail-safe, at most
  100,000)

- limit:

  maximum number of results returned

- offset:

  number of results to skip before returning results

- sort:

  vector of fields to sort the returned data.frame by. GBIF has no
  server-side sorting, so sorting is applied to the retrieved records.

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html),
  e.g. `curlopts`

## Value

a data frame

## Details

This function is wrapped for media and specimen record searches. Please
consider using
[`idig_search_media`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md)
or
[`idig_search_records`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
instead as they supply nice defaults to this function depending on the
type of records desired.

Searches run on GBIF with
[`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html),
limited to the iDigBio network (networkKey
`68e8e67a-43e6-44a3-8817-dc0e6b70f973`). Fuller documentation of
parameters is in the
[`idig_search_records`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
function's help.

Exported to facilitate wrapping this package in other packages.

## Author

Francois Michonneau

## Examples

``` r
if (FALSE) { # \dontrun{
# Ten media records related to genus Acer specimens
idig_search(type="media", rq=list(genus="acer"), limit=10)
} # }
```
