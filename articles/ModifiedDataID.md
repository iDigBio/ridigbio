# Identification of Modified Data

Code here written by [Erica
Krimmel](https://orcid.org/0000-0003-3192-0080), and updated for GBIF.

Here, we explore a situation where data from the provider were modified
by the aggregator, GBIF, as part of its data quality processing.
Understanding how data were modified can help collections staff identify
updates that need to be made on their specimen records as well as issues
that the aggregator may need to remedy in their data quality processing.

## General Overview

In this demo we will cover how to:

1.  Write a query to search for specimens using `idig_search_records`
2.  Compare the difference between the data providers and aggregators
    data  
3.  Identify specimen records that need to be reviewed

## Load Packages

``` r

# Load core libraries; install these packages if you have not already
library(ridigbio)
library(tidyverse)

# Load library for making nice HTML output
library(kableExtra)
```

    ## GBIF could not be reached, so the examples were not run: Please use TAXONOMIC_ISSUE parameter instead of ISSUE parameter  when using a checklistKey

## Write a query to search for specimen records

First, let’s find specimen records from one institution whose scientific
names GBIF could not match exactly to its taxonomy. GBIF records these
with the issues “taxon_match_fuzzy” (the name was matched despite a
spelling difference) and “taxon_match_higherrank” (only a higher rank,
such as the genus, could be matched). Do this using the
`idig_search_records` function from the `ridigbio` package. In this
example, we search records from the Natural History Museum of Los
Angeles (LACM).

``` r

# Edit the values in `rq_names` to search for data from a different collection
# and the fields (e.g. `uuid`) in `fields` to adjust the columns returned in
# your results
df_names <- idig_search_records(rq = rq_names,
                    fields = c("uuid",
                               "occurrenceid",
                               "catalognumber",
                               "family",
                               "genus",
                               "specificepithet",
                               "infraspecificepithet",
                               "flags"),
                    # Keep the number of records low for this demo; each record
                    # needs one more request below to get the provider's values
                    limit = 50)

# The provider's original values come from each record's verbatim version
provider <- rgbif::occ_get_verbatim(
  key = as.numeric(df_names$uuid),
  fields = c("key", "family", "genus", "specificEpithet",
             "infraspecificEpithet", "scientificName"))
# Not every provider sends every term
for (term in c("family", "genus", "specificEpithet", "infraspecificEpithet",
               "scientificName")) {
  if (!term %in% names(provider)) provider[[term]] <- NA_character_
}

df_names <- df_names %>%
  left_join(provider %>%
              transmute(uuid = as.character(key),
                        provider_family = family,
                        provider_genus = genus,
                        provider_species = specificEpithet,
                        provider_subspecies = infraspecificEpithet,
                        provider_scientificName = scientificName),
            by = "uuid") %>%
  # Rename fields to more easily reflect their provenance
  rename(aggregator_family = family,
         aggregator_genus = genus,
         aggregator_species = specificepithet,
         aggregator_subspecies = infraspecificepithet) %>%
  # Reorder columns for easier viewing
  select(uuid, occurrenceid, catalognumber, aggregator_family, provider_family,
         aggregator_genus, aggregator_species, aggregator_subspecies,
         provider_genus, provider_species, provider_subspecies,
         provider_scientificName, flags)
```

Here is what our query result data looks like, with the data from the
aggregator’s processing highlighted in red text:

## Explore differences in the data

We can already see that there are some formatting differences between
the data from the provider and that modified by the aggregator. For
example, ridigbio converts indexed values to lowercase, as the iDigBio
API did. Family and genus names are capitalized by convention, so we
will reformat those fields here:

``` r

# Reformat aggregator fields to title case
df_names <- df_names %>%
  mutate(aggregator_family = str_to_title(aggregator_family)) %>%
  mutate(aggregator_genus = str_to_title(aggregator_genus))
```

Let’s use the power of R to filter out data that *have not* been
modified so that we can focus on rows where the aggregator has made
changes. As an example, we will look at rows where the genus name does
not match between the provider and the aggregator. When the provider did
not send a separate genus, we use the first word of their scientific
name:

``` r

# Fill in the provider genus from the scientific name where needed
df_names <- df_names %>%
  mutate(provider_genus = coalesce(provider_genus,
                                   word(provider_scientificName, 1)))

# Filter for rows where genus does not match
genus_changed <- df_names %>%
  filter(provider_genus != aggregator_genus | is.na(aggregator_genus))

genus_changed %>%
  kable() %>%
  kable_styling(bootstrap_options = c("striped", "hover", "condensed"),
                font_size = 12,
                fixed_thead = T) %>%
  column_spec(c(4,6,7,8), color = "red") %>%
  scroll_box(width = "100%", height = "400px")
```

When GBIF changes or cannot match data, it records this with **issues**,
which ridigbio returns in the *flags* field. We used two of these,
“taxon_match_fuzzy” and “taxon_match_higherrank”, to search for records
at the beginning of this demo.

## Summarize differences in the data

If you want to make changes based on the modifications we have
discovered here, it may be helpful to summarize the distinct
modifications, as opposed to seeing them repeated across many individual
specimen records. We can summarize the distinct modifications for genus
names using the `group_by` and `tally` functions from the `dplyr`
package.

``` r

# Summarize modifications made to genus names
name_summary <- genus_changed %>%
  # Because of the nature of scientific names, it makes sense to group data by
  # all of the primary fields that comprise a scientific name
  group_by(provider_genus, provider_species, provider_subspecies,
           aggregator_genus, aggregator_species, aggregator_subspecies,
           provider_scientificName) %>%
  # Count how many rows are affected by this modification made to genus name
  tally() %>%
  # Order by frequency of rows affected
  arrange(desc(n))

name_summary %>%
  kable() %>%
  kable_styling(bootstrap_options = c("striped", "hover", "condensed"),
                font_size = 12,
                fixed_thead = T) %>%
  column_spec(c(4,5,6), color = "red") %>%
  scroll_box(width = "100%", height = "400px")
```

After reviewing the summarized data, you may wish to review individual
specimens and possibly update their data. We can use the information
from the summary above to find the catalog numbers of the specimens to
review, here for the most common modified name:

``` r

# Search for specimen records of the most common modified genus name
if (nrow(name_summary) > 0) {
  genus_changed %>%
    filter(provider_scientificName == name_summary$provider_scientificName[1]) %>%
    select(catalognumber)
}
```
