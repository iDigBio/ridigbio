# Package index

## Specimen records

Obtain, count, summarize, and view iDigBio specimen records (served by
GBIF).

- [`idig_search_records()`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
  : Searching of iDigBio records
- [`idig_count_records()`](https://idigbio.github.io/ridigbio/reference/idig_count_records.md)
  : Count record endpoint
- [`idig_top_records()`](https://idigbio.github.io/ridigbio/reference/idig_top_records.md)
  : Top records endpoint
- [`idig_view_records()`](https://idigbio.github.io/ridigbio/reference/idig_view_records.md)
  : view specimen endpoint

## Media records

Obtain, count, summarize, and view media attached to iDigBio specimen
records.

- [`idig_search_media()`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md)
  : Searching of iDigBio media records
- [`idig_count_media()`](https://idigbio.github.io/ridigbio/reference/idig_count_media.md)
  : Count media endpoint
- [`idig_top_media()`](https://idigbio.github.io/ridigbio/reference/idig_top_media.md)
  : Top media endpoint
- [`idig_view_media()`](https://idigbio.github.io/ridigbio/reference/idig_view_media.md)
  : view media endpoint

## Other Helpful Functions

Search, identify fields, and build attribution tables with these
functions.

- [`idig_search()`](https://idigbio.github.io/ridigbio/reference/idig_search.md)
  : Basic searching of iDigBio records
- [`idig_meta_fields()`](https://idigbio.github.io/ridigbio/reference/idig_meta_fields.md)
  : meta fields endpoint
- [`idig_build_attrib()`](https://idigbio.github.io/ridigbio/reference/idig_build_attrib.md)
  : Attribution dataframe of iDigBio records query

## Internal Functions

Functions that translate queries and results between iDigBio’s format
and GBIF.

- [`gbif_occ_search()`](https://idigbio.github.io/ridigbio/reference/gbif_occ_search.md)
  : Run a search on GBIF limited to the iDigBio network.
- [`rq_to_gbif()`](https://idigbio.github.io/ridigbio/reference/rq_to_gbif.md)
  : Translate an iDigBio record query into rgbif::occ_search()
  parameters.
- [`mq_to_gbif()`](https://idigbio.github.io/ridigbio/reference/mq_to_gbif.md)
  : Translate an iDigBio media query into GBIF parameters and local
  filters.
- [`gbif_records_to_df()`](https://idigbio.github.io/ridigbio/reference/gbif_records_to_df.md)
  : Convert an rgbif occurrence search result to an iDigBio-style
  data.frame.
- [`gbif_media_to_df()`](https://idigbio.github.io/ridigbio/reference/gbif_media_to_df.md)
  : Convert an rgbif occurrence search result to an iDigBio-style media
  table.
- [`build_attribution()`](https://idigbio.github.io/ridigbio/reference/build_attribution.md)
  : Build the attribution list for a set of GBIF records.
- [`ignore_unused_imports()`](https://idigbio.github.io/ridigbio/reference/ignore_unused_imports.md)
  : Stub function for passing import checks
- [`ridigbio`](https://idigbio.github.io/ridigbio/reference/ridigbio.md)
  : Retrieve data from the iDigBio specimen data repository.
