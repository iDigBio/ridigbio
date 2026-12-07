# Record API Demo

Code here written by [Erica
Krimmel](https://orcid.org/0000-0003-3192-0080) for a workshop at the
2020 Digital Data conference, and updated for GBIF.

## General Overview

iDigBio’s specimen records are published to
[GBIF](https://www.gbif.org/), and
[ridigbio](https://cran.r-project.org/package=ridigbio) searches them
there, limited to the iDigBio network. If you already use, or are
considering using, R for data exploration or analysis, it makes sense to
bring data into R directly through an API. In this demo we will cover a
brief overview of fundamental functions in the ridigbio package that you
can use to make your research pipeline more reproducible.

In this demo we will cover how to:

1.  Write a query to search for specimens using `idig_search_records`
2.  Quickly get a count of how many specimens match a query using
    `idig_count_records`
3.  Discover the most frequent values for a field using
    `idig_top_records`

## Load Packages

``` r

# Load core libraries; install these packages if you have not already
library(ridigbio)
library(tidyverse)

# Load library for making nice HTML output
library(kableExtra)
```

## Write a query to search for specimens using `idig_search_records`

``` r

# Let's start with a simple search introducing the primary arguments for the
# function `idig_search_records`
records_1A <- idig_search_records(
  # `rq` is where you adjust your record query
  rq = list(genus = "shortia"),
  # `fields` is where you adjust what fields you want returned
  fields = c("uuid",
             "family",
             "genus",
             "specificepithet",
             "scientificname",
             "stateprovince"),
  # `limit` is where you can set a limit on the number of records to return in
  # order to speed up your query; max is 100000
  limit = 10,
  # `sort` sorts the returned records by these fields; GBIF cannot sort, so
  # ridigbio sorts the 10 downloaded records and warns you about it
  sort = c("stateprovince",
           "scientificname"))

# Display the data frame we just created above in a nice pretty table for HTML
knitr::kable(records_1A) %>%
    kable_styling(bootstrap_options =
                         c("striped", "hover", "condensed", "responsive")) %>%
  scroll_box(height = "300px")
```

``` r

# Now let's repeat the same search but remove all arguments other than `rq` to
# see what the defaults for the other arguments look like
records_1B <- idig_search_records(
  rq = list(genus = "shortia"))

# Display the data frame we just created above in a nice pretty table for HTML
knitr::kable(records_1B) %>%
    kable_styling(bootstrap_options =
                         c("striped", "hover", "condensed", "responsive")) %>%
  scroll_box(height = "300px")
```

``` r

# In the example above, we are only using one parameter in `rq` to define our
# query, but now let's search by multiple parameters
records_2A <- idig_search_records(
  rq = list(basisofrecord = "fossilspecimen",
            # Use `type = "exists"` to search for rows where there is a value
            # present in this field; the inverse of this is `type = "missing"`
            geopoint = list(type = "exists")),
  limit = 10)

# Display the data frame we just created above in a nice pretty table for HTML
knitr::kable(records_2A) %>%
    kable_styling(bootstrap_options =
                         c("striped", "hover", "condensed", "responsive")) %>%
  scroll_box(height = "300px")
```

``` r

# What if we wanted to see more fields than the default provides? Using the same
# search as above, we can retrieve all indexed fields with `fields = "all"`
records_2B <- idig_search_records(
  rq = list(basisofrecord = "fossilspecimen",
          geopoint = list(type = "exists")),
  fields = "all",
  limit = 10)

# Display the data frame we just created above in a nice pretty table for HTML
knitr::kable(records_2B) %>%
    kable_styling(bootstrap_options =
                         c("striped", "hover", "condensed", "responsive")) %>%
  scroll_box(height = "300px")
```

``` r

# Any Darwin Core term that GBIF returns can also be requested by name. These
# fields are prefaced by "data.dwc:" and use camelCase in their naming
# convention (vs. lowercase for the indexed fields)
records_2C <- idig_search_records(
  rq = list(basisofrecord = "fossilspecimen",
          geopoint = list(type = "exists")),
  # Here is where we are explicitly asking for specific fields
  fields = c("uuid",
             "recordset",
             "institutioncode",
             "country",
             "countrycode",
             "stateprovince",
             "locality",
             "geopoint",
             "data.dwc:formation",
             "data.dwc:earliestPeriodOrLowestSystem",
             "data.dwc:coordinateUncertaintyInMeters"),
  limit = 10)

# Display the data frame we just created above in a nice pretty table for HTML
knitr::kable(records_2C) %>%
    kable_styling(bootstrap_options =
                         c("striped", "hover", "condensed", "responsive")) %>%
  scroll_box(height = "300px")
```

``` r

# GBIF interprets the data it receives (often to standardize or correct
# values) and records what it changed as "issues", which ridigbio returns in
# the `flags` field. Here we search for records where GBIF decided the
# latitude had the wrong sign, then compare GBIF's coordinates with the
# provider's original (verbatim) values
records_3A <- idig_search_records(
  rq = list(flags = "presumed_negated_latitude"),
  fields = c("uuid",
             "institutioncode",
             "country",
             "stateprovince",
             "locality",
             "geopoint"),
  limit = 10)

# The provider's original values come from each record's verbatim version
provider <- rgbif::occ_get_verbatim(
  key = as.numeric(records_3A$uuid),
  fields = c("key", "decimalLatitude", "decimalLongitude")) %>%
  transmute(uuid = as.character(key),
            provider_decimalLatitude = decimalLatitude,
            provider_decimalLongitude = decimalLongitude)

# Let's format our results to be more readable by renaming and reordering columns
records_3A <- records_3A %>%
  left_join(provider, by = "uuid") %>%
  select(uuid,
         gbif_decimalLatitude = geopoint.lat,
         provider_decimalLatitude,
         gbif_decimalLongitude = geopoint.lon,
         provider_decimalLongitude,
         everything())

# Display the data frame we just created above in a nice pretty table for HTML
knitr::kable(records_3A) %>%
    kable_styling(bootstrap_options =
                         c("striped", "hover", "condensed", "responsive")) %>%
  scroll_box(height = "300px")
```

## Quickly get a count of how many specimens match a query using `idig_count_records`

Sometimes the number of records matching a query is more important to
your purposes than the records themselves, for instance if you are
trying to calculate how many fossil specimens have geographic coordinate
data. You can use the same query format for `idig_count_records` as you
can for `idig_search_records` to answer the question “How many records
will this query return?” more quickly. This function is also useful when
you suspect that your query might return more than 100,000 records,
which is the limit for any single `idig_search_records` call (use
[`rgbif::occ_download()`](https://docs.ropensci.org/rgbif/reference/occ_download.html)
for more).

``` r

# Let's test out a search using parameters we know would retrieve many records
count_1A <- idig_count_records(
  rq = list(basisofrecord = "fossilspecimen",
          geopoint = list(type = "exists")))

# We can reformat our result to be more readable
count_1A <- format(count_1A, big.mark = ",")

# This number shows how many iDigBio records have a value of "fossilspecimen"
# as well as geographic coordinate data
count_1A
```

## Discover the most frequent values for a field using `idig_top_records`

If you are having trouble understanding what kind of information lives
in a particular field, it may be useful to look at some of the most
common values that exist in that field. The `idig_top_records` function
can show you this. Again, this function uses the same basic `rq`
argument to define the query.

``` r

# Let's go back to our first simple search and see what the top values are for
# `scientificname` where the genus is "shortia"
top_1A <- idig_top_records(
  # `rq` is where you adjust your record query
  rq = list(genus = "shortia"),
  # `top_fields` is where you adjust what fields you want to see summarized
  top_fields = "scientificname",
  # `count` is where you can set a limit on the number of top values to return
  # in order to speed up your query; max is 1000
  count = 10)

# We need to convert our results from a nested list into a more readable format
top_1A <- tibble(scientificname = names(top_1A$scientificname),
                 count = map_int(top_1A$scientificname, "itemCount"))

# Display the data frame we just created above in a nice pretty table for HTML
knitr::kable(top_1A) %>%
    kable_styling(bootstrap_options =
                         c("striped", "hover", "condensed", "responsive")) %>%
  scroll_box(height = "300px")
```
