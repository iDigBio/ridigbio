# Fields in ridigbio

There are many fields that can be obtained for specimen and media
records. This tutorial is meant to aid in identifying these fields.

## General Overview

In this demo we will cover how to:

1.  Identifying both raw and indexed record fields with
    [`idig_meta_fields()`](https://idigbio.github.io/ridigbio/reference/idig_meta_fields.md)
2.  Downloading fields of interest with
    [`idig_search_records()`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
3.  Identifying both raw and indexed media record fields with
    [`idig_meta_fields()`](https://idigbio.github.io/ridigbio/reference/idig_meta_fields.md)
4.  Downloading fields of interest with
    [`idig_search_media()`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md)

## Specimen Record Fields

Raw fields are Darwin Core terms as they are published to GBIF. To list
the common raw fields, you can run the following:

``` r

rfall <- fields_to_df(idig_meta_fields(type = "records", subset = "raw"))
nrow(rfall)
```

    ## [1] 72

``` r

head(rfall)
```

    ##     type           fieldName
    ## 1 string    dwc:occurrenceID
    ## 2 string   dwc:catalogNumber
    ## 3 string    dwc:recordNumber
    ## 4 string     dwc:fieldNumber
    ## 5 string dwc:institutionCode
    ## 6 string  dwc:collectionCode

Indexed fields use the iDigBio field names (all lowercase). Their values
come from GBIF’s interpreted record, and some have been standardized,
for example `country` is matched to a standard country name. To list the
indexed fields, you can run the following:

``` r

rfalli <- fields_to_df(idig_meta_fields(type = "records", subset = "indexed"))
nrow(rfalli)
```

    ## [1] 49

``` r

head(rfalli)
```

    ##     type       fieldName
    ## 1 string            uuid
    ## 2 string    occurrenceid
    ## 3 string   catalognumber
    ## 4 string    recordnumber
    ## 5 string     fieldnumber
    ## 6 string institutioncode

Note, these fields lists are different.

``` r

setequal(rfall$fieldName, rfalli$fieldName)
```

    ## [1] FALSE

However, they contain similar information. For example, the scientific
name can be found in both the raw and indexed fields.

``` r

rfall[rfall$fieldName == "dwc:scientificName", ]
```

    ##      type          fieldName
    ## 46 string dwc:scientificName

``` r

rfalli[rfalli$fieldName == "scientificname", ]
```

    ##      type      fieldName
    ## 18 string scientificname

### Retain records with these fields

To obtain records with these fields with the
[`idig_search_records()`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
function, list them in the `fields` argument. Raw fields are requested
with the prefix “data.”, for example “data.dwc:scientificName”.

``` r

out <- idig_search_records(rq = list(scientificname = "Galax urceolata"),
                           fields = paste0("data.", rfall$fieldName),
                           limit = 100)
dim(out)
```

    ## [1] 100  72

## Media Record Fields

To identify the raw fields available for media records, you can run the
following:

``` r

mfall <- fields_to_df(idig_meta_fields(type = "media", subset = "raw"))
nrow(mfall)
```

    ## [1] 10

``` r

mfall
```

    ##      type            fieldName
    ## 1  string         ac:accessURI
    ## 2  string       dcterms:format
    ## 3  string         dcterms:type
    ## 4  string        dcterms:title
    ## 5  string  dcterms:description
    ## 6  string      dcterms:creator
    ## 7  string dcterms:rightsHolder
    ## 8  string      dcterms:license
    ## 9  string   dcterms:references
    ## 10 string      dcterms:created

Like specimen records, media records also have indexed fields:

``` r

mfalli <- fields_to_df(idig_meta_fields(type = "media", subset = "indexed"))
nrow(mfalli)
```

    ## [1] 9

Note, all media fields are returned by default with the
[`idig_search_media()`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md)
function.

``` r

mfalli$fieldName
```

    ## [1] "uuid"         "accessuri"    "format"       "type"         "mediatype"   
    ## [6] "rights"       "webstatement" "records"      "recordset"

### Retain records with these fields

To obtain records with these fields with the
[`idig_search_media()`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md)
function, you simply list the `fields` argument as equal to these
fields.

``` r

out <- idig_search_media(rq = list(scientificname = "Galax urceolata"),
                         fields = mfalli$fieldName,
                         limit = 20)

out %>%
kable() %>%
kable_styling(bootstrap_options = c("striped", "hover", "condensed"),
                font_size = 12,
                fixed_thead = T) %>%
  scroll_box(width = "100%", height = "400px")
```

| uuid | accessuri | format | type | mediatype | rights | webstatement | records | recordset |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| <https://sernecportal.org/media/sernec/TENN/TENN-V-0258/TENN-V-0258522.jpg> | <https://sernecportal.org/media/sernec/TENN/TENN-V-0258/TENN-V-0258522.jpg> | image/jpeg | StillImage | images | NA | NA | 6503253322 | 1edd3c3f-cfd7-4fd5-bfba-2c67737a17ba |
| <https://cdn.floridamuseum.ufl.edu/Herbarium/e2eb3964-31ca-4d97-8205-dd4744c2a210> | <https://cdn.floridamuseum.ufl.edu/Herbarium/e2eb3964-31ca-4d97-8205-dd4744c2a210> | image/jpeg | StillImage | images | <http://creativecommons.org/licenses/by-nc/4.0/> | <http://creativecommons.org/licenses/by-nc/4.0/> | 6363586305 | b89d52a2-861d-4388-adad-c0da3d55fc78 |
| <https://sernecportal.org/media/sernec/TENN/TENN-V-0257/TENN-V-0257803.jpg> | <https://sernecportal.org/media/sernec/TENN/TENN-V-0257/TENN-V-0257803.jpg> | image/jpeg | StillImage | images | NA | NA | 6503241321 | 1edd3c3f-cfd7-4fd5-bfba-2c67737a17ba |
| <https://biorepo.neonscience.org/media/NEON_TPLC-HV/B00000087/B00000087812.jpg> | <https://biorepo.neonscience.org/media/NEON_TPLC-HV/B00000087/B00000087812.jpg> | image/jpeg | StillImage | images | NA | NA | 5061008413 | 3fed506c-d04f-4cd4-b373-bd602572f39b |
| <https://media01.symbiota.org/media/seinet/sernec/CLEMS/CLEMS0083/CLEMS0083794.jpg> | <https://media01.symbiota.org/media/seinet/sernec/CLEMS/CLEMS0083/CLEMS0083794.jpg> | image/jpeg | StillImage | images | NA | NA | 5102897332 | 0fd9d08c-63c4-4b9a-8d0f-15a6202d88e2 |
| <https://media01.symbiota.org/media/seinet/sernec/ETSU/ETSU028/ETSU028051.jpg> | <https://media01.symbiota.org/media/seinet/sernec/ETSU/ETSU028/ETSU028051.jpg> | image/jpeg | StillImage | images | NA | NA | 5139299964 | 61ae6670-5a7d-414f-84f7-77211ac7ad46 |
| <https://cdn.floridamuseum.ufl.edu/Herbarium/35e99df8-903e-4327-9240-f5535bd5267a> | <https://cdn.floridamuseum.ufl.edu/Herbarium/35e99df8-903e-4327-9240-f5535bd5267a> | image/jpeg | StillImage | images | <http://creativecommons.org/licenses/by-nc/4.0/> | <http://creativecommons.org/licenses/by-nc/4.0/> | 3359673505 | b89d52a2-861d-4388-adad-c0da3d55fc78 |
| <http://sweetgum.nybg.org/images3/3909/051/01393108.jpg> | <http://sweetgum.nybg.org/images3/3909/051/01393108.jpg> | image/jpeg | StillImage | images | <http://creativecommons.org/licenses/by/4.0/> | <http://creativecommons.org/licenses/by/4.0/> | 3411478416 | d415c253-4d61-4459-9d25-4015b9084fb0 |
| <https://collections.nmnh.si.edu/media/?i=17166682&h=2000> | <https://collections.nmnh.si.edu/media/?i=17166682&h=2000> | image/jpeg | StillImage | images | <http://creativecommons.org/publicdomain/zero/1.0/> | <http://creativecommons.org/publicdomain/zero/1.0/> | 4041112435 | 821cc27a-e3bb-4bc5-ac34-89ada245069d |
| <https://media01.symbiota.org/media/seinet/sernec/MUHW/MUHW041/MUHW041984_1710362280_lg.jpg> | <https://media01.symbiota.org/media/seinet/sernec/MUHW/MUHW041/MUHW041984_1710362280_lg.jpg> | image/jpeg | StillImage | images | NA | NA | 4873187473 | a60d41af-6613-4bd2-82e9-c33986cf47ec |
| <https://media01.symbiota.org/media/seinet/sernec/MUHW/202402/MUHW041984_1708207604_lg.jpg> | <https://media01.symbiota.org/media/seinet/sernec/MUHW/202402/MUHW041984_1708207604_lg.jpg> | image/jpeg | StillImage | images | NA | NA | 4873187498 | a60d41af-6613-4bd2-82e9-c33986cf47ec |
| <https://biorepo.neonscience.org/media/NEON_TPLC-HV/B00000027/B00000027281.jpg> | <https://biorepo.neonscience.org/media/NEON_TPLC-HV/B00000027/B00000027281.jpg> | image/jpeg | StillImage | images | NA | NA | 3026501386 | 3fed506c-d04f-4cd4-b373-bd602572f39b |
| <https://media01.symbiota.org/media/seinet/sernec/ETSU/ETSU026/ETSU026918.jpg> | <https://media01.symbiota.org/media/seinet/sernec/ETSU/ETSU026/ETSU026918.jpg> | image/jpeg | StillImage | images | NA | NA | 4855924530 | 61ae6670-5a7d-414f-84f7-77211ac7ad46 |
| <https://media01.symbiota.org/media/seinet/sernec/MUHW/MUHW042/MUHW042168_1712863394_lg.jpg> | <https://media01.symbiota.org/media/seinet/sernec/MUHW/MUHW042/MUHW042168_1712863394_lg.jpg> | image/jpeg | StillImage | images | NA | NA | 4873187409 | a60d41af-6613-4bd2-82e9-c33986cf47ec |
| <https://media01.symbiota.org/media/seinet/sernec/ETSU/ETSU024/ETSU024740.jpg> | <https://media01.symbiota.org/media/seinet/sernec/ETSU/ETSU024/ETSU024740.jpg> | image/jpeg | StillImage | images | NA | NA | 4875629377 | 61ae6670-5a7d-414f-84f7-77211ac7ad46 |
| <https://media01.symbiota.org/media/seinet/sernec/GA/GA261/GA261665.jpg> | <https://media01.symbiota.org/media/seinet/sernec/GA/GA261/GA261665.jpg> | image/jpeg | StillImage | images | NA | NA | 3710016278 | 648e3756-5dff-462b-9323-41e3214d9c3c |
| <https://collections.nmnh.si.edu/media/?i=11111131&h=2000> | <https://collections.nmnh.si.edu/media/?i=11111131&h=2000> | image/jpeg | StillImage | images | <http://creativecommons.org/publicdomain/zero/1.0/> | <http://creativecommons.org/publicdomain/zero/1.0/> | 1319036711 | 821cc27a-e3bb-4bc5-ac34-89ada245069d |
| <https://collections.nmnh.si.edu/media/?i=11111130&h=2000> | <https://collections.nmnh.si.edu/media/?i=11111130&h=2000> | image/jpeg | StillImage | images | <http://creativecommons.org/publicdomain/zero/1.0/> | <http://creativecommons.org/publicdomain/zero/1.0/> | 1319036711 | 821cc27a-e3bb-4bc5-ac34-89ada245069d |
| <https://cdn.floridamuseum.ufl.edu/Herbarium/aee0c697-6df7-4ee8-9ee7-cd3a7fc0b8dd> | <https://cdn.floridamuseum.ufl.edu/Herbarium/aee0c697-6df7-4ee8-9ee7-cd3a7fc0b8dd> | image/jpeg | StillImage | images | <http://creativecommons.org/licenses/by-nc/4.0/> | <http://creativecommons.org/licenses/by-nc/4.0/> | 1899881068 | b89d52a2-861d-4388-adad-c0da3d55fc78 |
| <https://cdn.floridamuseum.ufl.edu/Herbarium/d92bf8de-ce69-4061-b9e7-e78a9ec22738> | <https://cdn.floridamuseum.ufl.edu/Herbarium/d92bf8de-ce69-4061-b9e7-e78a9ec22738> | image/jpeg | StillImage | images | <http://creativecommons.org/licenses/by-nc/4.0/> | <http://creativecommons.org/licenses/by-nc/4.0/> | 1899880322 | b89d52a2-861d-4388-adad-c0da3d55fc78 |
