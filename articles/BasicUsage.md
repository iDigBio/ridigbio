# Introduction to ridigbio

The ridigbio package gets [iDigBio](https://www.idigbio.org/) specimen
and media records. iDigBio publishes its records to
[GBIF](https://www.gbif.org/), and ridigbio searches them there with the
[rgbif](https://docs.ropensci.org/rgbif/) package, limited to the
[iDigBio
network](https://www.gbif.org/network/68e8e67a-43e6-44a3-8817-dc0e6b70f973).
Results use the same field names as the original iDigBio API.

## General Overview

In this demo we will cover how to:

1.  Install `ridigbio`
2.  Search for records with
    [`idig_search_records()`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
3.  Search for media records with
    [`idig_search_media()`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md)

## Getting Started

First, you must install the ridigbio package. If you are new to R and R
studio, please refer to our QUBES module to get started: Introduction to
R with Biodiversity Data,
[doi:10.25334/84FC-TE88](https://www.doi.org/10.25334/84FC-TE88) .

The lastest version of our R package can be installed via CRAN.

``` r

install.packages("ridigbio")
```

Before downloading any records, you must load the ridigbio package.

``` r

library(ridigbio)
```

## Download Records

To download records, we will use the function
[`idig_search_records()`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md).
Here the `rq`, or record query, indicates we want to download all the
records where the `scientificname` is equal to [*Galax
urceolata*](https://en.wikipedia.org/wiki/Galax).

``` r

galax_records <- idig_search_records(rq = list(scientificname = "Galax urceolata"))
nrow(galax_records)
```

    ## [1] 1362

``` r

colnames(galax_records)
```

    ##  [1] "uuid"               "occurrenceid"       "catalognumber"     
    ##  [4] "family"             "genus"              "scientificname"    
    ##  [7] "country"            "stateprovince"      "geopoint.lon"      
    ## [10] "geopoint.lat"       "data.dwc:eventDate" "data.dwc:year"     
    ## [13] "data.dwc:month"     "data.dwc:day"       "collector"         
    ## [16] "recordset"

When fields are not specified, default columns include the following:

| Column | Description |
|----|----|
| uuid | GBIF occurrence key; the record is at www.gbif.org/occurrence/ followed by the key |
| occurrenceid | identifier for the occurrence, <https://rs.tdwg.org/dwc/terms/occurrenceID> |
| catalognumber | identifier for the record within the collection, <https://rs.tdwg.org/dwc/terms/catalogNumber> |
| family | scientific name of the family, <https://rs.tdwg.org/dwc/terms/family> |
| genus | scientific name of the genus, <https://rs.tdwg.org/dwc/terms/genus> |
| scientificname | scientific name without authorship, <https://rs.tdwg.org/dwc/terms/scientificName> |
| country | country, <https://rs.tdwg.org/dwc/terms/country> |
| stateprovince | name of the next smaller administrative region than country, <https://rs.tdwg.org/dwc/terms/stateProvince> |
| geopoint.lon | equivalent to decimalLongitude, <https://rs.tdwg.org/dwc/terms/decimalLongitude> |
| geopoint.lat | equivalent to decimalLatitude, <https://rs.tdwg.org/dwc/terms/decimalLatitude> |
| data.dwc:eventDate | equivalent to eventDate, <https://dwc.tdwg.org/list/#dwc_eventDate> |
| data.dwc:year | year of collection event, <https://dwc.tdwg.org/list/#dwc_year> |
| data.dwc:month | month of collection event, <https://dwc.tdwg.org/list/#dwc_month> |
| data.dwc:day | day of collection event |
| collector | equivalent to recordedBy, <https://rs.tdwg.org/dwc/terms/recordedBy> |
| recordset | GBIF dataset key of the collection the record belongs to |

### More ways to search

In addition to `scientificname`, record query may be based on many other
fields. For example, you can search for all members of the `family`
[Diapensiaceae](https://en.wikipedia.org/wiki/Diapensiaceae):

``` r

diapensiaceae_records <- idig_search_records(rq = list(family = "Diapensiaceae"), limit = 1000)
```

**What if you want to read in all the points for a family within an
extent?**

**Hint**: Use the [GBIF occurrence
search](https://www.gbif.org/occurrence/search) map to find the bounding
box for your region of interest.

The bounding box delimits the geographic extent.

``` r

rq_input <- list("scientificname" = list("type" = "exists"),
                 "family" = "Diapensiaceae",
                 geopoint = list(
                   type = "geo_bounding_box",
                   top_left = list(lon = -98.16, lat = 48.92),
                   bottom_right = list(lon = -64.02, lat = 23.06)
                   )
                 )
```

Search using the input you just made

``` r

diapensiaceae_records_USA <- idig_search_records(rq_input, limit = 1000)
```

## Download Media Records

To download media records, we will use the function
[`idig_search_media()`](https://idigbio.github.io/ridigbio/reference/idig_search_media.md).
Here the `rq`, or record query, indicates we want the media of all the
records where the `scientificname` is equal to [*Galax
urceolata*](https://en.wikipedia.org/wiki/Galax).

``` r

galax_media <- idig_search_media(rq = list(scientificname = "Galax urceolata"))
```

``` r

colnames(galax_media)
```

    ##  [1] "uuid"                      "accessuri"                
    ##  [3] "format"                    "type"                     
    ##  [5] "mediatype"                 "rights"                   
    ##  [7] "webstatement"              "records"                  
    ##  [9] "recordset"                 "data.ac:accessURI"        
    ## [11] "data.dcterms:format"       "data.dcterms:type"        
    ## [13] "data.dcterms:title"        "data.dcterms:description" 
    ## [15] "data.dcterms:creator"      "data.dcterms:rightsHolder"
    ## [17] "data.dcterms:license"      "data.dcterms:references"  
    ## [19] "data.dcterms:created"

When fields are not specified, the following columns are returned (one
row per media file):

| Column | Description |
|----|----|
| uuid | URL of the media file (GBIF has no separate media identifier) |
| accessuri | URL of the media file, <https://ac.tdwg.org/termlist/#ac_accessURI> |
| format | media format, <https://purl.org/dc/terms/format> |
| type | media type: StillImage, Sound or MovingImage, <https://purl.org/dc/terms/type> |
| mediatype | images, sounds or video |
| rights | media license, <https://purl.org/dc/terms/rights> |
| webstatement | media license |
| records | GBIF occurrence key of the specimen record. Use this field to connect Record downloads with Media downloads |
| recordset | GBIF dataset key of the collection |
| data.ac:accessURI, data.dcterms:\* | the media fields as published to GBIF |

### More ways to search

The media search above returned 577 media files of all kinds. To only
obtain images, set `mq`, or media query, as follows:

``` r

galax_media2 <- idig_search_media(rq = list(scientificname = "Galax urceolata"),
                                  mq = list(mediatype = "images"))
```

Now we have 577 images!
