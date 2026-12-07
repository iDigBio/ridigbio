# meta fields endpoint

List of fields in iDigBio.

## Usage

``` r
idig_meta_fields(type = "records", subset = FALSE, ...)
```

## Arguments

- type:

  string type of fields to return, defaults to "records"

- subset:

  set of fields to return, "indexed", "raw", or unset for all

- ...:

  ignored, kept for compatibility

## Value

list of fields of the requested type

## Details

Return a list of media or specimen fields that can be returned and
searched. Indexed fields use the iDigBio field names; each entry gives
the iDigBio type and the GBIF field it comes from. Raw fields are Darwin
Core terms as published to GBIF and are requested as
`"data.dwc:<term>"`.

## Author

Matthew Collins
