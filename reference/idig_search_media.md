# Searching of iDigBio media records

Function to query iDigBio media records (served through GBIF)

## Usage

``` r
idig_search_media(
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

- mq:

  iDigBio media query in nested list format

- rq:

  iDigBio record query in nested list format

- fields:

  vector of fields that will be contained in the data.frame, defaults to
  "all" which is all media fields

- max_items:

  maximum number of results allowed to be retrieved (fail -safe)

- limit:

  maximum number of results returned

- offset:

  number of results to skip before returning results

- sort:

  vector of fields to sort the returned data.frame by

- ...:

  additional parameters passed to
  [`rgbif::occ_search()`](https://docs.ropensci.org/rgbif/reference/occ_search.html)

## Value

A data frame with fields requested or the following default fields:

- uuid: the media URL (GBIF has no separate media identifier).

- [accessuri](https://ac.tdwg.org/termlist/#ac_accessURI)

- [format](https://purl.org/dc/terms/format)

- [type](https://purl.org/dc/terms/type): StillImage, Sound or
  MovingImage.

- mediatype: images, sounds or video.

- [rights](https://purl.org/dc/terms/rights)

- webstatement: media license.

- records: GBIF occurrence key of the associated record; matches the
  uuid column of
  [`idig_search_records`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md).

- recordset: GBIF dataset key.

- data.ac:accessURI, data.dcterms:format, data.dcterms:type,
  data.dcterms:title, data.dcterms:description, data.dcterms:creator,
  data.dcterms:rightsHolder, data.dcterms:license,
  data.dcterms:references, data.dcterms:created: the media fields as
  published to GBIF.

## Details

Also see
[`idig_search_records`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
for the full examples of all the parameters related to searching
iDigBio.

Wraps
[`idig_search`](https://idigbio.github.io/ridigbio/reference/idig_search.md)
to provide defaults specific to searching media records. Record queries
and media queries objects are allowed (rq and mq parameters) and media
records returned will match the requirements of both.

GBIF stores media as part of each occurrence, so this function searches
iDigBio occurrences on GBIF that have media and returns one row per
media item. Supported `mq` fields are `mediatype` ("images", "sounds",
"video"), `records` (GBIF occurrence keys), `recordset` (GBIF dataset
keys), and `format`, `uuid`, `accessuri`, `rights` and `webstatement`,
which are matched after download. `limit`, `offset` and `max_items`
count occurrences, and the `itemCount` attribute is the number of
matching occurrences with media.

This function defaults to returning all media fields.

## Author

Matthew Collins

## Examples

``` r
if (FALSE) { # \dontrun{
# Searching for media using a query on related specimen information - first
# 10 media records with image URIs related to a specimen in the genus Acer:
df <- idig_search_media(rq=list(genus="acer"),
                        mq=list(mediatype="images"),
                        fields=c("uuid","data.ac:accessURI"), limit=10)
} # }
```
