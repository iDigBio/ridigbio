# Identification of Data Flags

Code here written by [Erica
Krimmel](https://orcid.org/0000-0003-3192-0080), and updated for GBIF.

## General Overview

In this use case we look at how to search for specimen records that have
a specific data quality flag. ridigbio returns GBIF’s data quality
“issues” in the `flags` field, and they can be searched like any other
field.

In this demo we will cover how to:

1.  Write a query to search for specimens using `idig_search_records`
2.  Explore data quality flags

## Load Packages

``` r

# Load core libraries; install these packages if you have not already
library(ridigbio)
library(tidyverse)

# Load library for making nice HTML output
library(kableExtra)
```

## Write a query to search for specimen records

First, let’s find the specimen records with the data quality flag we are
interested in. Do this using the `idig_search_records` function from the
`ridigbio` package. You can learn more about this function from the
[ridigbio
documentation](https://cran.r-project.org/package=ridigbio/ridigbio.pdf).

In this example, we want to search for specimens from the Field Museum
(FMNH) flagged with “presumed_swapped_coordinate”, which means that GBIF
has swapped the values of the latitude and longitude fields in order to
place the coordinate point in the country stated by the record. For
example, a record with the coordinates “-87.646166, 41.89542” that says
it was collected in the United States plots to Antarctica. If the
latitude and longitude are swapped, then the coordinates plot to the
United States, so GBIF assumes that this is what the data provider
meant. (iDigBio called this flag “rev_geocode_flip”, and ridigbio still
accepts that name.)

``` r

# Edit the fields (e.g. `flags` or `institutioncode`) and values (e.g.
# "presumed_swapped_coordinate" or "fmnh") in `rq_flip` to adjust your query
# and the fields (e.g. `uuid`) in `fields` to adjust the columns returned in
# your results
records <- idig_search_records(rq = rq_flip,
                    fields = c("uuid",
                               "occurrenceid",
                               "catalognumber",
                               "institutioncode",
                               "collectioncode",
                               "country",
                               "stateprovince",
                               "locality",
                               "geopoint"),
                    # Keep the number of records low for this demo; each record
                    # needs one more request below to get the provider's values
                    limit = 25)

# The provider's original coordinates come from each record's verbatim version
provider <- rgbif::occ_get_verbatim(
  key = as.numeric(records$uuid),
  fields = c("key", "decimalLatitude", "decimalLongitude")) %>%
  transmute(uuid = as.character(key),
            provider_lat = decimalLatitude,
            provider_lon = decimalLongitude)

records <- records %>%
  left_join(provider, by = "uuid") %>%
  # Rename fields to more easily reflect their provenance (either from the
  # data provider directly or modified by the data aggregator)
  rename(aggregator_lon = geopoint.lon,
         aggregator_lat = geopoint.lat,
         aggregator_country = country,
         aggregator_stateprovince = stateprovince,
         aggregator_locality = locality) %>%
  # Reorder columns for easier viewing
  select(uuid, occurrenceid, catalognumber, institutioncode, collectioncode,
         provider_lat, aggregator_lat, provider_lon, aggregator_lon,
         aggregator_country, aggregator_stateprovince, aggregator_locality)
```

Here is what our query result data looks like:

| uuid | occurrenceid | catalognumber | institutioncode | collectioncode | provider_lat | aggregator_lat | provider_lon | aggregator_lon | aggregator_country | aggregator_stateprovince | aggregator_locality |
|:---|:---|:---|:---|:---|:---|---:|:---|---:|:---|:---|:---|
| 5203224464 | ba29c576-937c-4a6d-b8f9-e5988ca8d3c6 | 243615 | fmnh | mammals | 49.3591 | -18.05700 | -18.057 | 49.35910 | madagascar | toamasina | station forestiere d’ivoloina, near ivoloina conservation training center |
| 2521443640 | 57174d0e-d5c6-4aeb-b408-53947e56e6a0 | 237169 | fmnh | mammals | -87.67913 | 41.96874 | 41.968745 | -87.67913 | united states | illinois | damen and lawrence |
| 2521440621 | 1a9a8dd8-a538-4f53-b2de-912d6a2881da | 237109 | fmnh | mammals | -87.959794 | 42.15142 | 42.151415 | -87.95979 | united states | illinois | 497 middlesex ct. |
| 2521446056 | 88a39b30-d0b3-4049-a0d3-7ed1a526d47b | 237135 | fmnh | mammals | -87.963927 | 44.52909 | 44.529095 | -87.96393 | united states | wisconsin | 1660 e. shore dr. 54302 |
| 2521448373 | b415a689-131b-40e3-8467-a692bae35e48 | 237117 | fmnh | mammals | -88.140531 | 41.79461 | 41.79461 | -88.14053 | united states | illinois | naperville, 1520 maple knoll ct. |
| 2521444105 | 5ded2724-9dbc-4bc5-9a6e-3f4a3d8681fe | 237094 | fmnh | mammals | -88.174751 | 41.76673 | 41.766727 | -88.17475 | united states | illinois | naperville, river and aurora |
| 2521452204 | fb53f50e-6a92-429b-8559-4cde5b706671 | 237116 | fmnh | mammals | -88.056212 | 41.88147 | 41.881469 | -88.05621 | united states | illinois | glen ellyn, 735 cresent blvd. |
| 2521440278 | 1537c55a-9473-43e7-800c-35bbe56a67d9 | 237119 | fmnh | mammals | -87.968099 | 42.27394 | 42.273935 | -87.96810 | united states | illinois | 911 creastfield ave. |
| 2521447089 | 9e1b9c97-c360-4dd7-8d3a-7708a7d2f851 | 237124 | fmnh | mammals | -87.73599 | 41.79169 | 41.79169 | -87.73599 | united states | illinois | chicago, 5555 s. kolmar ave |
| 2521451319 | ec884474-bffc-4d1b-b9f7-594930ec5ccd | 237127 | fmnh | mammals | -88.067012 | 41.87753 | 41.877529 | -88.06701 | united states | illinois | roosevelt & park |
| 2521451490 | ee7b2180-28ea-40e7-8407-86a17cb20c1b | 237168 | fmnh | mammals | -87.670626 | 42.02282 | 42.022825 | -87.67063 | united states | illinois | 1550 w. juneway terrace, 60626 |
| 2521450064 | d42b0919-e641-41d1-969d-ae8e2f02def0 | 237118 | fmnh | mammals | -88.050341 | 41.74697 | 41.746975 | -88.05034 | united states | illinois | woodridge |
| 2521450560 | dd97328f-aa00-48ae-b135-afce78895dba | 237101 | fmnh | mammals | -88.060564 | 41.84333 | 41.843331 | -88.06056 | united states | illinois | glen ellyn, willowbrook nature trail |
| 2521443530 | 545d1a08-2e1d-4e84-84c2-b438ab351166 | 237165 | fmnh | mammals | -87.973949 | 41.75198 | 41.751975 | -87.97395 | united states | illinois | darien |
| 2521449247 | c271f498-15cb-42e0-98af-644d4c11325f | 237115 | fmnh | mammals | -87.835894 | 41.92586 | 41.925864 | -87.83589 | united states | illinois | river grove, 2716 struckman |
| 2521446108 | 87365787-6cff-43d1-99f0-269db67df487 | 237151 | fmnh | mammals | -88.261218 | 41.74877 | 41.748768 | -88.26122 | united states | illinois | 326 meadowview lane, 60502 |
| 2521441677 | 2c9350a6-da34-4bdf-a4f0-ad8f7a33a912 | 237150 | fmnh | mammals | -88.107013 | 41.86614 | 41.86614 | -88.10701 | united states | illinois | wheaton |
| 2521450763 | e070b6f2-5a37-4d33-b0a9-8310781aaa32 | 237149 | fmnh | mammals | -88.011741 | 41.84293 | 41.842926 | -88.01174 | united states | illinois | lombard, 190 oakton dr. |
| 2521444749 | 6b51cdca-3b14-4e9a-9adc-520ad3e9928f | 237092 | fmnh | mammals | -87.821185 | 42.58474 | 42.584742 | -87.82118 | united states | wisconsin | hwy e- east of 94 |
| 2521445893 | 82a6ca4b-61e5-448e-a372-a97bd218ec59 | 237164 | fmnh | mammals | -88.095346 | 41.89114 | 41.89114 | -88.09535 | united states | illinois | community park forest preserve |
| 2521450531 | da2faa42-b40a-41a4-889d-fb04cf995852 | 237089 | fmnh | mammals | -87.92895 | 41.83281 | 41.832808 | -87.92895 | united states | illinois | kimberly and charlatan |
| 2521447142 | 9bdde344-2819-4677-9752-341473d7b379 | 237130 | fmnh | mammals | -88.007844 | 41.88003 | 41.88003 | -88.00784 | united states | illinois | lombard |
| 2521443850 | 593f5ef6-f6bc-46b5-94e6-0a9af5a24d40 | 237087 | fmnh | mammals | -88.109944 | 41.86314 | 41.863136 | -88.10994 | united states | illinois | wheaton, washington and willow |
| 2521447495 | a4d79e20-c9c9-4064-915e-9d9e733e733c | 237128 | fmnh | mammals | -88.058783 | 41.79092 | 41.790922 | -88.05878 | united states | illinois | lisle, 5321 westview, 60532 |
| 2521448621 | bb07c2da-b1ef-42ff-8f49-22456251e568 | 237126 | fmnh | mammals | -88.058356 | 41.87121 | 41.871205 | -88.05836 | united states | illinois | glen ellyn, montclaire and turner |

If a data provider wants to fix these records in a local collection
management system, it might be useful to have them in a CSV format
rather than only in R. Here is how we can save our results as a CSV:

``` r

# Save `records` as a CSV for reintegration into a local collection management
# system
write_csv(records, "records.csv")
```

It is important for you as a data provider or data user to review the
results of the data quality flags and confirm that GBIF’s interpretation
matches your expectations. For example, coordinates representing marine
localities and localities in or near Antarctica are prone to
misinterpretation.
