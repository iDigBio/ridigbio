# Changelog

## ridigbio 0.5.0

#### Breaking changes

- ridigbio now gets its data from GBIF through the rgbif package instead
  of the iDigBio search API. Searches are limited to the iDigBio network
  on GBIF (networkKey `68e8e67a-43e6-44a3-8817-dc0e6b70f973`). Function
  names, arguments and the iDigBio field names in results are unchanged.
- `uuid` is now the GBIF occurrence key and `recordset` the GBIF dataset
  key. iDigBio UUIDs cannot be searched or viewed.
- Queries (`rq`) are translated to GBIF search parameters. Taxon fields
  become a GBIF `scientificName` search (child taxa and synonyms
  included; only the most specific taxon is used), countries are sent as
  ISO codes, and vectors are OR searches. Fields and query types GBIF
  cannot search, such as `county` or `prefix`, stop with an error
  instead of returning different results.
- `sort` is applied to the retrieved records, since GBIF has no sorting.
- Media come from the media attached to each GBIF occurrence: `uuid` is
  the media URL, media counts are counts of records with media, and
  [`idig_view_media()`](https://idigbio.github.io/ridigbio/reference/idig_view_media.md)
  takes the occurrence key of a specimen.
- [`idig_top_records()`](https://idigbio.github.io/ridigbio/reference/idig_top_records.md)
  uses GBIF facets; taxon summaries use the GBIF Backbone.
- Data-quality fields that only iDigBio calculated (e.g. `dqs`) are no
  longer available; `flags` holds GBIF issue codes.
- `flags`, `recordids` and `mediarecords` are lists of character
  vectors, as in the iDigBio API; media `records` is a plain column of
  occurrence keys.
- Attribution now includes each dataset’s contacts, and dataset details
  for the whole iDigBio network are fetched in one request and cached.
  `options(ridigbio.attribution = FALSE)` skips them.
- The vignettes were rewritten for GBIF. Comparisons of provider and
  aggregator values use each record’s verbatim version from
  [`rgbif::occ_get_verbatim()`](https://docs.ropensci.org/rgbif/reference/occ_get.html).
- The internal HTTP helpers (`idig_GET()`, `idig_POST()`, `idig_url()`,
  …) were removed. httr and jsonlite are no longer dependencies.

## ridigbio 0.4.1

CRAN release: 2024-10-01

#### Fixes

- Styling Fixes and Meta Fields fixes and tests

## ridigbio 0.4.0

CRAN release: 2024-09-03

#### Enhancements

- Offline build capability added

## ridigbio 0.3.9

CRAN release: 2024-08-20

#### Documentation

- Pkgdown site created!

## ridigbio 0.3.8

CRAN release: 2024-01-31

#### NEW FEATURES

- Default fields returned to users have been updated to return
  research-grade fields. Previously, we returned the datecollected field
  by default, which we do not recommend to be used in scientific
  research.
- What is datecollected? This is a field created during the data
  ingestion process. When a data provider does not provide a full date
  in the Darwin Core eventDate field, this complete value or the missing
  parts (i.e., month and/or day) are randomly generated and thus may
  lack any real meaning. The generated dates are difficult to detect, as
  they are randomly distributed. We are currently working to modify our
  ingestion pipeline to avoid randomly generating dates. However, dates
  remain an issue across biodiversity aggregators and the solution is
  not clear (see GBIF for example).
- To prevent user misuse of this term, we will no longer be providing
  the datecollected field by default and will instead be returning the
  following fields: c(“data.dwc:eventDate”, “data.dwc:year”,
  “data.dwc:month”, “data.dwc:day”).
- Please be advised that these fields are not in date format. Instead,
  all dates will be text strings. There are many ways to convert these
  to dates, for example, see gatoRs remove_duplicate function or
  ridigbio proposed solution here.

#### Documentation

- Additional function documentation has been added to streamline data
  use.
