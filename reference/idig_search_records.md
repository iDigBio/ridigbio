# Searching of iDigBio records

Function to query iDigBio specimen records (served through GBIF)

## Usage

``` r
idig_search_records(
  rq,
  fields = FALSE,
  max_items = 1e+05,
  limit = 0,
  offset = 0,
  sort = FALSE,
  ...
)
```

## Arguments

- rq:

  iDigBio record query in nested list format

- fields:

  vector of fields that will be contained in the data.frame, limited set
  returned by default, use "all" to get all indexed fields

- max_items:

  maximum number of results allowed to be retrieved (fail -safe)

- limit:

  maximum number of results returned

- offset:

  number of results to skip before returning results

- sort:

  vector of fields to sort the returned data.frame by (sorting is done
  locally on the retrieved records)

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

A data frame with fields requested or the following default fields:

- uuid: GBIF occurrence key.

- [occurrenceID](https://dwc.tdwg.org/list/#dwc_occurrenceID)

- [catalognumber](https://rs.tdwg.org/dwc/terms/catalogNumber)

- [family](https://rs.tdwg.org/dwc/terms/family) - may be reassigned by
  iDigBio

- [genus](https://dwc.tdwg.org/list/#dwc_genus) - may be reassigned by
  iDigBio

- [scientificname](https://rs.tdwg.org/dwc/terms/scientificName) - may
  be reassigned by iDigBio

- [country](https://rs.tdwg.org/dwc/terms/country) - may be modified by
  iDigBio

- [stateprovince](https://rs.tdwg.org/dwc/terms/stateProvince)

- geopoint: GBIF decimalLongitude/decimalLatitude, returned as
  geopoint.lon and geopoint.lat.

- [data.dwc:eventDate](https://dwc.tdwg.org/list/#dwc_eventDate)

- [data.dwc:year](https://dwc.tdwg.org/list/#dwc_year)

- [data.dwc:month](https://dwc.tdwg.org/list/#dwc_month)

- [data.dwc:day](https://dwc.tdwg.org/list/#dwc_day)

- collector: GBIF recordedBy.

- recordset: GBIF dataset key.

## Details

Wraps
[`idig_search`](https://idigbio.github.io/ridigbio/reference/idig_search.md)
to provide defaults specific to searching specimen records. Using this
function instead of
[`idig_search`](https://idigbio.github.io/ridigbio/reference/idig_search.md)
directly is recommened.

iDigBio records are retrieved from GBIF with
[`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html),
restricted to the iDigBio network (networkKey
`68e8e67a-43e6-44a3-8817-dc0e6b70f973`). Queries keep the iDigBio nested
list format and are translated to GBIF search parameters:


    rq <- list("scientificname" = list("type" = "exists"),
               "family" = "asteraceae")

- Taxon fields (`kingdom`, `phylum`, `class`, `order`, `family`,
  `genus`, `scientificname`, and `genus` + `specificepithet`) become a
  GBIF `scientificName` search, which includes child taxa and synonyms.
  Only the most specific taxon is used.

- `country` accepts country names or ISO codes; it is sent to GBIF as a
  2-letter code.

- A vector of values is an OR search, as in iDigBio.

- Supported query types: `exists`/`missing` on `geopoint`,
  `geo_bounding_box`, `geo_distance`, `range` (dates and numbers) and
  `fulltext`.

- Raw fields such as `"data.dwc:year"` are searched with the matching
  GBIF parameter when one exists, otherwise with a full-text search
  (with a warning).

- Unsupported fields or query types stop with an error rather than
  silently returning different results.

See
[`idig_meta_fields`](https://idigbio.github.io/ridigbio/reference/idig_meta_fields.md)
for the supported fields.

Returned `"data.dwc:<term>"` fields hold the value of that Darwin Core
term in GBIF's search results, which for most terms is GBIF's
interpreted value rather than the verbatim value the provider sent. Use
[`idig_view_records`](https://idigbio.github.io/ridigbio/reference/idig_view_records.md)
to see a record's verbatim data. `flags` holds GBIF issue names (e.g.
"coordinate_rounded"); a few iDigBio flags such as "rev_geocode_flip"
can still be searched and are matched to the equivalent GBIF issue.

Identifiers come from GBIF: `uuid` is the GBIF occurrence key and
`recordset` is the GBIF dataset key. iDigBio UUIDs cannot be used.

All matching results are returned up to the max_items cap (default
100,000), which is also the most GBIF will page through. For larger
requests use
[`rgbif::occ_download()`](https://docs.ropensci.org/rgbif/reference/occ_download.html)
with the iDigBio networkKey. Use
[`idig_count_records`](https://idigbio.github.io/ridigbio/reference/idig_count_records.md)
to find out how many records a query will return; it is fast.

Limit and offset are availible if manual paging of results is needed
though the max_items cap still applies. The item count comes from the
results header not the count of actual records in the limit/offset
window.

Return is a data.frame containing the requested fields (or the default
fields). Attribution (one entry per GBIF dataset) and the total item
count are attached to the data.frame's attributes. (I.e.
`attributes(df)`)

## Author

Matthew Collins

## Examples

``` r
if (FALSE) { # \dontrun{
# Simple example of retriving records in a genus:
idig_search_records(rq=list(genus="acer"), limit=10)

# This complex query shows that booleans passed to the API are represented
# as strings in R, fields used in the query don't have to be returned, and
# the syntax for accessing raw data fields:
idig_search_records(rq=list("hasImage"="true", genus="acer"),
            fields=c("uuid", "data.dwc:verbatimLatitude"), limit=100)

# Full-text search, returning a raw Darwin Core field:
idig_search_records(rq=list(genus="acer",
                            "data.dwc:dynamicProperties"="parasite"),
            fields=c("uuid", "data.dwc:dynamicProperties"), limit=100)

# Retriving a data.frame for use with MaxEnt. Notice geopoint is expanded
# to two columns in the data.frame: gepoint.lat and geopoint.lon:
df <- idig_search_records(rq=list(genus="acer", geopoint=list(type="exists")),
          fields=c("uuid", "geopoint"), limit=10)
write.csv(df[c("uuid", "geopoint.lon", "geopoint.lat")],
          file="acer_occurrences.csv", row.names=FALSE)

} # }
```
