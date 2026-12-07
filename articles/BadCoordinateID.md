# Identification of Suspicious Coordinates

Code here written by [Erica
Krimmel](https://orcid.org/0000-0003-3192-0080), and updated for GBIF.
Code here is modified from
[original](https://github.com/ekrimmel/idigbio-api-dq-geo) given in a
presentation at the 2019 ADBC Summit in Gainesville, FL.

## General Overview

Here we explore a situation where **geographic coordinate data** from
the provider was modified by the aggregator, GBIF, during its data
quality processing. GBIF records each change as an “issue”, which
ridigbio returns in the `flags` field.

In this demo we will cover how to:

1.  Write a query to search for specimens using `idig_search_records`
2.  Identify and map suspicious coordinates

## Load Packages.

``` r

# Load core libraries; install these packages if you have not already
library(ridigbio)
library(tidyverse)

# Load library for making nice HTML output
library(kableExtra)

# Load libraries for visualizing geographic data
library(leaflet)

library(cowplot)
```

## Write a query to search for specimen records

First, let’s find the specimen records with the data quality issues we
are interested in. Do this using the `idig_search_records` function from
the `ridigbio` package. You can learn more about this function from the
[ridigbio
documentation](https://cran.r-project.org/package=ridigbio/ridigbio.pdf).
In this example, we search for specimens from the Natural History Museum
of Los Angeles (LACM) whose coordinates GBIF corrected by negating the
latitude or longitude, or by swapping them.

``` r

# Edit the fields (e.g. `flags`) and values (e.g. "presumed_negated_latitude")
# in `rq_coords` to adjust your query and the fields (e.g. `uuid`) in `fields`
# to adjust the columns returned in your results
df_flagCoord <- idig_search_records(rq = rq_coords,
                    fields = c("uuid",
                               "institutioncode",
                               "collectioncode",
                               "country",
                               "stateprovince",
                               "locality",
                               "geopoint",
                               "flags"),
                    limit = 1000) %>%
  # Rename fields to more easily reflect that these are the aggregator's values
  rename(aggregator_lon = geopoint.lon,
         aggregator_lat = geopoint.lat,
         aggregator_country = country,
         aggregator_stateprovince = stateprovince,
         aggregator_locality = locality)
```

Here is what our query result data looks like:

| uuid | institutioncode | collectioncode | aggregator_country | aggregator_stateprovince | aggregator_locality | aggregator_lon | aggregator_lat | flags |
|:---|:---|:---|:---|:---|:---|---:|---:|:---|
| 4849682433 | lacm | herps | united states | california | autry museum of the american west, entry plaza (found dead), griffith park | -118.28 | 34.150 | continent_derived_from_coordinates, presumed_negated_longitude |
| 4016058364 | lacm | birds | united states | california | carrizo rd, santa rosa mt vic | -116.43 | 33.610 | presumed_negated_longitude |
| 4016053326 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 4849682622 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184489339 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184490339 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184491352 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184480373 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184484386 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184489373 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184476366 | lacm | birds | united states | arizona | catalina foothills; e manzanita ridge pl at n campbell ave, north tucson | -110.83 | 32.330 | presumed_negated_longitude |
| 5184490347 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184491307 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 4464806409 | lacm | birds | united states | california | pinyon crest, santa rosa mt vic | -116.44 | 33.610 | presumed_negated_longitude |
| 5184488388 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184483315 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184485306 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184479382 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184480327 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184490376 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 2540702068 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184478369 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184478358 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 5184491326 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 2540702272 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 2540702478 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 2540702771 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 2540702236 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 2540702577 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 2540702435 | lacm | birds | united states | arizona | 2900 block e manzanita ridge pl, north tucson | -110.93 | 32.330 | presumed_negated_longitude |
| 4016052347 | lacm | herps | united states | california | 4.3 mi. (by old hwy 80) east jacumba. | -116.12 | 32.620 | continent_derived_from_coordinates, presumed_negated_longitude |
| 5184475309 | lacm | herps | united states | california | san gabriel mts. glendora, in toilet at wilderness cabin in big dalton canyon. | -117.68 | 34.160 | continent_derived_from_coordinates, presumed_negated_longitude |
| 1054737013 | lacm | fish | ecuador | NA | galapagos rift zone, hydrothermal vent (mussel bed) | -86.15 | -0.800 | presumed_negated_latitude |
| 1054775651 | lacm | fish | ecuador | NA | NA | -78.92 | -1.820 | continent_derived_from_coordinates, presumed_negated_latitude |
| 2594429134 | lacm | malacology | brazil | para state | off the coast of | -42.75 | -1.925 | geodetic_datum_assumed_wgs84, presumed_negated_latitude |
| 1054627271 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054631562 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054652906 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054655144 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054655210 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054657827 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054668809 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude, taxon_match_higherrank |
| 1054678879 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054683617 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054685016 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054691937 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054694298 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054716608 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054729344 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |
| 1054750175 | lacm | fish | new zealand | NA | east of new zealand | 170.05 | -46.670 | presumed_negated_longitude |

## Visualize suspicious coordinates

One example of a geographic coordinate data quality issue would be that
the latitude/longitude has a reversed sign, e.g. the data provider gave
the value *latitude* = “7.1789” but meant *latitude* = “-7.1789.” In the
map below we can see a few examples of specimen records where this is
the case. GBIF has corrected these coordinates and recorded the issue
“presumed_negated_latitude” or “presumed_negated_longitude”. To see what
the provider originally sent, we get the verbatim version of a few
records.

``` r

# Pick up to 5 records whose latitude or longitude sign was corrected
examples <- df_flagCoord %>%
  filter(map_lgl(flags, ~ any(grepl("presumed_negated", .x)))) %>%
  head(5)

# The provider's original coordinates come from each record's verbatim version
provider <- rgbif::occ_get_verbatim(
  key = as.numeric(examples$uuid),
  fields = c("key", "decimalLatitude", "decimalLongitude")) %>%
  transmute(uuid = as.character(key),
            provider_lat = as.numeric(decimalLatitude),
            provider_lon = as.numeric(decimalLongitude))

# One row per record and source, ready to map
df_coords <- examples %>%
  select(uuid, aggregator_lat, aggregator_lon) %>%
  left_join(provider, by = "uuid") %>%
  pivot_longer(-uuid,
               names_to = c("type", ".value"),
               names_pattern = "(provider|aggregator)_(lat|lon)") %>%
  arrange(uuid, type)

# Create map displaying the provider's and GBIF's coordinates
pal <- leaflet::colorFactor(palette = c("#d7191c", "#fdae61", "#ffffbf", "#abdda4", "#2b83ba"),
                   domain = df_coords$uuid)

map <- df_coords %>%
  mutate(popup = str_c(type, " = ", lat, ", ", lon, sep = "")) %>%
  leaflet() %>%
  addTiles() %>%
  addCircleMarkers(
    lng = ~lon,
    lat = ~lat,
    radius = 10,
    weight = 1,
    color = ~pal(uuid),
    stroke = FALSE,
    fillOpacity = 100,
    popup = ~popup) %>%
    addLegend("bottomright", pal = pal, values = ~uuid,
    title = "Specimen Records",
    opacity = 1)
```

We can visualize this data on a map to better understand what the data
quality issue is telling us. In the map below each record appears twice,
in the same color: once where the provider’s coordinates fall, and once
where GBIF’s corrected coordinates fall. Click a point to see which is
which.

## Summarize and explore data

Searching an aggregator gives an institution a means to examine data
quality issues across collections, which sometimes is not possible
internally when data in different collections are managed in different
databases.

``` r

# Summarize flagged records by collection type
spmByColl <- df_flagCoord %>%
  group_by(collectioncode) %>%
  tally()

# Generate graph to display counts of flagged records by collection within the
# institution
graph_spmByColl <- ggplot(spmByColl,
                          aes(x = reorder(collectioncode, -n),
                              y = n,
                              fill = collectioncode)) +
  geom_col() +
  theme(panel.background = element_blank(),
        legend.title = element_blank(),
        axis.title.x = element_text(face = "bold"),
        axis.text.y = element_blank(),
        axis.ticks.y = element_blank(),
        axis.title.y = element_text(face = "bold"),
        plot.title = element_text(size = 12, face = "bold")) +
  labs(x = "collection",
       y = "# of specimen records",
       title = "LACM records with corrected coordinates, by collection") +
  geom_text(aes(label = n, vjust = -0.5))

# Get count of total records published by the institution using function
# `idig_count_records`
totalInstSpm <- idig_count_records(rq = list(institutioncode = "lacm"))

# Calculate flagged records as percent of total records
percentFlagged <- sum(spmByColl$n)/totalInstSpm*100
```

For example, we can ask how many specimen records from which collections
at LACM had their coordinates corrected. *As an aside, although this
graph highlights the number of specimen records with data quality
issues, these represent only:*

``` r

paste0(round(percentFlagged, 2), "%")
```

    ## [1] "0%"

*of the total specimen records published by LACM.*

![](plot.png)

We can also explore what *other* data quality issues these specimen
records have.

``` r

# Count the other issues found on the same records
df_flagAssoc <- df_flagCoord %>%
  select(uuid, flags) %>%
  unnest(flags) %>%
  group_by(flags) %>%
  tally() %>%
  mutate("category" = case_when(
    str_detect(flags, "coordinate|country|geodetic|continent|footprint|depth|elevation")
      ~ "geography",
    str_detect(flags, "taxon|name")
      ~ "taxonomy",
    TRUE ~ "other")) %>%
  mutate("percent" = n/(nrow(df_flagCoord))*100) %>%
  arrange(category, desc(n))

# Visualize associated data quality issues
graph_flagAssoc <- ggplot(df_flagAssoc, aes(x = reorder(flags, -percent), y = percent, fill = category)) +
  geom_col() +
  theme(axis.title.x = element_text(face = "bold"),
        axis.text.x = element_text(angle = 75, hjust = 1),
        axis.ticks.y = element_blank(),
        axis.title.y = element_text(face = "bold"),
        plot.title = element_text(size = 12, face = "bold")
        ) +
  labs(x = "GBIF data quality issue",
       y = "% specimen records",
       title = "LACM records with corrected coordinates also have...",
       fill = "issue category")
```

![](plot2.png)
