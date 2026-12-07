# Tissue Samples Locator Demo

Code here written by [Erica
Krimmel](https://orcid.org/0000-0003-3192-0080), and updated for GBIF.

## General Overview

In this demo we will cover how to:

1.  Write a query to search for specimens using `idig_search_records`
2.  Filter records to identify tissue to sample
3.  Identify contact information for each collection

## Load Packages

``` r

# Load core libraries; install these packages if you have not already
library(ridigbio)
library(tidyverse)

# Load library for making nice HTML output
library(kableExtra)
```

## Write a query to search for specimen records

First, let’s find the specimen records for the species you are
interested in. Do this using the `idig_search_records` function from the
`ridigbio` package. You can learn more about this function from the
[ridigbio
documentation](https://cran.r-project.org/package=ridigbio/ridigbio.pdf).
In this example, we want to search for specimens identified as being in
one of the following genera: *Manis*, *Rhinolophus*, or *Paguma*.

``` r

# Edit the fields (e.g. `genus`) and values (e.g. "manis") in `list()`
# to adjust your query and the fields (e.g. `uuid`) in `fields` to adjust the
# columns returned in your results
records <- idig_search_records(rq = list(genus = c("manis",
                                                   "rhinolophus",
                                                   "paguma")),
                       fields = c("uuid",
                                  "recordset",
                                  "institutioncode",
                                  "genus",
                                  "scientificname",
                                  "country",
                                  "data.dwc:year",
                                  "data.dwc:collectionCode",
                                  "catalognumber",
                                  "data.dwc:preparations"),
                       # GBIF returns 300 records per request, so the full
                       # set takes a while; remove `limit` to get every record
                       limit = 3000)
```

The query above returned 3000 records. Here is a preview of what our
results look like:

| uuid | recordset | institutioncode | genus | scientificname | country | data.dwc:year | data.dwc:collectionCode | catalognumber | data.dwc:preparations |
|:---|:---|:---|:---|:---|:---|---:|:---|:---|:---|
| 5203206309 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | congo, the democratic republic of the | 2024 | Mammals | 243011 | alc |
| 5203207505 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | congo, the democratic republic of the | 2024 | Mammals | 243010 | alc |
| 5203209388 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | congo, the democratic republic of the | 2024 | Mammals | 243012 | alc |
| 5203213408 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | congo, the democratic republic of the | 2024 | Mammals | 243008 | alc |
| 5203215516 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | congo, the democratic republic of the | 2024 | Mammals | 243013 | alc |
| 5203217382 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | congo, the democratic republic of the | 2024 | Mammals | 243007 | alc |

## Filter specimen records by preparation type

These results include specimen records from the genera of interest, but
now we would like to narrow our search to include only specimens that
may have cryo-preserved tissue available. We are looking in the
[dwc:preparations](https://dwc.tdwg.org/terms/#dwc:preparations) field
for this information, but there isn’t a controlled vocabulary in use and
so the data is not very standard. We can start by summarizing the
distinct values present in this field for all 3000 records:

``` r

# List distinct values for the `preparation` field
prepsummary <- records %>%
  group_by(`data.dwc:preparations`) %>%
  tally()

# Display `prepsummary` in HTML output
knitr::kable(prepsummary) %>%
    kable_styling(bootstrap_options =
                         c("striped", "hover", "condensed", "responsive"),
                  full_width = FALSE) %>%
  scroll_box(height = "400px")
```

| data.dwc:preparations | n |
|:---|---:|
| ALC | 1 |
| Blood | 2 |
| DNA, RNA, Proteins | 23 |
| EtOH Complete | 250 |
| EtOH Complete, Tissue Tusk; Tissue Preservation - Frozen | 1 |
| EtOH Complete, Tissue Unspecified; Tissue Preservation - Frozen | 19 |
| EtOH Partial, Skull Complete | 80 |
| EtOH Partial, Skull Complete, Tissue Unspecified; Tissue Preservation - Frozen | 5 |
| Fluid | 66 |
| Fluid, Skull, Tissue, Body with Skull Removed, Cranium and Mandible, Unknown Tissue, With Skin, Not Mounted, Frozen | 1 |
| Fluid, Tissue, Skull, Body with Skull Removed, Unknown Tissue, Cranium and Mandible, With Skin, Frozen, Not Mounted | 9 |
| Fluid, Tissue, Whole Body, Unknown Tissue, With Skin, Frozen | 1 |
| Fluid; Anatomical | 1 |
| Fluid; Skull | 1 |
| Skin Complete, Skeleton Complete, Skull Complete | 2 |
| Skin; Skull | 28 |
| Skin; Skull; Skeleton | 1 |
| Skull Complete, Skeleton Complete | 5 |
| Skull, Fluid, Tissue, Cranium and Mandible, Body with Skull Removed, Unknown Tissue, Not Mounted, With Skin, Frozen | 3 |
| Skull, Tissue, Fluid, Cranium and Mandible, Unknown Tissue, Body with Skull Removed, Not Mounted, Frozen, With Skin | 1 |
| Skull; Remainder in Fluid | 38 |
| Skull; Skeleton | 8 |
| Skull; Skeleton; Fluid | 1 |
| Tissue & Parts | 85 |
| Tissue Tissue unspecified; Tissue Preservation - Ethanol, EtOH Complete | 33 |
| Tissue Tissue unspecified; Tissue Preservation - Ethanol, Skeleton Complete, Skull Complete | 1 |
| Tissue Tissue unspecified; Tissue Preservation - Ethanol, Skeleton Complete, Skull Complete, Skin Complete | 5 |
| Tissue Tissue unspecified; Tissue Preservation - Frozen, EtOH Complete | 51 |
| Tissue Tissue unspecified; Tissue Preservation - Frozen, EtOH Complete, Skull Complete | 1 |
| Tissue Tissue unspecified; Tissue Preservation - Frozen, Skeleton Complete, Skull Complete | 4 |
| Tissue Tissue unspecified; Tissue Preservation - Unknown, EtOH Complete | 1 |
| Tissue Unspecified; Tissue Preservation - Frozen, EtOH Complete | 3 |
| Tissue, Skull, Fluid, Unknown Tissue, Cranium and Mandible, Body with Skull Removed, Frozen, Not Mounted, With Skin | 4 |
| Tissue, Skull, Fluid, Unknown Tissue, Cranium and Mandibles, Body with Skull Removed, Frozen, Not Mounted, With Skin | 1 |
| Tissue; Tissue Preservation - Frozen, EtOH | 28 |
| Tissue; Tissue Preservation - Frozen, Skeleton, Skull | 1 |
| Tissue; Tissue Preservation - Frozen, Skull, EtOH | 6 |
| alc | 172 |
| alc; asr | 1 |
| alc; asr; tiss; Unknown tissue | 2 |
| alc; tiss | 2 |
| alc; tiss; Kidney, Spleen | 1 |
| alc; tiss; Liver | 6 |
| alc; tiss; Liver (frozen) | 1 |
| alc; tiss; Liver, Kidney (frozen); Colon (frozen); Liver (DNA/RNA Shield) Shield; Muscle (95% EtOH) | 1 |
| alc; tiss; Muscle | 39 |
| alc; tiss; Spleen | 1 |
| alc; tiss; Spleen (DNA/RNA Shield); Liver (DNA/RNA Shield); Lung (DNA/RNA Shield) Shield; Colon (DNA/RNA Shield) Shield; Blood | 22 |
| alc; tiss; Spleen, Liver (frozen); Gonads (frozen); Heart, Kidney (frozen); Colon (frozen); Liver (DNA/RNA Shield) Shield; Muscle (95% EtOH) | 1 |
| alc; tiss; Unknown tissue | 390 |
| alc; tiss; Unknown tissue (EtOH) | 1 |
| alc; tiss; Whole Blood (frozen); Spleen, Liver (frozen); Gonads (frozen); Heart, Kidney (frozen); Colon (frozen); Liver (DNA/RNA Shield); Muscle (95% EtOH) | 1 |
| alc; tiss; Whole Blood (frozen); Spleen, Liver (frozen); Gonads (frozen); Heart, Kidney (frozen); Colon (frozen); Muscle (95% EtOH); Liver (DNA/RNA Shield) | 1 |
| carcass (ethanol 70%; formalin-fixed); skin, study; skull; tissue (DMSO/EDTA) | 4 |
| embryo (ethanol 70%; formalin-fixed); skin, study; skull; tissue (DMSO/EDTA) | 1 |
| head (formalin-fixed&#124;ethanol 70%); skeleton; skin, study; tissue (frozen) | 1 |
| skel | 5 |
| skel; tiss; Muscle | 29 |
| skeleton; skin, study; tissue (frozen) | 1 |
| skin, study | 1 |
| skin, study; skull; tissue (DMSO/EDTA) | 20 |
| skin; skull; carc; tiss; Heart, Kidney; Liver | 1 |
| skin; skull; carc; tiss; Kidney; Liver | 2 |
| skin; skull; carc; tiss; Liver | 1 |
| skin; skull; carc; tiss; Liver; Muscle | 1 |
| skin; skull; skel | 1 |
| skin; skull; skel; tiss; Heart, Kidney | 1 |
| skin; skull; skel; tiss; Kidney | 1 |
| skin; skull; skel; tiss; Kidney, Heart; Muscle | 2 |
| skin; skull; skel; tiss; Liver | 4 |
| skin; skull; skel; tiss; Liver (frozen) | 1 |
| skin; skull; skel; tiss; Liver; Heart, Kidney | 1 |
| skin; skull; skel; tiss; Liver; Heart, Kidney, Muscle | 3 |
| skin; skull; skel; tiss; Muscle | 8 |
| skin; skull; skel; tiss; Muscle; Liver | 5 |
| skin; skull; skel; tiss; Unknown tissue | 9 |
| skin; skull; tiss; Heart, Muscle; Heart, Muscle | 1 |
| skin&#124;skull&#124;skeleton&#124;tissue(s) | 44 |
| skull; asr | 179 |
| skull; asr; tiss | 11 |
| skull; asr; tiss; Liver | 3 |
| skull; asr; tiss; Liver (frozen) | 3 |
| skull; asr; tiss; Liver (frozen); Muscle | 1 |
| skull; asr; tiss; Liver, Muscle | 3 |
| skull; asr; tiss; Liver, Muscle (frozen); | 7 |
| skull; asr; tiss; Liver, Muscle, Heart (frozen); | 1 |
| skull; asr; tiss; Liver; Muscle | 2 |
| skull; asr; tiss; Muscle | 21 |
| skull; asr; tiss; Unknown tissue | 937 |
| skull; asr; tiss; Unknown tissue (95% EtOH); | 25 |
| skull; asr; tiss; Unknown tissue (EtOH) | 3 |
| skull; asr; tiss; Unknown tissue (frozen) | 16 |
| skull; asr; tiss; feces | 18 |
| skull; skel | 33 |
| skull; skel; tiss; Liver | 1 |
| skull; skel; tiss; Muscle | 5 |
| skull; skel; tiss; Muscle; Heart, Kidney, Liver | 1 |
| skull; skel; tiss; Unknown tissue | 91 |
| skull&#124;skeleton&#124;tissue(s) | 1 |
| tiss; Unknown tissue | 6 |
| tissue | 1 |
| tissue (DMSO/EDTA); whole organism (ethanol 70%; formalin-fixed) | 11 |
| tissue (frozen) | 1 |
| tissue (frozen); whole organism (ethanol 70%; formalin-fixed) | 9 |
| whole fluid | 13 |
| whole fluid&#124;tissue(s) | 33 |
| whole organism (ethanol) | 1 |
| whole organism (ethanol) - 1 | 2 |

### Select values to filter on and apply filter

Based on the distinct values above, it seems like we can use the search
terms “froze,” “freeze,” and “tissue” to narrow our results. We do this
in the code below and now we have:

``` r

# Normalize values in `data.dwc:preparations` to be all lowercase; then
# filter rows that include our search terms
recordsfiltered <- records %>%
  mutate(`data.dwc:preparations` = str_to_lower(`data.dwc:preparations`)) %>%
  filter(grepl('freeze|froze|tissue', `data.dwc:preparations`))
as.character(nrow(recordsfiltered))
```

    ## [1] "1889"

records, all of which are displayed in the table here:

| uuid | recordset | institutioncode | genus | scientificname | country | data.dwc:year | data.dwc:collectionCode | catalognumber | data.dwc:preparations |
|:---|:---|:---|:---|:---|:---|---:|:---|:---|:---|
| 2247690949 | 830eb5d0-f762-11e1-a439-00145eb45e9a | uwbm | manis | manis javanica | singapore | 2019 | Mammalogy | uwbm:mamm:82865 | tissue |
| 5203204329 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | angola | 2019 | Mammals | 238751 | alc; tiss; spleen, liver (frozen); gonads (frozen); heart, kidney (frozen); colon (frozen); liver (dna/rna shield) shield; muscle (95% etoh) |
| 5203211388 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | angola | 2019 | Mammals | 238752 | alc; tiss; whole blood (frozen); spleen, liver (frozen); gonads (frozen); heart, kidney (frozen); colon (frozen); liver (dna/rna shield); muscle (95% etoh) |
| 5203213330 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | angola | 2019 | Mammals | 238753 | alc; tiss; liver, kidney (frozen); colon (frozen); liver (dna/rna shield) shield; muscle (95% etoh) |
| 5203220324 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | angola | 2019 | Mammals | 238750 | alc; tiss; whole blood (frozen); spleen, liver (frozen); gonads (frozen); heart, kidney (frozen); colon (frozen); muscle (95% etoh); liver (dna/rna shield) |
| 1883746110 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2017 | Mammals | 233817 | skull; asr; tiss; unknown tissue |
| 1805727360 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232085 | alc; tiss; unknown tissue |
| 1805727376 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232091 | alc; tiss; unknown tissue |
| 1805727383 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232094 | skull; asr; tiss; unknown tissue |
| 1805727386 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232096 | alc; tiss; unknown tissue |
| 1805727388 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232089 | alc; tiss; unknown tissue |
| 1805727428 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232084 | skull; asr; tiss; unknown tissue |
| 1805727445 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232101 | alc; tiss; unknown tissue |
| 1805727452 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232088 | alc; tiss; unknown tissue |
| 1805726384 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232469 | alc; tiss; unknown tissue |
| 1805726387 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232466 | skull; asr; tiss; unknown tissue |
| 1805726389 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232467 | alc; tiss; unknown tissue |
| 1805726427 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232468 | skull; asr; tiss; unknown tissue |
| 1805727346 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232470 | alc; tiss; unknown tissue |
| 1805727356 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232473 | alc; tiss; unknown tissue |
| 1805727357 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus subsp. acrotis | uganda | 2016 | Mammals | 232472 | alc; tiss; unknown tissue |
| 1883745063 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2016 | Mammals | 233706 | alc; tiss; unknown tissue |
| 1883745102 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233805 | skull; asr; tiss; unknown tissue |
| 1883745289 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233885 | skull; asr; tiss; unknown tissue |
| 1883745296 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233664 | skull; asr; tiss; unknown tissue |
| 1883745307 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233667 | skull; asr; tiss; unknown tissue |
| 1883745389 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233813 | skull; asr; tiss; unknown tissue |
| 1883745476 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233666 | alc; tiss; unknown tissue |
| 1883745540 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233657 | skull; asr; tiss; unknown tissue |
| 1883745565 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233661 | skull; asr; tiss; unknown tissue |
| 1883745627 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233659 | skull; asr; tiss; unknown tissue |
| 1883745656 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233812 | alc; tiss; unknown tissue |
| 1883745828 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2016 | Mammals | 233705 | alc; tiss; unknown tissue |
| 1883745879 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233803 | skull; asr; tiss; unknown tissue |
| 1883745886 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233671 | skull; asr; tiss; unknown tissue |
| 1883745927 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233660 | skull; asr; tiss; unknown tissue |
| 1883745959 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233656 | skull; asr; tiss; unknown tissue |
| 1883745994 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233811 | skull; asr; tiss; unknown tissue |
| 1883746059 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233798 | skull; asr; tiss; unknown tissue |
| 1883746153 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233670 | skull; asr; tiss; unknown tissue |
| 1883746232 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233893 | skull; asr; tiss; unknown tissue |
| 1883746306 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233800 | skull; asr; tiss; unknown tissue |
| 1883746431 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233891 | skull; asr; tiss; unknown tissue |
| 1883746463 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2016 | Mammals | 233703 | alc; tiss; unknown tissue |
| 1883746551 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233883 | skull; asr; tiss; unknown tissue |
| 1883746559 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2016 | Mammals | 233704 | alc; tiss; unknown tissue |
| 1883746689 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233886 | skull; asr; tiss; unknown tissue |
| 1883746778 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233658 | skull; asr; tiss; unknown tissue |
| 1883746784 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233655 | skull; asr; tiss; unknown tissue |
| 1883746898 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233654 | skull; asr; tiss; unknown tissue |
| 1883746917 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233663 | skull; asr; tiss; unknown tissue |
| 1883746921 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233665 | skull; asr; tiss; unknown tissue |
| 1883746931 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233802 | skull; asr; tiss; unknown tissue |
| 1883746944 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233887 | skull; asr; tiss; unknown tissue |
| 1883746972 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2016 | Mammals | 233702 | alc; tiss; unknown tissue |
| 1883746993 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2016 | Mammals | 233701 | skull; asr; tiss; unknown tissue |
| 1883747137 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233881 | skull; asr; tiss; unknown tissue |
| 1883747158 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233809 | skull; asr; tiss; unknown tissue |
| 1883747173 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233810 | skull; asr; tiss; unknown tissue |
| 1883747219 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233797 | skull; asr; tiss; unknown tissue |
| 1883747303 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233892 | skull; asr; tiss; unknown tissue |
| 1883747310 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233672 | alc; tiss; unknown tissue |
| 1883747336 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233880 | skull; asr; tiss; unknown tissue |
| 1883747342 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2016 | Mammals | 233700 | alc; tiss; unknown tissue |
| 1883747368 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233806 | skull; asr; tiss; unknown tissue |
| 1883747467 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233888 | skull; asr; tiss; unknown tissue |
| 1883747476 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233673 | tiss; unknown tissue |
| 1883747477 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233804 | skull; asr; tiss; unknown tissue |
| 1883747514 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233882 | alc; tiss; unknown tissue |
| 1883747543 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233807 | skull; asr; tiss; unknown tissue |
| 1883747544 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233799 | skull; asr; tiss; unknown tissue |
| 1883747597 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233889 | skull; asr; tiss; unknown tissue |
| 1883747657 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233669 | skull; asr; tiss; unknown tissue |
| 1883747665 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233668 | alc; tiss; unknown tissue |
| 1883747702 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233890 | skull; asr; tiss; unknown tissue |
| 1883747781 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233884 | skull; asr; tiss; unknown tissue |
| 1883747843 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2016 | Mammals | 233662 | skull; asr; tiss; unknown tissue |
| 1883747905 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233808 | skull; asr; tiss; unknown tissue |
| 1883747932 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233801 | skull; asr; tiss; unknown tissue |
| 1883745191 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233814 | skull; asr; tiss; unknown tissue |
| 1883745362 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233815 | skull; asr; tiss; unknown tissue |
| 1883747015 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2016 | Mammals | 233816 | skull; asr; tiss; unknown tissue |
| 1883747832 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2016 | Mammals | 233894 | skull; asr; tiss; unknown tissue |
| 1805736630 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | uganda | 2015 | Mammals | 232858 | alc; tiss; unknown tissue (etoh) |
| 1805736642 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | uganda | 2015 | Mammals | 232864 | skull; asr; tiss; unknown tissue (etoh) |
| 1805736716 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | uganda | 2015 | Mammals | 232859 | skull; asr; tiss; unknown tissue (etoh) |
| 1805736725 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | uganda | 2015 | Mammals | 232865 | skull; asr; tiss; unknown tissue (etoh) |
| 1883747575 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233793 | skull; asr; tiss; unknown tissue |
| 1883745517 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233795 | skull; asr; tiss; unknown tissue |
| 1883746763 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233794 | skull; asr; tiss; unknown tissue |
| 1883747862 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233796 | skull; asr; tiss; unknown tissue |
| 1990798273 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229145 | skull; asr; tiss; unknown tissue (frozen) |
| 1990798752 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229151 | skull; asr; tiss; unknown tissue (frozen) |
| 1990798760 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229149 | skull; asr; tiss; unknown tissue (frozen) |
| 1990798860 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229143 | skull; asr; tiss; unknown tissue (frozen) |
| 1990798944 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229144 | skull; asr; tiss; unknown tissue (frozen) |
| 1990798958 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229152 | skull; asr; tiss; unknown tissue (frozen) |
| 1990799608 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229148 | skull; asr; tiss; unknown tissue (frozen) |
| 1990799751 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229153 | skull; asr; tiss; unknown tissue (frozen) |
| 1990800129 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229156 | skull; asr; tiss; unknown tissue (frozen) |
| 1990800173 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229147 | skull; asr; tiss; unknown tissue (frozen) |
| 1990800300 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229142 | skull; asr; tiss; unknown tissue (frozen) |
| 1990800828 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229155 | skull; asr; tiss; unknown tissue (frozen) |
| 1990800939 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229157 | skull; asr; tiss; unknown tissue (frozen) |
| 1990800958 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229150 | skull; asr; tiss; unknown tissue (frozen) |
| 1990800982 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229154 | skull; asr; tiss; unknown tissue (frozen) |
| 1990801063 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | Mammals | 229146 | skull; asr; tiss; unknown tissue (frozen) |
| 1883745069 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233776 | skull; asr; tiss; unknown tissue |
| 1883745081 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233769 | skull; asr; tiss; unknown tissue |
| 1883745087 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233843 | skull; asr; tiss; unknown tissue |
| 1883745124 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233731 | skull; asr; tiss; unknown tissue |
| 1883745149 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233717 | skull; asr; tiss; unknown tissue |
| 1883745214 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233755 | skull; asr; tiss; unknown tissue |
| 1883745270 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233735 | skull; asr; tiss; unknown tissue |
| 1883745387 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233726 | skull; asr; tiss; unknown tissue |
| 1883745415 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233725 | skull; asr; tiss; unknown tissue |
| 1883745496 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233766 | skull; asr; tiss; unknown tissue |
| 1883745543 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233833 | alc; tiss; unknown tissue |
| 1883745567 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233736 | skull; asr; tiss; unknown tissue |
| 1883745614 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233753 | skull; asr; tiss; unknown tissue |
| 1883745778 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233775 | skull; asr; tiss; unknown tissue |
| 1883745785 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233711 | skull; asr; tiss; unknown tissue |
| 1883745788 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233765 | skull; asr; tiss; unknown tissue |
| 1883745821 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233744 | skull; asr; tiss; unknown tissue |
| 1883745845 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233839 | alc; tiss; unknown tissue |
| 1883745869 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233716 | skull; asr; tiss; unknown tissue |
| 1883745911 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233712 | skull; asr; tiss; unknown tissue |
| 1883745912 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233727 | skull; asr; tiss; unknown tissue |
| 1883745933 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233837 | alc; tiss; unknown tissue |
| 1883746042 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233842 | skull; asr; tiss; unknown tissue |
| 1883746052 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233838 | alc; tiss; unknown tissue |
| 1883746053 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233752 | skull; asr; tiss; unknown tissue |
| 1883746231 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233761 | skull; asr; tiss; unknown tissue |
| 1883746258 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233732 | skull; asr; tiss; unknown tissue |
| 1883746263 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233760 | skull; asr; tiss; unknown tissue |
| 1883746326 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233832 | alc; tiss; unknown tissue |
| 1883746387 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233834 | alc; tiss; unknown tissue |
| 1883746395 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233739 | skull; asr; tiss; unknown tissue |
| 1883746448 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233768 | skull; asr; tiss; unknown tissue |
| 1883746493 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233756 | skull; asr; tiss; unknown tissue |
| 1883746522 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233715 | skull; asr; tiss; unknown tissue |
| 1883746536 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233724 | skull; asr; tiss; unknown tissue |
| 1883746575 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233751 | skull; asr; tiss; unknown tissue |
| 1883746727 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233762 | skull; asr; tiss; unknown tissue |
| 1883746737 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233840 | alc; tiss; unknown tissue |
| 1883746809 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233730 | skull; asr; tiss; unknown tissue |
| 1883746833 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233772 | skull; asr; tiss; unknown tissue |
| 1883746932 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233774 | skull; asr; tiss; unknown tissue |
| 1883747086 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233738 | skull; asr; tiss; unknown tissue |
| 1883747093 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233835 | skull; asr; tiss; unknown tissue |
| 1883747126 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233757 | skull; asr; tiss; unknown tissue |
| 1883747146 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233743 | skull; asr; tiss; unknown tissue |
| 1883747149 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233750 | skull; asr; tiss; unknown tissue |
| 1883747184 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233773 | skull; asr; tiss; unknown tissue |
| 1883747185 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233728 | skull; asr; tiss; unknown tissue |
| 1883747209 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233733 | skull; asr; tiss; unknown tissue |
| 1883747231 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233729 | skull; asr; tiss; unknown tissue |
| 1883747237 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233748 | skull; asr; tiss; unknown tissue |
| 1883747299 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233831 | skull; asr; tiss; unknown tissue |
| 1883747349 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233722 | skull; asr; tiss; unknown tissue |
| 1883747384 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233754 | skull; asr; tiss; unknown tissue |
| 1883747422 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233734 | skull; asr; tiss; unknown tissue |
| 1883747425 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233830 | skull; asr; tiss; unknown tissue |
| 1883747503 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233836 | alc; tiss; unknown tissue |
| 1883747576 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233770 | skull; asr; tiss; unknown tissue |
| 1883747708 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233758 | skull; asr; tiss; unknown tissue |
| 1883747769 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233764 | skull; asr; tiss; unknown tissue |
| 1883747773 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233714 | skull; asr; tiss; unknown tissue |
| 1883747790 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233719 | skull; asr; tiss; unknown tissue |
| 1883747794 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233713 | skull; asr; tiss; unknown tissue |
| 1883747823 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233737 | skull; asr; tiss; unknown tissue |
| 1883747879 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2015 | Mammals | 233767 | skull; asr; tiss; unknown tissue |
| 1883747971 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2015 | Mammals | 233841 | skull; asr; tiss; unknown tissue |
| 3027962036 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus fumigatus | mozambique | 2015 | MAMM | NA | tissue & parts |
| 3028044538 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | MAMM | NA | tissue & parts |
| 3028046302 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus fumigatus | mozambique | 2015 | MAMM | NA | tissue & parts |
| 3028073933 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | MAMM | NA | tissue & parts |
| 3028100066 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus landeri | mozambique | 2015 | MAMM | NA | tissue & parts |
| 3028140118 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | MAMM | NA | tissue & parts |
| 3028140953 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus swinnyi | mozambique | 2015 | MAMM | NA | tissue & parts |
| 1805737560 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 223053 | skull; skel; tiss; unknown tissue |
| 1805737567 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 223054 | skull; skel; tiss; unknown tissue |
| 1805737574 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2014 | Mammals | 222880 | alc; tiss; unknown tissue |
| 1805737590 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 223052 | skull; skel; tiss; unknown tissue |
| 1805737603 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 223051 | skull; skel; tiss; unknown tissue |
| 1805740656 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222875 | alc; tiss; unknown tissue |
| 1805740673 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222873 | alc; tiss; unknown tissue |
| 1805740684 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222871 | alc; tiss; unknown tissue |
| 1805740719 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222876 | alc; tiss; unknown tissue |
| 1805740752 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222867 | alc; tiss; unknown tissue |
| 1805740792 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222877 | alc; tiss; unknown tissue |
| 1805740969 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222864 | skull; asr; tiss; unknown tissue |
| 1805740991 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222868 | skull; asr; tiss; unknown tissue |
| 1805740993 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222874 | skull; asr; tiss; unknown tissue |
| 1805740997 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222869 | skull; asr; tiss; unknown tissue |
| 1805741000 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222870 | skull; asr; tiss; unknown tissue |
| 1805741007 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222865 | skull; asr; tiss; unknown tissue |
| 1805741008 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222872 | skull; asr; tiss; unknown tissue |
| 1805741057 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222866 | skull; asr; tiss; unknown tissue |
| 1805737596 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2014 | Mammals | 222881 | alc; tiss; unknown tissue |
| 1805740739 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222863 | alc; asr; tiss; unknown tissue |
| 1805740958 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222862 | skull; asr; tiss; unknown tissue |
| 1805737588 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2014 | Mammals | 222886 | alc; tiss; unknown tissue |
| 1805737599 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2014 | Mammals | 222884 | alc; tiss; unknown tissue |
| 1805737615 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2014 | Mammals | 222885 | alc; tiss; unknown tissue |
| 1805737646 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2014 | Mammals | 222883 | skull; asr; tiss; unknown tissue |
| 1805740740 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2014 | Mammals | 222878 | alc; asr; tiss; unknown tissue |
| 1805740796 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2014 | Mammals | 222879 | skull; asr; tiss; unknown tissue |
| 1805740818 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2014 | Mammals | 222882 | skull; asr; tiss; unknown tissue |
| 1141846818 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2014 | KUM | 171402 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141846822 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2014 | KUM | 171409 | tissue tissue unspecified; tissue preservation - ethanol, skeleton complete, skull complete, skin complete |
| 1141846840 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2014 | KUM | 171403 | tissue tissue unspecified; tissue preservation - ethanol, skeleton complete, skull complete, skin complete |
| 1141846848 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus | philippines | 2014 | KUM | 171416 | tissue tissue unspecified; tissue preservation - ethanol, skeleton complete, skull complete, skin complete |
| 1141846867 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2014 | KUM | 171439 | tissue tissue unspecified; tissue preservation - ethanol, skeleton complete, skull complete, skin complete |
| 1141846880 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus | philippines | 2014 | KUM | 171465 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141846900 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2014 | KUM | 171492 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141846908 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2014 | KUM | 171490 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141846913 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2014 | KUM | 171488 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141846915 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2014 | KUM | 171485 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141846919 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus | philippines | 2014 | KUM | 171472 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141846923 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2014 | KUM | 171487 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141846933 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus | philippines | 2014 | KUM | 171473 | tissue tissue unspecified; tissue preservation - ethanol, skeleton complete, skull complete |
| 1141846945 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2014 | KUM | 171524 | tissue tissue unspecified; tissue preservation - ethanol, skeleton complete, skull complete, skin complete |
| 1883746675 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233777 | skull; asr; tiss; unknown tissue |
| 1883745192 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233818 | tiss; unknown tissue |
| 1883746214 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233779 | skull; asr; tiss; unknown tissue |
| 1883746951 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233820 | tiss; unknown tissue |
| 1883747109 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233819 | tiss; unknown tissue |
| 1883747229 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233822 | tiss; unknown tissue |
| 1883747417 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233821 | tiss; unknown tissue |
| 1883747709 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233778 | skull; asr; tiss; unknown tissue |
| 1883745267 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233850 | skull; asr; tiss; unknown tissue |
| 1883745327 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233784 | skull; asr; tiss; unknown tissue |
| 1883745361 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233854 | skull; asr; tiss; unknown tissue |
| 1883745437 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233685 | skull; asr; tiss; unknown tissue |
| 1883745494 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233846 | skull; asr; tiss; unknown tissue |
| 1883745642 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233686 | skull; asr; tiss; unknown tissue |
| 1883745644 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233676 | skull; asr; tiss; unknown tissue |
| 1883745691 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233861 | skull; asr; tiss; unknown tissue |
| 1883745799 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233783 | skull; asr; tiss; unknown tissue |
| 1883745839 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233678 | skull; asr; tiss; unknown tissue |
| 1883745859 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233844 | skull; asr; tiss; unknown tissue |
| 1883745868 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233862 | skull; asr; tiss; unknown tissue |
| 1883745983 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233677 | skull; asr; tiss; unknown tissue |
| 1883746129 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233847 | skull; asr; tiss; unknown tissue |
| 1883746162 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233860 | skull; asr; tiss; unknown tissue |
| 1883746206 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233781 | skull; asr; tiss; unknown tissue |
| 1883746285 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233859 | skull; asr; tiss; unknown tissue |
| 1883746318 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233853 | skull; asr; tiss; unknown tissue |
| 1883746640 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233864 | skull; asr; tiss; unknown tissue |
| 1883746695 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233782 | skull; asr; tiss; unknown tissue |
| 1883746721 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233848 | skull; asr; tiss; unknown tissue |
| 1883746767 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233849 | skull; asr; tiss; unknown tissue |
| 1883746873 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2014 | Mammals | 233645 | skull; asr; tiss; unknown tissue |
| 1883747013 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233675 | skull; asr; tiss; unknown tissue |
| 1883747024 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233681 | skull; asr; tiss; unknown tissue |
| 1883747063 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233855 | skull; asr; tiss; unknown tissue |
| 1883747144 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233845 | alc; tiss; unknown tissue |
| 1883747175 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233851 | skull; asr; tiss; unknown tissue |
| 1883747223 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2014 | Mammals | 233646 | skull; asr; tiss; unknown tissue |
| 1883747236 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233865 | skull; asr; tiss; unknown tissue |
| 1883747250 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233858 | skull; asr; tiss; unknown tissue |
| 1883747346 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233684 | skull; asr; tiss; unknown tissue |
| 1883747358 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233683 | skull; asr; tiss; unknown tissue |
| 1883747398 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233780 | skull; asr; tiss; unknown tissue |
| 1883747421 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233679 | skull; asr; tiss; unknown tissue |
| 1883747484 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233682 | skull; asr; tiss; unknown tissue |
| 1883747615 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233674 | skull; asr; tiss; unknown tissue |
| 1883747711 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233856 | skull; asr; tiss; unknown tissue |
| 1883747722 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233857 | skull; asr; tiss; unknown tissue |
| 1883747856 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233852 | skull; asr; tiss; unknown tissue |
| 1883747864 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2014 | Mammals | 233647 | skull; asr; tiss; unknown tissue |
| 1883747888 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233863 | skull; asr; tiss; unknown tissue |
| 1883747951 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233680 | skull; asr; tiss; unknown tissue |
| 1883745111 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233785 | skull; asr; tiss; unknown tissue |
| 1883745176 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233788 | skull; asr; tiss; unknown tissue |
| 1883745236 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233791 | skull; asr; tiss; unknown tissue |
| 1883745243 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233875 | skull; asr; tiss; unknown tissue |
| 1883745250 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233697 | skull; asr; tiss; unknown tissue |
| 1883745352 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233692 | alc; tiss; unknown tissue |
| 1883745551 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233699 | alc; tiss; unknown tissue |
| 1883745559 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233867 | skull; asr; tiss; unknown tissue |
| 1883745786 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233689 | skull; asr; tiss; unknown tissue |
| 1883745842 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233688 | skull; asr; tiss; unknown tissue |
| 1883745873 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2014 | Mammals | 233651 | skull; asr; tiss; unknown tissue |
| 1883746077 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2014 | Mammals | 233649 | skull; asr; tiss; unknown tissue |
| 1883746193 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233874 | skull; asr; tiss; unknown tissue |
| 1883746313 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233693 | alc; tiss; unknown tissue |
| 1883746361 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233694 | alc; tiss; unknown tissue |
| 1883746425 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233878 | skull; asr; tiss; unknown tissue |
| 1883746433 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233869 | skull; asr; tiss; unknown tissue |
| 1883746567 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2014 | Mammals | 233648 | skull; asr; tiss; unknown tissue |
| 1883746729 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233879 | skull; asr; tiss; unknown tissue |
| 1883746793 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233691 | alc; tiss; unknown tissue |
| 1883746850 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233787 | skull; asr; tiss; unknown tissue |
| 1883746984 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233789 | skull; asr; tiss; unknown tissue |
| 1883747078 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233868 | skull; asr; tiss; unknown tissue |
| 1883747128 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233698 | alc; tiss; unknown tissue |
| 1883747147 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233790 | skull; asr; tiss; unknown tissue |
| 1883747309 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233872 | skull; asr; tiss; unknown tissue |
| 1883747339 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233786 | skull; asr; tiss; unknown tissue |
| 1883747404 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233696 | alc; tiss; unknown tissue |
| 1883747487 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233690 | alc; tiss; unknown tissue |
| 1883747493 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233792 | skull; asr; tiss; unknown tissue |
| 1883747582 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233870 | skull; asr; tiss; unknown tissue |
| 1883747720 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233866 | skull; asr; tiss; unknown tissue |
| 1883747808 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233871 | skull; asr; tiss; unknown tissue |
| 1883747868 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 233877 | skull; asr; tiss; unknown tissue |
| 1883747880 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 233695 | alc; tiss; unknown tissue |
| 1883747903 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2014 | Mammals | 233652 | alc; tiss; unknown tissue |
| 1883747947 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2014 | Mammals | 233650 | skull; asr; tiss; unknown tissue |
| 1883745655 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233708 | skull; asr; tiss; unknown tissue |
| 1883746530 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233709 | skull; asr; tiss; unknown tissue |
| 1883747177 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233710 | skull; asr; tiss; unknown tissue |
| 1883747482 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | kenya | 2014 | Mammals | 233707 | skull; asr; tiss; unknown tissue |
| 1427522284 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225342 | skull; asr; tiss; unknown tissue |
| 1427522290 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225699 | alc; tiss; unknown tissue |
| 1427522295 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225336 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522296 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | kenya | 2014 | Mammals | 225671 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522315 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225695 | alc; tiss; unknown tissue |
| 1427522323 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225704 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522324 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225331 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522369 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225332 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522375 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225682 | alc; tiss; unknown tissue |
| 1427522391 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225694 | alc; tiss; unknown tissue |
| 1427522412 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225690 | alc; tiss; unknown tissue |
| 1427522415 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225683 | alc; tiss; unknown tissue |
| 1427522435 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225678 | alc; tiss; unknown tissue |
| 1427522449 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225706 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522456 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225684 | alc; tiss; unknown tissue |
| 1427522459 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225707 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522463 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | kenya | 2014 | Mammals | 225672 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522465 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225710 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522471 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | kenya | 2014 | Mammals | 225668 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522517 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225709 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522523 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225703 | alc; tiss; unknown tissue |
| 1427522525 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225343 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522532 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225339 | skull; asr; tiss; unknown tissue |
| 1427522549 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225698 | alc; tiss; unknown tissue |
| 1427522576 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225705 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522580 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225680 | alc; tiss; unknown tissue |
| 1427522593 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225702 | alc; tiss; unknown tissue |
| 1427522622 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225712 | skull; asr; tiss; unknown tissue |
| 1427522623 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225691 | alc; tiss; unknown tissue |
| 1427522628 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225687 | alc; tiss; unknown tissue |
| 1427522635 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225711 | skull; asr; tiss; unknown tissue |
| 1427522640 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225344 | skull; asr; tiss; unknown tissue |
| 1427522642 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225335 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522648 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225686 | alc; tiss; unknown tissue |
| 1427522666 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225679 | alc; tiss; unknown tissue |
| 1427522698 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225330 | alc; tiss; unknown tissue |
| 1427522704 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225340 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522711 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | kenya | 2014 | Mammals | 225666 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522712 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225708 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522718 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225693 | alc; tiss; unknown tissue |
| 1427522733 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225681 | skull; asr; tiss; unknown tissue |
| 1427522739 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2014 | Mammals | 225685 | alc; tiss; unknown tissue |
| 1427522749 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225334 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522752 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225696 | alc; tiss; unknown tissue |
| 1427522764 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225700 | alc; tiss; unknown tissue |
| 1427522772 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225333 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522786 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225341 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522802 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | kenya | 2014 | Mammals | 225667 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522817 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225338 | skull; asr; tiss; unknown tissue |
| 1427522855 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225345 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522857 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225697 | alc; tiss; unknown tissue |
| 1427522888 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | kenya | 2014 | Mammals | 225670 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522900 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225701 | alc; tiss; unknown tissue |
| 1427522916 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2014 | Mammals | 225337 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427522917 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus alcyone | kenya | 2014 | Mammals | 225669 | skull; asr; tiss; unknown tissue (95% etoh); |
| 1427523235 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus simulator | kenya | 2013 | Mammals | 220646 | skull; asr; tiss; unknown tissue |
| 1805737865 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2013 | Mammals | 221988 | alc; tiss; unknown tissue |
| 1805737893 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2013 | Mammals | 221989 | skull; asr; tiss; unknown tissue |
| 1805740716 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221979 | alc; tiss; unknown tissue |
| 1805740742 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 222307 | skull; skel; tiss; unknown tissue |
| 1805740743 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 222306 | skull; skel; tiss; unknown tissue |
| 1805740756 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221981 | alc; tiss; unknown tissue |
| 1805740757 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221986 | alc; tiss; unknown tissue |
| 1805740785 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221983 | alc; tiss; unknown tissue |
| 1805740932 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221982 | skull; asr; tiss; unknown tissue |
| 1805740985 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221985 | skull; asr; tiss; unknown tissue |
| 1805741005 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221984 | skull; asr; tiss; unknown tissue |
| 1805741024 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221980 | skull; asr; tiss; unknown tissue |
| 1805741474 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221987 | alc; tiss; unknown tissue |
| 1805740773 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221817 | alc; tiss; unknown tissue |
| 1805741023 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221816 | skull; asr; tiss; unknown tissue |
| 1805741064 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221815 | skull; asr; tiss; unknown tissue |
| 1805737781 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2013 | Mammals | 221820 | skull; asr; tiss; unknown tissue |
| 1805737829 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2013 | Mammals | 221821 | alc; tiss; unknown tissue |
| 1805740696 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221819 | alc; tiss; unknown tissue |
| 1805740779 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221818 | alc; tiss; unknown tissue |
| 1805741037 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2013 | Mammals | 221814 | skull; asr; tiss; unknown tissue |
| 1305201390 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 168873 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201403 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2013 | KUM | 168878 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201406 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2013 | KUM | 168865 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201409 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 168869 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201410 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2013 | KUM | 168866 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201411 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2013 | KUM | 168876 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201413 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2013 | KUM | 168881 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201414 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 168874 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201428 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2013 | KUM | 168879 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201429 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus | philippines | 2013 | KUM | 168867 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201431 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 168870 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201437 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2013 | KUM | 168877 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201439 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 168875 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201452 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2013 | KUM | 168864 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201455 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 168868 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201458 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2013 | KUM | 168880 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201461 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 168871 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201479 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 171572 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201491 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2013 | KUM | 168872 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1427521401 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215430 | skull; asr; tiss; unknown tissue |
| 1427521434 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215438 | skull; asr; tiss; unknown tissue |
| 1427521439 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215428 | skull; asr; tiss; unknown tissue |
| 1427521440 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215433 | skull; asr; tiss; unknown tissue |
| 1427521446 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215436 | skull; asr; tiss; unknown tissue |
| 1427521449 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215437 | skull; asr; tiss; unknown tissue |
| 1427521453 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215432 | skull; asr; tiss; unknown tissue |
| 1427521463 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215435 | skull; asr; tiss; unknown tissue |
| 1427521471 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215434 | skull; asr; tiss; unknown tissue |
| 1427521476 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215439 | skull; asr; tiss; unknown tissue |
| 1427523432 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215431 | skull; asr; tiss; unknown tissue |
| 1427523434 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus eloquens | kenya | 2012 | Mammals | 215429 | skull; asr; tiss; unknown tissue |
| 1805740343 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216411 | alc; tiss; unknown tissue |
| 1805740357 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216412 | skull; asr; tiss; unknown tissue |
| 1805740427 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2012 | Mammals | 216425 | skull; asr; tiss; unknown tissue |
| 1805740446 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216413 | skull; asr; tiss; unknown tissue |
| 1805740279 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2012 | Mammals | 216421 | alc; tiss; unknown tissue |
| 1805740292 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216418 | alc; tiss; unknown tissue |
| 1805740327 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216417 | alc; tiss; unknown tissue |
| 1805740331 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2012 | Mammals | 216423 | alc; tiss; unknown tissue |
| 1805740340 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216416 | skull; asr; tiss; unknown tissue |
| 1805740366 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2012 | Mammals | 216420 | alc; tiss; unknown tissue |
| 1805740369 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216414 | alc; tiss; unknown tissue |
| 1805740380 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2012 | Mammals | 216426 | skull; asr; tiss; unknown tissue |
| 1805740390 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2012 | Mammals | 216419 | skull; asr; tiss; unknown tissue |
| 1805740397 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2012 | Mammals | 216424 | skull; asr; tiss; unknown tissue |
| 1805740400 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2012 | Mammals | 216422 | skull; asr; tiss; unknown tissue |
| 1805740403 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216415 | skull; asr; tiss; unknown tissue |
| 1805740413 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216554 | skull; skel; tiss; unknown tissue |
| 1805740423 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2012 | Mammals | 216556 | skull; skel; tiss; unknown tissue |
| 1805740454 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216553 | skull; skel; tiss; unknown tissue |
| 1805740480 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216552 | skull; skel; tiss; unknown tissue |
| 1805740512 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216551 | skull; skel; tiss; unknown tissue |
| 1805740517 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2012 | Mammals | 216557 | skull; skel; tiss; unknown tissue |
| 1805740538 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 216555 | skull; skel; tiss; unknown tissue |
| 1805741298 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 218289 | skull; asr; tiss; unknown tissue |
| 1805741317 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 218292 | alc; tiss; unknown tissue |
| 1805741340 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 218291 | skull; asr; tiss; unknown tissue |
| 1805741345 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 218288 | alc; tiss; unknown tissue |
| 1805741349 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 218290 | alc; tiss; unknown tissue |
| 1805741356 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 218293 | skull; asr; tiss; unknown tissue |
| 1805741433 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 218484 | skull; skel; tiss; unknown tissue |
| 1805741438 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2012 | Mammals | 218485 | skull; skel; tiss; unknown tissue |
| 1092708564 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168733 | tissue; tissue preservation - frozen, etoh |
| 1092708575 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168731 | tissue; tissue preservation - frozen, etoh |
| 1092708599 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168732 | tissue; tissue preservation - frozen, etoh |
| 1092708607 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168754 | tissue; tissue preservation - frozen, etoh |
| 1092708611 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168757 | tissue; tissue preservation - frozen, etoh |
| 1092708622 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168737 | tissue; tissue preservation - frozen, etoh |
| 1092708646 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168753 | tissue; tissue preservation - frozen, etoh |
| 1805740614 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2012 | Mammals | 218202 | skull; asr; tiss; unknown tissue |
| 1805740615 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2012 | Mammals | 218201 | skull; asr; tiss; unknown tissue |
| 1141846999 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168645 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141847005 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168494 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1141847008 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168428 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273562 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168460 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273570 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168484 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273572 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168649 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273574 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168462 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273575 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168435 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273577 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168434 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273578 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168463 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273581 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168436 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273583 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168485 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273587 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168437 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273593 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2012 | KUM | 168498 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273594 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168439 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273612 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168661 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273617 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168470 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273619 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168652 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273627 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168472 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273631 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168471 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273633 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168502 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273637 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168450 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273640 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168503 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1990798531 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | congo, the democratic republic of the | 2012 | Mammals | 219475 | skull; asr; tiss; liver (frozen) |
| 1990799929 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | congo, the democratic republic of the | 2012 | Mammals | 219476 | skull; asr; tiss; liver (frozen) |
| 4857983241 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus virgo | philippines | 2012 | TTU-M | 113743 | whole fluid&#124;tissue(s) |
| 1234273742 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168632 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1234273751 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168446 | tissue tissue unspecified; tissue preservation - ethanol, etoh complete |
| 1092708494 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168513 | tissue unspecified; tissue preservation - frozen, etoh complete |
| 1092708503 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168515 | tissue; tissue preservation - frozen, etoh |
| 1092708511 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168512 | tissue unspecified; tissue preservation - frozen, etoh complete |
| 1092708516 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168507 | tissue unspecified; tissue preservation - frozen, etoh complete |
| 1092708520 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168514 | tissue; tissue preservation - frozen, etoh |
| 1092708553 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2012 | KUM | 168666 | tissue; tissue preservation - frozen, etoh |
| 1427519943 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220161 | skull; asr; tiss; unknown tissue |
| 1427523073 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220155 | skull; asr; tiss; unknown tissue |
| 1427523126 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220156 | skull; asr; tiss; unknown tissue |
| 1427523137 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220157 | skull; asr; tiss; unknown tissue |
| 1092708523 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168543 | tissue; tissue preservation - frozen, etoh |
| 1092708527 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168540 | tissue; tissue preservation - frozen, etoh |
| 1092708530 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2012 | KUM | 168538 | tissue; tissue preservation - frozen, etoh |
| 1092708531 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2012 | KUM | 168531 | tissue; tissue preservation - frozen, etoh |
| 1092708540 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2012 | KUM | 168523 | tissue; tissue preservation - frozen, etoh |
| 1092708545 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2012 | KUM | 168539 | tissue; tissue preservation - frozen, etoh |
| 1092708551 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168541 | tissue; tissue preservation - frozen, etoh |
| 1092708561 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2012 | KUM | 168542 | tissue; tissue preservation - frozen, etoh |
| 1092708585 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2012 | KUM | 168668 | tissue; tissue preservation - frozen, etoh |
| 4857983242 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus philippinensis | philippines | 2012 | TTU-M | 113747 | whole fluid&#124;tissue(s) |
| 1427519863 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220964 | skull; asr; tiss; unknown tissue |
| 1427520192 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | kenya | 2012 | Mammals | 220960 | skull; asr; tiss; unknown tissue |
| 1427520254 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | kenya | 2012 | Mammals | 220961 | alc; tiss; unknown tissue |
| 1427520402 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220965 | skull; asr; tiss; unknown tissue |
| 1427520454 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220966 | skull; asr; tiss; unknown tissue |
| 1427520466 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220967 | alc; tiss; unknown tissue |
| 1427523053 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | kenya | 2012 | Mammals | 220962 | skull; asr; tiss; unknown tissue |
| 1427523423 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2012 | Mammals | 220969 | skull; asr; tiss; unknown tissue |
| 1805739963 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214234 | skull; asr; tiss; unknown tissue |
| 1805741264 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214236 | alc; tiss; unknown tissue |
| 1805741265 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214359 | skull; skel; tiss; unknown tissue |
| 1805741279 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214356 | skull; skel; tiss; unknown tissue |
| 1805741281 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214237 | skull; asr; tiss; unknown tissue |
| 1805741300 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214358 | skull; skel; tiss; unknown tissue |
| 1805741302 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214235 | alc; tiss; unknown tissue |
| 1805741330 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214357 | skull; skel; tiss; unknown tissue |
| 1305201209 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168227 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201218 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168204 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201231 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168228 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201252 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168229 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201255 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168235 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201256 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168238 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201268 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168253 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201273 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168270 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201276 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168230 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201277 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168236 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201295 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168271 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201300 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168231 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201301 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168237 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201322 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168232 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201337 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168267 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201339 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168217 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201345 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168226 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201347 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168233 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201366 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168218 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1702720774 | 830eb5d0-f762-11e1-a439-00145eb45e9a | uwbm | manis | manis javanica | singapore | 2011 | Mammalogy | uwbm:mamm:82626 | skeleton; skin, study; tissue (frozen) |
| 1805739674 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214023 | skull; asr; tiss; unknown tissue |
| 1805739687 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214019 | skull; asr; tiss; unknown tissue |
| 1805739695 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214039 | alc; tiss; unknown tissue |
| 1805739704 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214033 | alc; tiss; unknown tissue |
| 1805739705 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214040 | alc; tiss; unknown tissue |
| 1805739708 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214036 | skull; asr; tiss; unknown tissue |
| 1805739714 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214026 | skull; asr; tiss; unknown tissue |
| 1805739716 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214021 | skull; asr; tiss; unknown tissue |
| 1805739720 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214043 | alc; tiss; unknown tissue |
| 1805739722 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214025 | skull; asr; tiss; unknown tissue |
| 1805739723 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214027 | skull; asr; tiss; unknown tissue |
| 1805739725 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214064 | skull; asr; tiss; unknown tissue |
| 1805739726 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214073 | skull; asr; tiss; unknown tissue |
| 1805739727 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214062 | skull; asr; tiss; unknown tissue |
| 1805739728 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214063 | skull; asr; tiss; unknown tissue |
| 1805739729 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214066 | skull; asr; tiss; unknown tissue |
| 1805739731 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214032 | alc; tiss; unknown tissue |
| 1805739732 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214028 | alc; tiss; unknown tissue |
| 1805739734 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214060 | alc; tiss; unknown tissue |
| 1805739735 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214041 | alc; tiss; unknown tissue |
| 1805739736 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214075 | skull; asr; tiss; unknown tissue |
| 1805739737 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214037 | skull; asr; tiss; unknown tissue |
| 1805739738 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214038 | alc; tiss; unknown tissue |
| 1805739740 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214031 | alc; tiss; unknown tissue |
| 1805739748 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214081 | alc; tiss; unknown tissue |
| 1805739749 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214035 | skull; asr; tiss; unknown tissue |
| 1805739750 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214070 | skull; asr; tiss; unknown tissue |
| 1805739751 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214022 | skull; asr; tiss; unknown tissue |
| 1805739753 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214086 | skull; asr; tiss; unknown tissue |
| 1805739754 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214084 | alc; tiss; unknown tissue |
| 1805739755 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214091 | alc; tiss; unknown tissue |
| 1805739757 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214024 | skull; asr; tiss; unknown tissue |
| 1805739758 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2011 | Mammals | 214059 | skull; asr; tiss; unknown tissue |
| 1805739760 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2011 | Mammals | 214058 | skull; asr; tiss; unknown tissue |
| 1805739761 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214077 | alc; tiss; unknown tissue |
| 1805739763 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214074 | skull; asr; tiss; unknown tissue |
| 1805739765 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214067 | skull; asr; tiss; unknown tissue |
| 1805739768 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214069 | skull; asr; tiss; unknown tissue |
| 1805739769 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2011 | Mammals | 214057 | skull; asr; tiss; unknown tissue |
| 1805739771 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214020 | skull; asr; tiss; unknown tissue |
| 1805739772 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214076 | skull; asr; tiss; unknown tissue |
| 1805739776 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214068 | alc; tiss; unknown tissue |
| 1805739781 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214071 | skull; asr; tiss; unknown tissue |
| 1805739783 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214083 | alc; tiss; unknown tissue |
| 1805739788 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214080 | alc; tiss; unknown tissue |
| 1805739790 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214088 | skull; asr; tiss; unknown tissue |
| 1805739791 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2011 | Mammals | 214055 | alc; tiss; unknown tissue |
| 1805739793 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214044 | alc; tiss; unknown tissue |
| 1805739796 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214029 | alc; tiss; unknown tissue |
| 1805739797 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214090 | skull; asr; tiss; unknown tissue |
| 1805739798 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214079 | alc; tiss; unknown tissue |
| 1805739800 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214089 | skull; asr; tiss; unknown tissue |
| 1805739803 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214042 | alc; tiss; unknown tissue |
| 1805739807 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214072 | skull; asr; tiss; unknown tissue |
| 1805739817 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214061 | alc; tiss; unknown tissue |
| 1805739818 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214030 | alc; tiss; unknown tissue |
| 1805739824 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214085 | skull; asr; tiss; unknown tissue |
| 1805739827 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2011 | Mammals | 214056 | alc; tiss; unknown tissue |
| 1805739836 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214065 | skull; asr; tiss; unknown tissue |
| 1805739839 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214082 | alc; tiss; unknown tissue |
| 1805739848 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214078 | alc; tiss; unknown tissue |
| 1805739853 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 214087 | skull; asr; tiss; unknown tissue |
| 1805739968 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214434 | skull; skel; tiss; unknown tissue |
| 1805740015 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214442 | skull; skel; tiss; unknown tissue |
| 1805740027 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214435 | skull; skel; tiss; unknown tissue |
| 1805740032 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2011 | Mammals | 214438 | skull; skel; tiss; unknown tissue |
| 1805740045 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 214441 | skull; skel; tiss; unknown tissue |
| 1805740050 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214431 | skull; skel; tiss; unknown tissue |
| 1805740053 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214432 | skull; skel; tiss; unknown tissue |
| 1805740057 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214433 | skull; skel; tiss; unknown tissue |
| 1805740079 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2011 | Mammals | 214437 | skull; skel; tiss; unknown tissue |
| 1805740085 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2011 | Mammals | 214430 | skull; skel; tiss; unknown tissue |
| 1805740112 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2011 | Mammals | 214436 | skull; skel; tiss; unknown tissue |
| 1805740123 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 216182 | skull; skel; tiss; unknown tissue |
| 1805740138 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 216181 | skull; skel; tiss; unknown tissue |
| 1805740155 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 216179 | skull; skel; tiss; unknown tissue |
| 1805740166 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 216183 | skull; skel; tiss; unknown tissue |
| 1805740167 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2011 | Mammals | 216180 | skull; skel; tiss; unknown tissue |
| 1805740168 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 216185 | skull; skel; tiss; unknown tissue |
| 1805740184 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2011 | Mammals | 216184 | skull; skel; tiss; unknown tissue |
| 1805740989 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214439 | skull; skel; tiss; unknown tissue |
| 1805741006 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2011 | Mammals | 214440 | skull; skel; tiss; unknown tissue |
| 1092708642 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168102 | tissue; tissue preservation - frozen, etoh |
| 1092708670 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168104 | tissue; tissue preservation - frozen, etoh |
| 1092708681 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168108 | tissue; tissue preservation - frozen, skull, etoh |
| 1092708682 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168099 | tissue; tissue preservation - frozen, etoh |
| 1092708693 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168106 | tissue; tissue preservation - frozen, etoh |
| 1092708715 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168132 | tissue; tissue preservation - frozen, skull, etoh |
| 1092708724 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus | philippines | 2011 | KUM | 168796 | tissue; tissue preservation - frozen, skeleton, skull |
| 1092708726 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168131 | tissue; tissue preservation - frozen, skull, etoh |
| 1092708729 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus | philippines | 2011 | KUM | 168128 | tissue; tissue preservation - frozen, etoh |
| 1092708730 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2011 | KUM | 168143 | tissue; tissue preservation - frozen, etoh |
| 1092708734 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168126 | tissue; tissue preservation - frozen, etoh |
| 1092708739 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168127 | tissue; tissue preservation - frozen, skull, etoh |
| 1092708740 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168133 | tissue; tissue preservation - frozen, skull, etoh |
| 1092708747 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168130 | tissue; tissue preservation - frozen, etoh |
| 1092708749 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus | philippines | 2011 | KUM | 168129 | tissue; tissue preservation - frozen, skull, etoh |
| 1092708767 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus inops | philippines | 2011 | KUM | 168137 | tissue; tissue preservation - frozen, etoh |
| 1305201315 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2011 | KUM | 168245 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1805733876 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | tanzania, united republic of | 2011 | Mammals | 219054 | skull; asr; tiss; liver (frozen); muscle |
| 1805733881 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | tanzania, united republic of | 2011 | Mammals | 219055 | skull; asr; tiss; liver, muscle (frozen); |
| 1805734028 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | tanzania, united republic of | 2011 | Mammals | 219240 | skin; skull; skel; tiss; liver (frozen) |
| 4857900193 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus rufus | philippines | 2011 | TTU-M | 113742 | whole fluid&#124;tissue(s) |
| 1427521422 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216621 | skull; asr; tiss; unknown tissue |
| 1427521423 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216623 | skull; asr; tiss; unknown tissue |
| 1427521424 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216620 | skull; asr; tiss; unknown tissue |
| 1427521433 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216614 | skull; asr; tiss; unknown tissue |
| 1427521435 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216615 | skull; asr; tiss; unknown tissue |
| 1427521437 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216616 | skull; asr; tiss; unknown tissue |
| 1427521438 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216624 | skull; asr; tiss; unknown tissue |
| 1427521450 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216612 | skull; asr; tiss; unknown tissue |
| 1427521451 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216619 | skull; asr; tiss; unknown tissue |
| 1427521452 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216613 | skull; asr; tiss; unknown tissue |
| 1427521454 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216594 | skull; asr; tiss; unknown tissue |
| 1427521456 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216622 | skull; asr; tiss; unknown tissue |
| 1427521457 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216618 | skull; asr; tiss; unknown tissue |
| 1427521459 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2011 | Mammals | 216627 | skull; asr; tiss; unknown tissue |
| 1427521460 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216625 | skull; asr; tiss; unknown tissue |
| 1427521467 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216617 | skull; asr; tiss; unknown tissue |
| 1427521470 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216603 | skull; asr; tiss; unknown tissue |
| 1427521472 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216606 | skull; asr; tiss; unknown tissue |
| 1427521480 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216600 | skull; asr; tiss; unknown tissue |
| 1427521486 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216598 | skull; asr; tiss; unknown tissue |
| 1427521488 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216601 | skull; asr; tiss; unknown tissue |
| 1427521491 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216596 | skull; asr; tiss; unknown tissue |
| 1427521494 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216610 | skull; asr; tiss; unknown tissue |
| 1427521497 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216597 | skull; asr; tiss; unknown tissue |
| 1427521500 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216602 | skull; asr; tiss; unknown tissue |
| 1427521504 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216593 | skull; asr; tiss; unknown tissue |
| 1427521508 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216595 | skull; asr; tiss; unknown tissue |
| 1427521509 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216607 | skull; asr; tiss; unknown tissue |
| 1427521513 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216599 | skull; asr; tiss; unknown tissue |
| 1427521514 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216608 | skull; asr; tiss; unknown tissue |
| 1427521517 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216609 | skull; asr; tiss; unknown tissue |
| 1427521523 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216605 | skull; asr; tiss; unknown tissue |
| 1427521525 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216611 | skull; asr; tiss; unknown tissue |
| 1427521527 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216591 | skull; asr; tiss; unknown tissue |
| 1427521530 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2011 | Mammals | 216604 | skull; asr; tiss; unknown tissue |
| 1805726131 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214706 | skull; asr; tiss; unknown tissue |
| 1805726134 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214715 | skull; asr; tiss; unknown tissue |
| 1805726147 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214709 | alc; tiss; unknown tissue |
| 1805726148 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214718 | alc; tiss; unknown tissue |
| 1805726152 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214712 | alc; tiss; unknown tissue |
| 1805726153 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214707 | alc; tiss; unknown tissue |
| 1805726157 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214714 | skull; asr; tiss; unknown tissue |
| 1805726159 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214713 | skull; asr; tiss; unknown tissue |
| 1805726160 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214710 | skull; asr; tiss; unknown tissue |
| 1805726175 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214719 | skull; asr; tiss; unknown tissue |
| 1805726182 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214711 | skull; asr; tiss; unknown tissue |
| 1805726189 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214708 | skull; asr; tiss; unknown tissue |
| 1805726190 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | mozambique | 2011 | Mammals | 214720 | skull; asr; tiss; unknown tissue |
| 1805726192 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214716 | alc; tiss; unknown tissue |
| 1805726198 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | mozambique | 2011 | Mammals | 214717 | alc; tiss; unknown tissue |
| 1805733845 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | tanzania, united republic of | 2011 | Mammals | 219058 | alc; tiss; liver (frozen) |
| 1805733872 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | tanzania, united republic of | 2011 | Mammals | 219060 | skull; asr; tiss; liver, muscle, heart (frozen); |
| 1805733874 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | tanzania, united republic of | 2011 | Mammals | 219064 | skull; asr; tiss; liver, muscle (frozen); |
| 1805733886 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | tanzania, united republic of | 2011 | Mammals | 219063 | skull; asr; tiss; liver, muscle (frozen); |
| 1805733910 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | tanzania, united republic of | 2011 | Mammals | 219061 | skull; asr; tiss; liver, muscle (frozen); |
| 1805733939 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | tanzania, united republic of | 2011 | Mammals | 219057 | skull; asr; tiss; liver, muscle (frozen); |
| 1805733952 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | tanzania, united republic of | 2011 | Mammals | 219059 | skull; asr; tiss; liver (frozen) |
| 1805733954 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | tanzania, united republic of | 2011 | Mammals | 219056 | skull; asr; tiss; liver, muscle (frozen); |
| 1805734000 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | tanzania, united republic of | 2011 | Mammals | 219062 | skull; asr; tiss; liver, muscle (frozen); |
| 1305201235 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168318 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201250 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168314 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201259 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168319 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201335 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus philippinensis | philippines | 2011 | KUM | 168317 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201344 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168330 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201356 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168328 | tissue tissue unspecified; tissue preservation - frozen, etoh complete, skull complete |
| 1305201381 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168329 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201389 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168790 | tissue tissue unspecified; tissue preservation - frozen, skeleton complete, skull complete |
| 1305201397 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2011 | KUM | 168795 | tissue tissue unspecified; tissue preservation - frozen, skeleton complete, skull complete |
| 4857915440 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus macrotis | philippines | 2011 | TTU-M | 113733 | whole fluid&#124;tissue(s) |
| 4857915441 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus philippinensis | philippines | 2011 | TTU-M | 113737 | whole fluid&#124;tissue(s) |
| 4857983238 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus arcuatus | philippines | 2011 | TTU-M | 113728 | whole fluid&#124;tissue(s) |
| 4857987038 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus philippinensis | philippines | 2011 | TTU-M | 113738 | whole fluid&#124;tissue(s) |
| 1305201318 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2011 | KUM | 168340 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201340 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2011 | KUM | 168332 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201341 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2011 | KUM | 168341 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201350 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2011 | KUM | 168345 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201374 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2011 | KUM | 168359 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1305201393 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2011 | KUM | 168792 | tissue tissue unspecified; tissue preservation - frozen, skeleton complete, skull complete |
| 1305201404 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2011 | KUM | 168793 | tissue tissue unspecified; tissue preservation - frozen, skeleton complete, skull complete |
| 1305201407 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2011 | KUM | 168339 | tissue tissue unspecified; tissue preservation - frozen, etoh complete |
| 1702720726 | 830eb5d0-f762-11e1-a439-00145eb45e9a | uwbm | manis | manis javanica | singapore | 2010 | Mammalogy | uwbm:mamm:82629 | head (formalin-fixed&#124;ethanol 70%); skeleton; skin, study; tissue (frozen) |
| 1805739160 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2010 | Mammals | 208899 | alc; tiss; unknown tissue |
| 1805739183 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208915 | alc; tiss; unknown tissue |
| 1805739191 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2010 | Mammals | 208905 | skull; asr; tiss; unknown tissue |
| 1805739209 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208936 | skull; asr; tiss; unknown tissue |
| 1805739210 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208919 | alc; tiss; unknown tissue |
| 1805739213 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2010 | Mammals | 208902 | alc; tiss; unknown tissue |
| 1805739216 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208938 | alc; tiss; unknown tissue |
| 1805739217 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2010 | Mammals | 208904 | alc; tiss; unknown tissue |
| 1805739225 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208911 | skull; asr; tiss; unknown tissue |
| 1805739227 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208916 | alc; tiss; unknown tissue |
| 1805739232 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208917 | alc; tiss; unknown tissue |
| 1805739233 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2010 | Mammals | 208908 | alc; tiss; unknown tissue |
| 1805739236 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2010 | Mammals | 208901 | alc; tiss; unknown tissue |
| 1805739237 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208928 | skull; asr; tiss; unknown tissue |
| 1805739240 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208921 | skull; asr; tiss; unknown tissue |
| 1805739248 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2010 | Mammals | 208903 | skull; asr; tiss; unknown tissue |
| 1805739250 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208925 | alc; tiss; unknown tissue |
| 1805739251 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208937 | skull; asr; tiss; unknown tissue |
| 1805739252 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208940 | alc; tiss; unknown tissue |
| 1805739254 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208935 | skull; asr; tiss; unknown tissue |
| 1805739256 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208929 | alc; tiss; unknown tissue |
| 1805739257 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208924 | skull; asr; tiss; unknown tissue |
| 1805739259 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208914 | alc; tiss; unknown tissue |
| 1805739260 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208944 | alc; tiss; unknown tissue |
| 1805739263 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208918 | skull; asr; tiss; unknown tissue |
| 1805739264 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208913 | skull; asr; tiss; unknown tissue |
| 1805739267 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208932 | alc; tiss; unknown tissue |
| 1805739270 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208927 | alc; tiss; unknown tissue |
| 1805739271 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2010 | Mammals | 208906 | alc; tiss; unknown tissue |
| 1805739276 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208922 | skull; asr; tiss; unknown tissue |
| 1805739277 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208909 | alc; tiss; unknown tissue |
| 1805739278 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208910 | alc; tiss; unknown tissue |
| 1805739283 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208934 | skull; asr; tiss; unknown tissue |
| 1805739287 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208943 | skull; asr; tiss; unknown tissue |
| 1805739289 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208920 | alc; tiss; unknown tissue |
| 1805739290 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2010 | Mammals | 208907 | skull; asr; tiss; unknown tissue |
| 1805739292 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208912 | skull; asr; tiss; unknown tissue |
| 1805739293 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208931 | alc; tiss; unknown tissue |
| 1805739303 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208933 | alc; tiss; unknown tissue |
| 1805739304 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208930 | alc; tiss; unknown tissue |
| 1805739307 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2010 | Mammals | 208900 | alc; tiss; unknown tissue |
| 1805739310 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208942 | alc; tiss; unknown tissue |
| 1805739311 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208939 | skull; asr; tiss; unknown tissue |
| 1805739317 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208941 | skull; asr; tiss; unknown tissue |
| 1805739318 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208923 | skull; asr; tiss; unknown tissue |
| 1805739325 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 208926 | alc; tiss; unknown tissue |
| 1805739089 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2010 | Mammals | 208776 | skull; asr; tiss; unknown tissue |
| 1805739100 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2010 | Mammals | 208779 | skull; asr; tiss; unknown tissue |
| 1805739117 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2010 | Mammals | 208777 | alc; tiss; unknown tissue |
| 1805739127 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2010 | Mammals | 208780 | alc; tiss; unknown tissue |
| 1805739200 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2010 | Mammals | 208778 | alc; tiss; unknown tissue |
| 1805738853 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2010 | Mammals | 209351 | alc; tiss; unknown tissue |
| 1805738856 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209379 | alc; tiss; unknown tissue |
| 1805738865 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209383 | alc; tiss; unknown tissue |
| 1805738874 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209380 | alc; tiss; unknown tissue |
| 1805738886 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209381 | alc; tiss; unknown tissue |
| 1805738907 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209382 | alc; tiss; unknown tissue |
| 1805741164 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209376 | skull; asr; tiss; unknown tissue |
| 1805741191 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2010 | Mammals | 209352 | alc; tiss; unknown tissue |
| 1805741198 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209373 | skull; asr; tiss; unknown tissue |
| 1805741201 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209372 | alc; tiss; unknown tissue |
| 1805741222 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209374 | skull; asr; tiss; unknown tissue |
| 1805741238 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209377 | skull; asr; tiss; unknown tissue |
| 1805741251 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2010 | Mammals | 209378 | skull; asr; tiss; unknown tissue |
| 1805738191 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2010 | Mammals | 209307 | alc; tiss; unknown tissue |
| 1805738209 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2010 | Mammals | 209308 | skull; asr; tiss; unknown tissue |
| 1805738255 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2010 | Mammals | 209309 | skull; asr; tiss; unknown tissue |
| 1805742309 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209601 | skull; asr; tiss; unknown tissue |
| 1805742319 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2010 | Mammals | 209611 | skull; asr; tiss; unknown tissue |
| 1805742350 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209606 | skull; asr; tiss; unknown tissue |
| 1805742367 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209603 | skull; asr; tiss; unknown tissue |
| 1805742376 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209602 | skull; asr; tiss; unknown tissue |
| 1805742378 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209612 | skull; asr; tiss; unknown tissue |
| 1805742380 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209605 | skull; asr; tiss; unknown tissue |
| 1805742381 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209609 | skull; asr; tiss; unknown tissue |
| 1805742388 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209610 | alc; tiss; unknown tissue |
| 1805742399 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209608 | skull; asr; tiss; unknown tissue |
| 1805742400 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209613 | skull; asr; tiss; unknown tissue |
| 1805742414 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209604 | skull; asr; tiss; unknown tissue |
| 1805742433 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2010 | Mammals | 209607 | skull; asr; tiss; unknown tissue |
| 1702720730 | 830eb5d0-f762-11e1-a439-00145eb45e9a | uwbm | manis | manis javanica | singapore | 2010 | Mammalogy | uwbm:mamm:82627 | tissue (frozen) |
| 1234273767 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2010 | KUM | 168379 | tissue tissue unspecified; tissue preservation - unknown, etoh complete |
| 1990798149 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus deckenii | mozambique | 2010 | Mammals | 213623 | skull; asr; tiss; unknown tissue |
| 1990798242 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus deckenii | mozambique | 2010 | Mammals | 213624 | skull; asr; tiss; unknown tissue |
| 3027968620 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus euryotis | papua new guinea | 2009 | MAMM | NA | tissue & parts |
| 3027997275 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus euryotis | papua new guinea | 2009 | MAMM | NA | tissue & parts |
| 1805742160 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205995 | alc; tiss; unknown tissue |
| 1805742168 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205996 | skull; asr; tiss; unknown tissue |
| 1805742184 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205998 | skull; asr; tiss; unknown tissue |
| 1805742204 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 206004 | alc; tiss; unknown tissue |
| 1805742211 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205997 | alc; tiss; unknown tissue |
| 1805742213 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205999 | skull; asr; tiss; unknown tissue |
| 1805738257 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205402 | skull; asr; tiss; unknown tissue |
| 1805738258 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205398 | skull; asr; tiss; unknown tissue |
| 1805738274 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205396 | alc; tiss; unknown tissue |
| 1805738275 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205397 | skull; asr; tiss; unknown tissue |
| 1805738289 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205407 | skull; asr; tiss; unknown tissue |
| 1805738290 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205392 | skull; asr; tiss; unknown tissue |
| 1805738294 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205399 | alc; tiss; unknown tissue |
| 1805738295 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205401 | alc; tiss; unknown tissue |
| 1805738299 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205400 | skull; asr; tiss; unknown tissue |
| 1805738305 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205391 | skull; asr; tiss; unknown tissue |
| 1805738308 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205393 | skull; asr; tiss; unknown tissue |
| 1805738320 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205395 | skull; asr; tiss; unknown tissue |
| 1805738326 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205390 | skull; asr; tiss; unknown tissue |
| 1805738327 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205405 | skull; asr; tiss; unknown tissue |
| 1805738335 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205394 | skull; asr; tiss; unknown tissue |
| 1805738347 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205406 | alc; tiss; unknown tissue |
| 1805738356 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205404 | skull; asr; tiss; unknown tissue |
| 1805738384 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205403 | alc; tiss; unknown tissue |
| 1805738434 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205573 | alc; tiss; unknown tissue |
| 1805738439 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205567 | skull; asr; tiss; unknown tissue |
| 1805738440 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205571 | alc; tiss; unknown tissue |
| 1805738446 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205575 | skull; asr; tiss; unknown tissue |
| 1805738453 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205581 | skull; asr; tiss; unknown tissue |
| 1805738455 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205577 | alc; tiss; unknown tissue |
| 1805738456 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205566 | skull; asr; tiss; unknown tissue |
| 1805738461 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2009 | Mammals | 205584 | skull; asr; tiss; unknown tissue |
| 1805738464 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205593 | skull; asr; tiss; unknown tissue |
| 1805738466 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205598 | skull; asr; tiss; unknown tissue |
| 1805738471 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205587 | alc; tiss; unknown tissue |
| 1805738472 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205565 | skull; asr; tiss; unknown tissue |
| 1805738473 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205596 | alc; tiss; unknown tissue |
| 1805738475 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205568 | skull; asr; tiss; unknown tissue |
| 1805738477 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205582 | skull; asr; tiss; unknown tissue |
| 1805738479 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205590 | skull; asr; tiss; unknown tissue |
| 1805738482 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205599 | alc; tiss; unknown tissue |
| 1805738484 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205616 | alc; tiss; unknown tissue |
| 1805738485 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205607 | skull; asr; tiss; unknown tissue |
| 1805738488 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205621 | skull; asr; tiss; unknown tissue |
| 1805738489 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205605 | skull; asr; tiss; unknown tissue |
| 1805738490 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205570 | alc; tiss; unknown tissue |
| 1805738491 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205585 | alc; tiss; unknown tissue |
| 1805738492 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205609 | skull; asr; tiss; unknown tissue |
| 1805738493 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205569 | alc; tiss; unknown tissue |
| 1805738495 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205620 | skull; asr; tiss; unknown tissue |
| 1805738497 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205588 | skull; asr; tiss; unknown tissue |
| 1805738498 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205574 | alc; tiss; unknown tissue |
| 1805738499 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2009 | Mammals | 205583 | skull; asr; tiss; unknown tissue |
| 1805738500 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205615 | skull; asr; tiss; unknown tissue |
| 1805738501 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205586 | skull; asr; tiss; unknown tissue |
| 1805738502 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205591 | skull; asr; tiss; unknown tissue |
| 1805738503 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205564 | skull; asr; tiss; unknown tissue |
| 1805738504 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205592 | alc; tiss; unknown tissue |
| 1805738505 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205617 | alc; tiss; unknown tissue |
| 1805738506 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205580 | alc; tiss; unknown tissue |
| 1805738508 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205601 | skull; asr; tiss; unknown tissue |
| 1805738509 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205595 | alc; tiss; unknown tissue |
| 1805738510 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205645 | skull; asr; tiss; unknown tissue |
| 1805738511 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205603 | skull; asr; tiss; unknown tissue |
| 1805738512 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205641 | skull; asr; tiss; unknown tissue |
| 1805738513 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205614 | alc; tiss; unknown tissue |
| 1805738514 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205589 | alc; tiss; unknown tissue |
| 1805738515 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205626 | skull; asr; tiss; unknown tissue |
| 1805738516 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205640 | alc; tiss; unknown tissue |
| 1805738517 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205628 | alc; tiss; unknown tissue |
| 1805738518 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205578 | alc; tiss; unknown tissue |
| 1805738519 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205644 | skull; asr; tiss; unknown tissue |
| 1805738520 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205613 | alc; tiss; unknown tissue |
| 1805738521 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205576 | alc; tiss; unknown tissue |
| 1805738522 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205600 | alc; tiss; unknown tissue |
| 1805738523 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205636 | skull; asr; tiss; unknown tissue |
| 1805738524 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205612 | skull; asr; tiss; unknown tissue |
| 1805738525 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205594 | skull; asr; tiss; unknown tissue |
| 1805738526 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205572 | alc; tiss; unknown tissue |
| 1805738527 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205611 | alc; tiss; unknown tissue |
| 1805738528 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205618 | skull; asr; tiss; unknown tissue |
| 1805738529 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205608 | alc; tiss; unknown tissue |
| 1805738530 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205633 | skull; asr; tiss; unknown tissue |
| 1805738532 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205647 | alc; tiss; unknown tissue |
| 1805738535 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205637 | skull; asr; tiss; unknown tissue |
| 1805738537 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205638 | skull; asr; tiss; unknown tissue |
| 1805738538 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205602 | skull; asr; tiss; unknown tissue |
| 1805738539 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2009 | Mammals | 205652 | alc; tiss; unknown tissue |
| 1805738540 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205639 | alc; tiss; unknown tissue |
| 1805738541 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205604 | skull; asr; tiss; unknown tissue |
| 1805738542 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205619 | alc; tiss; unknown tissue |
| 1805738543 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205625 | alc; tiss; unknown tissue |
| 1805738544 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205643 | alc; tiss; unknown tissue |
| 1805738545 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205631 | skull; asr; tiss; unknown tissue |
| 1805738547 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205630 | alc; tiss; unknown tissue |
| 1805738548 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205597 | alc; tiss; unknown tissue |
| 1805738549 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205629 | alc; tiss; unknown tissue |
| 1805738550 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205635 | alc; tiss; unknown tissue |
| 1805738551 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205634 | skull; asr; tiss; unknown tissue |
| 1805738552 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205606 | alc; tiss; unknown tissue |
| 1805738553 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205622 | skull; asr; tiss; unknown tissue |
| 1805738559 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205650 | skull; asr; tiss; unknown tissue |
| 1805738563 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205624 | skull; asr; tiss; unknown tissue |
| 1805738564 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205651 | alc; tiss; unknown tissue |
| 1805738571 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205627 | alc; tiss; unknown tissue |
| 1805738572 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205623 | alc; tiss; unknown tissue |
| 1805738576 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2009 | Mammals | 205653 | skull; asr; tiss; unknown tissue |
| 1805738577 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205632 | skull; asr; tiss; unknown tissue |
| 1805738578 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205646 | skull; asr; tiss; unknown tissue |
| 1805738587 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205649 | skull; asr; tiss; unknown tissue |
| 1805738590 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205648 | alc; tiss; unknown tissue |
| 1805738594 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2009 | Mammals | 205654 | skull; asr; tiss; unknown tissue |
| 1805738597 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205579 | alc; tiss; unknown tissue |
| 1805738619 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205610 | alc; tiss; unknown tissue |
| 1805738642 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205642 | skull; asr; tiss; unknown tissue |
| 1805738741 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206352 | skull; skel; tiss; unknown tissue |
| 1805738748 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206370 | skull; skel; tiss; unknown tissue |
| 1805738750 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206368 | skull; skel; tiss; unknown tissue |
| 1805738751 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206354 | skull; skel; tiss; unknown tissue |
| 1805738753 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206365 | skull; skel; tiss; unknown tissue |
| 1805738754 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206376 | skull; skel; tiss; unknown tissue |
| 1805738767 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206387 | skull; skel; tiss; unknown tissue |
| 1805738768 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206369 | skull; skel; tiss; unknown tissue |
| 1805738769 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206351 | skull; skel; tiss; unknown tissue |
| 1805738770 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206371 | skull; skel; tiss; unknown tissue |
| 1805738771 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206378 | skull; skel; tiss; unknown tissue |
| 1805738772 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206377 | skull; skel; tiss; unknown tissue |
| 1805738773 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206394 | skull; skel; tiss; unknown tissue |
| 1805738774 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206395 | skull; skel; tiss; unknown tissue |
| 1805738775 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206380 | skull; skel; tiss; unknown tissue |
| 1805738777 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206350 | skull; skel; tiss; unknown tissue |
| 1805738778 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206362 | skull; skel; tiss; unknown tissue |
| 1805738780 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206349 | skull; skel; tiss; unknown tissue |
| 1805738781 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206391 | skull; skel; tiss; unknown tissue |
| 1805738782 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206385 | skull; skel; tiss; unknown tissue |
| 1805738785 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206388 | skull; skel; tiss; unknown tissue |
| 1805738786 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206401 | skull; skel; tiss; unknown tissue |
| 1805738787 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206367 | skull; skel; tiss; unknown tissue |
| 1805738788 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206373 | skull; skel; tiss; unknown tissue |
| 1805738789 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206353 | skull; skel; tiss; unknown tissue |
| 1805738790 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206389 | skull; skel; tiss; unknown tissue |
| 1805738791 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206398 | skull; skel; tiss; unknown tissue |
| 1805738792 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206375 | skull; skel; tiss; unknown tissue |
| 1805738793 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206374 | skull; skel; tiss; unknown tissue |
| 1805738799 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206382 | skull; skel; tiss; unknown tissue |
| 1805738800 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206379 | skull; skel; tiss; unknown tissue |
| 1805738805 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206372 | skull; skel; tiss; unknown tissue |
| 1805738807 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206364 | skull; skel; tiss; unknown tissue |
| 1805738808 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206386 | skull; skel; tiss; unknown tissue |
| 1805738810 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206363 | skull; skel; tiss; unknown tissue |
| 1805738811 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206381 | skull; skel; tiss; unknown tissue |
| 1805738812 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206397 | skull; skel; tiss; unknown tissue |
| 1805738813 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206384 | skull; skel; tiss; unknown tissue |
| 1805738816 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206400 | skull; skel; tiss; unknown tissue |
| 1805738822 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206396 | skull; skel; tiss; unknown tissue |
| 1805738823 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206348 | skull; skel; tiss; unknown tissue |
| 1805738830 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206392 | skull; skel; tiss; unknown tissue |
| 1805738831 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206390 | skull; skel; tiss; unknown tissue |
| 1805738838 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206399 | skull; skel; tiss; unknown tissue |
| 1805738858 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 206383 | skull; skel; tiss; unknown tissue |
| 1805738863 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2009 | Mammals | 206366 | skull; skel; tiss; unknown tissue |
| 1805738888 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 206393 | skull; skel; tiss; unknown tissue |
| 1805742009 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205783 | skull; asr; tiss; unknown tissue |
| 1805742015 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205786 | skull; asr; tiss; unknown tissue |
| 1805742018 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205775 | skull; asr; tiss; unknown tissue |
| 1805742022 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205774 | skull; asr; tiss; unknown tissue |
| 1805742026 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205780 | skull; asr; tiss; unknown tissue |
| 1805742029 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205802 | skull; asr; tiss; unknown tissue |
| 1805742034 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205800 | skull; asr; tiss; unknown tissue |
| 1805742036 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205782 | skull; asr; tiss; unknown tissue |
| 1805742042 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205779 | skull; asr; tiss; unknown tissue |
| 1805742043 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205804 | skull; asr; tiss; unknown tissue |
| 1805742053 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205777 | skull; asr; tiss; unknown tissue |
| 1805742057 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205805 | skull; asr; tiss; unknown tissue |
| 1805742058 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205776 | skull; asr; tiss; unknown tissue |
| 1805742060 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205798 | skull; asr; tiss; unknown tissue |
| 1805742065 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205785 | skull; asr; tiss; unknown tissue |
| 1805742066 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205781 | skull; asr; tiss; unknown tissue |
| 1805742079 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205799 | skull; asr; tiss; unknown tissue |
| 1805742081 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205803 | skull; asr; tiss; unknown tissue |
| 1805742083 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205778 | skull; asr; tiss; unknown tissue |
| 1805742090 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205797 | skull; asr; tiss; unknown tissue |
| 1805742092 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205807 | skull; asr; tiss; unknown tissue |
| 1805742116 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205801 | skull; asr; tiss; unknown tissue |
| 1805742117 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205806 | skull; asr; tiss; unknown tissue |
| 4857909539 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115165 | whole fluid&#124;tissue(s) |
| 4857909549 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115202 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857909550 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115206 | whole fluid&#124;tissue(s) |
| 4857909554 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115224 | whole fluid&#124;tissue(s) |
| 4857909555 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115228 | whole fluid&#124;tissue(s) |
| 4857909556 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115231 | whole fluid&#124;tissue(s) |
| 4857909557 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115235 | whole fluid&#124;tissue(s) |
| 4857909561 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115253 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857915790 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115167 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857915800 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115208 | whole fluid&#124;tissue(s) |
| 4857915801 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115211 | whole fluid&#124;tissue(s) |
| 4857915805 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115226 | whole fluid&#124;tissue(s) |
| 4857915806 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115233 | whole fluid&#124;tissue(s) |
| 4857915811 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115251 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857991586 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115166 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857991595 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115203 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857991596 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115207 | whole fluid&#124;tissue(s) |
| 4857991597 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115210 | whole fluid&#124;tissue(s) |
| 4857991601 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115225 | whole fluid&#124;tissue(s) |
| 4857991602 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115229 | whole fluid&#124;tissue(s) |
| 4857991603 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115232 | whole fluid&#124;tissue(s) |
| 4857991604 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115236 | whole fluid&#124;tissue(s) |
| 4857991607 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115250 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857991608 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115254 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857995382 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115164 | whole fluid&#124;tissue(s) |
| 4857995383 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115168 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857995394 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115212 | whole fluid&#124;tissue(s) |
| 4857995397 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115227 | whole fluid&#124;tissue(s) |
| 4857995398 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115230 | whole fluid&#124;tissue(s) |
| 4857995399 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115234 | whole fluid&#124;tissue(s) |
| 4857995402 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115245 | whole fluid&#124;tissue(s) |
| 4857995403 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115249 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857995404 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2009 | TTU-M | 115252 | whole fluid&#124;tissue(s) |
| 1805738173 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205328 | alc; tiss; unknown tissue |
| 1805738180 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205335 | alc; tiss; unknown tissue |
| 1805738224 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205326 | alc; tiss; unknown tissue |
| 1805738225 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205331 | skull; asr; tiss; unknown tissue |
| 1805738235 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205325 | skull; asr; tiss; unknown tissue |
| 1805738237 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205329 | skull; asr; tiss; unknown tissue |
| 1805738240 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205330 | skull; asr; tiss; unknown tissue |
| 1805738247 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205338 | alc; tiss; unknown tissue |
| 1805738249 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205341 | skull; asr; tiss; unknown tissue |
| 1805738253 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205332 | skull; asr; tiss; unknown tissue |
| 1805738256 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205340 | skull; asr; tiss; unknown tissue |
| 1805738259 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2009 | Mammals | 205327 | skull; asr; tiss; unknown tissue |
| 1805738264 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205336 | alc; tiss; unknown tissue |
| 1805738269 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205333 | skull; asr; tiss; unknown tissue |
| 1805738270 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205337 | skull; asr; tiss; unknown tissue |
| 1805738278 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2009 | Mammals | 205334 | skull; asr; tiss; unknown tissue |
| 1805738332 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205339 | alc; tiss; unknown tissue |
| 1805742025 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205790 | skull; asr; tiss; unknown tissue |
| 1805742033 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205788 | skull; asr; tiss; unknown tissue |
| 1805742039 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205791 | skull; asr; tiss; unknown tissue |
| 1805742045 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205794 | skull; asr; tiss; unknown tissue |
| 1805742046 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205813 | skull; asr; tiss; unknown tissue |
| 1805742047 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205809 | skull; asr; tiss; unknown tissue |
| 1805742049 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205789 | skull; asr; tiss; unknown tissue |
| 1805742055 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205787 | skull; asr; tiss; unknown tissue |
| 1805742059 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 205784 | skull; asr; tiss; unknown tissue |
| 1805742063 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205814 | skull; asr; tiss; unknown tissue |
| 1805742076 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205792 | skull; asr; tiss; unknown tissue |
| 1805742078 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205815 | skull; asr; tiss; unknown tissue |
| 1805742080 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205793 | skull; asr; tiss; unknown tissue |
| 1805742089 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205808 | skull; asr; tiss; unknown tissue |
| 1805742100 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2009 | Mammals | 205816 | skull; asr; tiss; unknown tissue |
| 1805742101 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205812 | skull; asr; tiss; unknown tissue |
| 1805742106 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2009 | Mammals | 205795 | skull; asr; tiss; unknown tissue |
| 1805742109 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205811 | skull; asr; tiss; unknown tissue |
| 1805742110 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2009 | Mammals | 205810 | skull; asr; tiss; unknown tissue |
| 1805742329 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2009 | Mammals | 206105 | alc; tiss; unknown tissue |
| 1990799916 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | malawi | 2009 | Mammals | 211641 | skin; skull; skel; tiss; unknown tissue |
| 3357153548 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | manis | manis pentadactyla | NA | 2008 | MAMM | usnm 619517 | tissue & parts |
| 3357164649 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | manis | manis pentadactyla | NA | 2008 | MAMM | usnm 619519 | tissue & parts |
| 3357166339 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | manis | manis pentadactyla | NA | 2008 | MAMM | usnm 619518 | tissue & parts |
| 1805737979 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203160 | alc; tiss; unknown tissue |
| 1805737985 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203156 | alc; tiss; unknown tissue |
| 1805738001 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203175 | alc; tiss; unknown tissue |
| 1805738005 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203153 | skull; asr; tiss; unknown tissue |
| 1805738006 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203164 | alc; tiss; unknown tissue |
| 1805738016 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203176 | alc; tiss; unknown tissue |
| 1805738019 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203150 | skull; asr; tiss; unknown tissue |
| 1805738021 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 203188 | alc; tiss; unknown tissue |
| 1805738023 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203159 | alc; tiss; unknown tissue |
| 1805738026 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203154 | alc; tiss; unknown tissue |
| 1805738028 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203151 | skull; asr; tiss; unknown tissue |
| 1805738029 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203180 | alc; tiss; unknown tissue |
| 1805738034 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203157 | skull; asr; tiss; unknown tissue |
| 1805738035 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203170 | skull; asr; tiss; unknown tissue |
| 1805738037 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203168 | skull; asr; tiss; unknown tissue |
| 1805738041 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203162 | alc; tiss; unknown tissue |
| 1805738043 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203174 | alc; tiss; unknown tissue |
| 1805738045 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203155 | skull; asr; tiss; unknown tissue |
| 1805738046 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203182 | alc; tiss; unknown tissue |
| 1805738047 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203165 | alc; tiss; unknown tissue |
| 1805738048 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203149 | alc; tiss; unknown tissue |
| 1805738049 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203158 | alc; tiss; unknown tissue |
| 1805738050 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203181 | alc; tiss; unknown tissue |
| 1805738053 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203173 | skull; asr; tiss; unknown tissue |
| 1805738054 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203179 | alc; tiss; unknown tissue |
| 1805738057 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 203186 | alc; tiss; unknown tissue |
| 1805738058 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203169 | skull; asr; tiss; unknown tissue |
| 1805738062 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203161 | skull; asr; tiss; unknown tissue |
| 1805738063 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203178 | alc; tiss; unknown tissue |
| 1805738064 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 203184 | alc; tiss; unknown tissue |
| 1805738065 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2008 | Mammals | 203191 | skull; asr; tiss; unknown tissue |
| 1805738066 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 203185 | alc; tiss; unknown tissue |
| 1805738067 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203148 | skull; asr; tiss; unknown tissue |
| 1805738068 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203183 | alc; tiss; unknown tissue |
| 1805738071 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203171 | skull; asr; tiss; unknown tissue |
| 1805738075 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203163 | skull; asr; tiss; unknown tissue |
| 1805738080 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203172 | skull; asr; tiss; unknown tissue |
| 1805738084 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 203177 | alc; tiss; unknown tissue |
| 1805738087 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203152 | alc; tiss; unknown tissue |
| 1805738088 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2008 | Mammals | 203192 | alc; tiss; unknown tissue |
| 1805738089 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2008 | Mammals | 203193 | alc; tiss; unknown tissue |
| 1805738094 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2008 | Mammals | 203190 | skull; asr; tiss; unknown tissue |
| 1805738098 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 203187 | alc; tiss; unknown tissue |
| 1805738101 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203167 | skull; asr; tiss; unknown tissue |
| 1805738106 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2008 | Mammals | 203189 | skull; asr; tiss; unknown tissue |
| 1805738161 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 203166 | alc; tiss; unknown tissue |
| 1805738179 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2008 | Mammals | 203313 | skull; skel; tiss; unknown tissue |
| 1805738181 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2008 | Mammals | 203194 | skull; asr; tiss; unknown tissue |
| 1805742146 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205985 | skull; asr; tiss; unknown tissue |
| 1805742161 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 205975 | skull; asr; tiss; unknown tissue |
| 1805742183 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 205974 | alc; tiss; unknown tissue |
| 1805742199 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 206005 | alc; tiss; unknown tissue |
| 1805742242 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 206006 | alc; tiss; unknown tissue |
| 1805742476 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202690 | skull; asr; tiss; unknown tissue |
| 1805742508 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202692 | skull; asr; tiss; unknown tissue |
| 1805742510 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202696 | skull; asr; tiss; unknown tissue |
| 1805742526 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202693 | skull; asr; tiss; unknown tissue |
| 1805742546 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202695 | skull; asr; tiss; unknown tissue |
| 1805742550 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202697 | skull; asr; tiss; unknown tissue |
| 1805742561 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202735 | skull; asr; tiss; unknown tissue |
| 1805742564 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202691 | skull; asr; tiss; unknown tissue |
| 1805742566 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202694 | skull; asr; tiss; unknown tissue |
| 4857909335 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2008 | TTU-M | 114356 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857909336 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2008 | TTU-M | 114359 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857915585 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2008 | TTU-M | 114358 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857915586 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2008 | TTU-M | 114361 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857987184 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2008 | TTU-M | 114362 | whole fluid&#124;tissue(s) |
| 4857991386 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2008 | TTU-M | 114357 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857991387 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus denti | botswana | 2008 | TTU-M | 114360 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 1805742474 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202706 | skull; asr; tiss; unknown tissue |
| 1805742500 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202710 | skull; asr; tiss; unknown tissue |
| 1805742502 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202709 | skull; asr; tiss; unknown tissue |
| 1805742505 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202727 | skull; asr; tiss; unknown tissue |
| 1805742506 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202702 | skull; asr; tiss; unknown tissue |
| 1805742516 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202701 | skull; asr; tiss; unknown tissue |
| 1805742517 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202698 | skull; asr; tiss; unknown tissue |
| 1805742519 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202703 | skull; asr; tiss; unknown tissue |
| 1805742520 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202715 | skull; asr; tiss; unknown tissue |
| 1805742523 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202707 | skull; asr; tiss; unknown tissue |
| 1805742527 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202737 | skull; asr; tiss; unknown tissue |
| 1805742529 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202748 | skull; asr; tiss; unknown tissue |
| 1805742530 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202731 | skull; asr; tiss; unknown tissue |
| 1805742533 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202712 | skull; asr; tiss; unknown tissue |
| 1805742535 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202730 | skull; asr; tiss; unknown tissue |
| 1805742536 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2008 | Mammals | 202725 | skull; asr; tiss; unknown tissue |
| 1805742537 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2008 | Mammals | 202724 | skull; asr; tiss; unknown tissue |
| 1805742539 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2008 | Mammals | 202719 | alc; tiss; unknown tissue |
| 1805742542 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202708 | skull; asr; tiss; unknown tissue |
| 1805742544 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202738 | skull; asr; tiss; unknown tissue |
| 1805742545 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202705 | skull; asr; tiss; unknown tissue |
| 1805742547 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202711 | skull; asr; tiss; unknown tissue |
| 1805742548 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202728 | skull; asr; tiss; unknown tissue |
| 1805742549 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202734 | alc; tiss; unknown tissue |
| 1805742551 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2008 | Mammals | 202722 | skull; asr; tiss; unknown tissue |
| 1805742552 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202761 | skull; asr; tiss; unknown tissue |
| 1805742553 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202749 | skull; asr; tiss; unknown tissue |
| 1805742556 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202750 | skull; asr; tiss; unknown tissue |
| 1805742557 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202704 | skull; asr; tiss; unknown tissue |
| 1805742558 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202716 | skull; asr; tiss; unknown tissue |
| 1805742559 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202700 | skull; asr; tiss; unknown tissue |
| 1805742560 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202747 | skull; asr; tiss; unknown tissue |
| 1805742562 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202755 | skull; asr; tiss; unknown tissue |
| 1805742563 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202746 | skull; asr; tiss; unknown tissue |
| 1805742567 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202759 | skull; asr; tiss; unknown tissue |
| 1805742568 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202736 | alc; tiss; unknown tissue |
| 1805742569 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2008 | Mammals | 202718 | skull; asr; tiss; unknown tissue |
| 1805742570 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202733 | skull; asr; tiss; unknown tissue |
| 1805742571 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2008 | Mammals | 202723 | skull; asr; tiss; unknown tissue |
| 1805742572 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202765 | skull; asr; tiss; unknown tissue |
| 1805742573 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202754 | skull; asr; tiss; unknown tissue |
| 1805742574 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202732 | skull; asr; tiss; unknown tissue |
| 1805742578 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202744 | skull; asr; tiss; unknown tissue |
| 1805742579 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202717 | alc; tiss; unknown tissue |
| 1805742580 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202739 | skull; asr; tiss; unknown tissue |
| 1805742582 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202741 | skull; asr; tiss; unknown tissue |
| 1805742583 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202726 | skull; asr; tiss; unknown tissue |
| 1805742587 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202760 | alc; tiss; unknown tissue |
| 1805742588 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2008 | Mammals | 202721 | skull; asr; tiss; unknown tissue |
| 1805742590 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202714 | skull; asr; tiss; unknown tissue |
| 1805742592 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202699 | skull; asr; tiss; unknown tissue |
| 1805742594 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202742 | skull; asr; tiss; unknown tissue |
| 1805742595 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202762 | skull; asr; tiss; unknown tissue |
| 1805742596 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202745 | skull; asr; tiss; unknown tissue |
| 1805742597 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202757 | skull; asr; tiss; unknown tissue |
| 1805742598 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202764 | skull; asr; tiss; unknown tissue |
| 1805742603 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 202713 | skull; asr; tiss; unknown tissue |
| 1805742604 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202743 | skull; asr; tiss; unknown tissue |
| 1805742606 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202763 | skull; asr; tiss; unknown tissue |
| 1805742608 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202767 | skull; asr; tiss; unknown tissue |
| 1805742610 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 202740 | skull; asr; tiss; unknown tissue |
| 1805742614 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202753 | skull; asr; tiss; unknown tissue |
| 1805742615 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2008 | Mammals | 202720 | skull; asr; tiss; unknown tissue |
| 1805742619 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202752 | skull; asr; tiss; unknown tissue |
| 1805742624 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202766 | skull; asr; tiss; unknown tissue |
| 1805742627 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202758 | skull; asr; tiss; unknown tissue |
| 1805742632 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus philippinensis subsp. philippinensis | philippines | 2008 | Mammals | 202729 | skull; asr; tiss; unknown tissue |
| 1805742641 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202751 | skull; asr; tiss; unknown tissue |
| 1805742661 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2008 | Mammals | 202756 | skull; asr; tiss; unknown tissue |
| 1805738602 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206204 | alc; tiss; unknown tissue |
| 1805738614 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206205 | skull; asr; tiss; unknown tissue |
| 1805738616 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206208 | alc; tiss; unknown tissue |
| 1805738624 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206215 | alc; tiss; unknown tissue |
| 1805738629 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206211 | alc; tiss; unknown tissue |
| 1805738633 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206212 | skull; asr; tiss; unknown tissue |
| 1805738634 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206217 | skull; asr; tiss; unknown tissue |
| 1805738640 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206213 | alc; tiss; unknown tissue |
| 1805738645 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206214 | skull; asr; tiss; unknown tissue |
| 1805738647 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206218 | skull; asr; tiss; unknown tissue |
| 1805738657 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206207 | skull; asr; tiss; unknown tissue |
| 1805738664 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206206 | alc; tiss; unknown tissue |
| 1805738665 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206210 | alc; tiss; unknown tissue |
| 1805738667 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206209 | alc; tiss; unknown tissue |
| 1805738676 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206219 | skull; asr; tiss; unknown tissue |
| 1805738706 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2008 | Mammals | 206216 | skull; asr; tiss; unknown tissue |
| 1805742133 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205990 | skull; asr; tiss; unknown tissue |
| 1805742151 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205988 | alc; tiss; unknown tissue |
| 1805742175 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205993 | skull; asr; tiss; unknown tissue |
| 1805742178 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205994 | skull; asr; tiss; unknown tissue |
| 1805742194 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205991 | skull; asr; tiss; unknown tissue |
| 1805742203 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205992 | alc; tiss; unknown tissue |
| 1805742206 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205987 | skull; asr; tiss; unknown tissue |
| 1805742212 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus rufus | philippines | 2008 | Mammals | 205977 | skull; asr; tiss; unknown tissue |
| 1805742214 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2008 | Mammals | 205989 | alc; tiss; unknown tissue |
| 3027958934 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027961745 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027961839 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027963704 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027964900 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027968790 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027981146 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027982817 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027988234 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027988750 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027991563 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027994137 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028004669 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028008884 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028013207 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028015268 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028015285 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028039588 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028041116 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028054410 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028059778 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028067189 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028071144 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028073988 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028076826 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028077377 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028084471 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028085856 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028086481 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028088043 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028091632 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028099439 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028101717 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028106148 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028110773 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028113863 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028119906 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028128090 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028128190 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 665917803 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus willardi | congo, the democratic republic of the | 2007 | Mammals | 195082 | skin; skull; skel; tiss; unknown tissue |
| 665917804 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus willardi | congo, the democratic republic of the | 2007 | Mammals | 195083 | skin; skull; skel; tiss; unknown tissue |
| 665917805 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus willardi | congo, the democratic republic of the | 2007 | Mammals | 195084 | skin; skull; skel; tiss; unknown tissue |
| 3027959513 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027963057 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027974121 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3027995637 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028011665 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028019619 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028060900 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028065161 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028087335 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028101725 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 3028105670 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2007 | MAMM | NA | tissue & parts |
| 665762783 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194876 | alc; tiss; unknown tissue |
| 665762786 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194877 | skull; asr; tiss; unknown tissue |
| 665763773 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194863 | alc; tiss; unknown tissue |
| 665763775 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194864 | alc; tiss; unknown tissue |
| 665763776 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194865 | alc; tiss; unknown tissue |
| 665763777 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194866 | alc; tiss; unknown tissue |
| 665763778 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194867 | skull; asr; tiss; unknown tissue |
| 665763779 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194868 | alc; tiss; unknown tissue |
| 665763780 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194869 | alc; tiss; unknown tissue |
| 665763781 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194870 | alc; tiss; unknown tissue |
| 665763782 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194871 | alc; tiss; unknown tissue |
| 665763783 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194872 | skull; asr; tiss; unknown tissue |
| 665763784 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194873 | skull; asr; tiss; unknown tissue |
| 665763785 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194874 | skull; asr; tiss; unknown tissue |
| 665763792 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194875 | alc; tiss; unknown tissue |
| 665763900 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2007 | Mammals | 193496 | skull; asr; tiss; unknown tissue |
| 665763901 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2007 | Mammals | 193497 | alc; tiss; unknown tissue |
| 665766331 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194860 | alc; tiss; unknown tissue |
| 665766332 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194861 | skull; asr; tiss; unknown tissue |
| 665766333 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194862 | skull; asr; tiss; unknown tissue |
| 665766334 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194879 | alc; tiss; unknown tissue |
| 665767953 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2007 | Mammals | 193493 | skull; asr; tiss; unknown tissue |
| 665886600 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 194878 | skull; asr; tiss; unknown tissue |
| 665886601 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194897 | alc; tiss; unknown tissue |
| 665886602 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194898 | alc; tiss; unknown tissue |
| 665886603 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194899 | skull; asr; tiss; unknown tissue |
| 665886604 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194900 | alc; tiss; unknown tissue |
| 665886605 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194901 | skull; asr; tiss; unknown tissue |
| 665886606 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194902 | skull; asr; tiss; unknown tissue |
| 665886607 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194903 | skull; asr; tiss; unknown tissue |
| 665886608 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194904 | skull; asr; tiss; unknown tissue |
| 665886610 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194906 | alc; tiss; unknown tissue |
| 665886611 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194907 | alc; tiss; unknown tissue |
| 665886612 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194908 | alc; tiss; unknown tissue |
| 665907965 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194884 | alc; tiss; unknown tissue |
| 665907974 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194885 | alc; tiss; unknown tissue |
| 665907982 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194887 | skull; asr; tiss; unknown tissue |
| 665907990 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194888 | skull; asr; tiss; unknown tissue |
| 665907991 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194889 | alc; tiss; unknown tissue |
| 665907992 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194890 | skull; asr; tiss; unknown tissue |
| 665907993 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194891 | skull; asr; tiss; unknown tissue |
| 665907994 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194892 | alc; tiss; unknown tissue |
| 665907995 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194893 | skull; asr; tiss; unknown tissue |
| 665907996 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194894 | alc; tiss; unknown tissue |
| 665907997 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194895 | skull; asr; tiss; unknown tissue |
| 665907998 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194896 | skull; asr; tiss; unknown tissue |
| 665908000 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2007 | Mammals | 194912 | skull; asr; tiss; unknown tissue |
| 665908001 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2007 | Mammals | 194909 | alc; tiss; unknown tissue |
| 665908002 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2007 | Mammals | 194910 | skull; asr; tiss; unknown tissue |
| 665908003 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194880 | skull; asr; tiss; unknown tissue |
| 665908004 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194881 | skull; asr; tiss; unknown tissue |
| 665908008 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194882 | skull; asr; tiss; unknown tissue |
| 665908009 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194883 | alc; tiss; unknown tissue |
| 665908010 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2007 | Mammals | 194911 | alc; tiss; unknown tissue |
| 665917340 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2007 | Mammals | 193494 | alc; tiss; unknown tissue |
| 665917363 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195636 | skull; asr; tiss; unknown tissue |
| 665917364 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195637 | skull; asr; tiss; unknown tissue |
| 665917365 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195638 | skull; asr; tiss; unknown tissue |
| 665917366 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195639 | skull; asr; tiss; unknown tissue |
| 665917367 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195640 | alc; tiss; unknown tissue |
| 665917368 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195641 | alc; tiss; unknown tissue |
| 665917369 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195642 | alc; tiss; unknown tissue |
| 665917370 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195643 | skull; asr; tiss; unknown tissue |
| 665917371 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195644 | alc; tiss; unknown tissue |
| 665917372 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195645 | skull; asr; tiss; unknown tissue |
| 665917373 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195646 | skull; asr; tiss; unknown tissue |
| 665917374 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195647 | skull; asr; tiss; unknown tissue |
| 665917375 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195648 | skull; asr; tiss; unknown tissue |
| 665917376 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195649 | alc; tiss; unknown tissue |
| 665917377 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | south africa | 2007 | Mammals | 195650 | alc; tiss; unknown tissue |
| 665762466 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 194779 | alc; tiss; unknown tissue |
| 665760752 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 195508 | alc; tiss; unknown tissue |
| 665760753 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 195509 | alc; tiss; unknown tissue |
| 665760754 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2007 | Mammals | 195510 | alc; tiss; unknown tissue |
| 665767110 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2007 | Mammals | 195491 | alc; tiss; unknown tissue |
| 665905765 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2007 | Mammals | 196180 | skull; asr; tiss; unknown tissue |
| 665905797 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammals | 196179 | skull; asr; tiss; unknown tissue |
| 665905863 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2007 | Mammals | 196181 | skull; asr; tiss; unknown tissue |
| 665905910 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 196178 | skull; asr; tiss; unknown tissue |
| 665764874 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | philippines | 2007 | Mammals | 195272 | alc; tiss; unknown tissue |
| 665764875 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | philippines | 2007 | Mammals | 195273 | alc; tiss; unknown tissue |
| 665764876 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | philippines | 2007 | Mammals | 195274 | alc; tiss; unknown tissue |
| 665764877 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | philippines | 2007 | Mammals | 195275 | alc; tiss; unknown tissue |
| 665888011 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | philippines | 2007 | Mammals | 195271 | alc; tiss; unknown tissue |
| 665890443 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2007 | Mammals | 196182 | skull; asr; tiss; unknown tissue |
| 665890444 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2007 | Mammals | 196183 | skull; asr; tiss; unknown tissue |
| 665890476 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 196617 | skin; skull; skel; tiss; unknown tissue |
| 665890477 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 196618 | skin; skull; skel; tiss; unknown tissue |
| 665890478 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 196619 | skin; skull; skel; tiss; unknown tissue |
| 1990798234 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | malawi | 2007 | Mammals | 212005 | alc; tiss; unknown tissue |
| 1990801092 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus deckenii | malawi | 2007 | Mammals | 211993 | skull; asr; tiss; unknown tissue |
| 1990797694 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 211987 | alc; tiss; unknown tissue |
| 1990797724 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 211988 | alc; tiss; unknown tissue |
| 1990797769 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 211984 | skull; asr; tiss; unknown tissue |
| 1990797834 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | malawi | 2007 | Mammals | 212085 | skull; skel; tiss; unknown tissue |
| 1990797843 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 211986 | alc; tiss; unknown tissue |
| 1990798449 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2007 | Mammals | 211994 | skull; asr; tiss; unknown tissue |
| 1990798816 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammals | 212003 | skull; asr; tiss; unknown tissue |
| 1990798856 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2007 | Mammals | 211995 | skull; asr; tiss; unknown tissue |
| 1990798902 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2007 | Mammals | 212083 | skin; skull; skel; tiss; unknown tissue |
| 1990799316 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2007 | Mammals | 211997 | skull; asr; tiss; unknown tissue |
| 1990799429 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 211990 | alc; tiss; unknown tissue |
| 1990799515 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | malawi | 2007 | Mammals | 212084 | skin; skull; skel; tiss; unknown tissue |
| 1990799628 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammals | 212004 | skull; asr; tiss; unknown tissue |
| 1990799713 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammals | 211999 | skull; asr; tiss; unknown tissue |
| 1990800293 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 211985 | alc; tiss; unknown tissue |
| 1990800485 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 211991 | alc; tiss; unknown tissue |
| 1990800492 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2007 | Mammals | 211996 | skull; asr; tiss; unknown tissue |
| 1990800548 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2007 | Mammals | 211998 | skull; asr; tiss; unknown tissue |
| 1990800760 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammals | 212002 | skull; asr; tiss; unknown tissue |
| 1990801131 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammals | 212000 | skull; asr; tiss; unknown tissue |
| 1990801141 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammals | 211992 | skull; asr; tiss; unknown tissue |
| 1990801184 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammals | 212001 | skull; asr; tiss; unknown tissue |
| 1990801194 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammals | 211989 | alc; tiss; unknown tissue |
| 5146987493 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220874 | carcass (ethanol 70%; formalin-fixed); skin, study; skull; tissue (dmso/edta) |
| 5146988503 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220879 | skin, study; skull; tissue (dmso/edta) |
| 5146988504 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammalogy | mvz:mamm:220882 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5146990504 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220878 | skin, study; skull; tissue (dmso/edta) |
| 5146990505 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220881 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5146991513 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220888 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5146991514 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220891 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5147104508 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammalogy | mvz:mamm:220889 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5147105075 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:234392 | skin, study; skull; tissue (dmso/edta) |
| 5147107516 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220887 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5147107517 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220890 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5147111063 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:234393 | skin, study; skull; tissue (dmso/edta) |
| 5147112502 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammalogy | mvz:mamm:220898 | skin, study; skull; tissue (dmso/edta) |
| 5147224497 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus lobatus | malawi | 2007 | Mammalogy | mvz:mamm:220875 | skin, study; skull; tissue (dmso/edta) |
| 5147225515 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220886 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5147228497 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammalogy | mvz:mamm:220902 | carcass (ethanol 70%; formalin-fixed); skin, study; skull; tissue (dmso/edta) |
| 5147230504 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammalogy | mvz:mamm:220883 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5147343501 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammalogy | mvz:mamm:220899 | carcass (ethanol 70%; formalin-fixed); skin, study; skull; tissue (dmso/edta) |
| 5147346505 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220877 | skin, study; skull; tissue (dmso/edta) |
| 5147346506 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220880 | skin, study; skull; tissue (dmso/edta) |
| 5147348507 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220885 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5147350496 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220873 | carcass (ethanol 70%; formalin-fixed); skin, study; skull; tissue (dmso/edta) |
| 5147352503 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220876 | skin, study; skull; tissue (dmso/edta) |
| 5147352504 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus hildebrandtii | malawi | 2007 | Mammalogy | mvz:mamm:220906 | skin, study; skull; tissue (dmso/edta) |
| 5147457494 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammalogy | mvz:mamm:220901 | skin, study; skull; tissue (dmso/edta) |
| 5147458504 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus swinnyi | malawi | 2007 | Mammalogy | mvz:mamm:220884 | tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) |
| 5147462498 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammalogy | mvz:mamm:220900 | skin, study; skull; tissue (dmso/edta) |
| 5146987494 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammalogy | mvz:mamm:220904 | embryo (ethanol 70%; formalin-fixed); skin, study; skull; tissue (dmso/edta) |
| 5146989501 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220897 | skin, study; skull; tissue (dmso/edta) |
| 5147104509 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220892 | skin, study; skull; tissue (dmso/edta) |
| 5147110501 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220893 | skin, study; skull; tissue (dmso/edta) |
| 5147113503 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220895 | skin, study; skull; tissue (dmso/edta) |
| 5147224498 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammalogy | mvz:mamm:220905 | skin, study; skull; tissue (dmso/edta) |
| 5147234504 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220896 | skin, study; skull; tissue (dmso/edta) |
| 5147350497 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus clivosus | malawi | 2007 | Mammalogy | mvz:mamm:220903 | skin, study; skull; tissue (dmso/edta) |
| 5147455500 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus blasii | malawi | 2007 | Mammalogy | mvz:mamm:220894 | skin, study; skull; tissue (dmso/edta) |
| 5146990266 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239248 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 5147114267 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239246 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 5147235268 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239247 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 5147456265 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239245 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 5146990267 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239251 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 5147113269 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239249 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 5147113270 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239252 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 5147235269 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239250 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 5147344268 | 0daed095-478a-4af6-abf5-18acb790fbb2 | mvz | rhinolophus | rhinolophus ferrumequinum | united states | 2006 | Mammalogy | mvz:mamm:239253 | tissue (frozen); whole organism (ethanol 70%; formalin-fixed) |
| 665761732 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189807 | alc; tiss; unknown tissue |
| 665761733 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189808 | alc; tiss; unknown tissue |
| 665761734 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189809 | skull; asr; tiss; unknown tissue |
| 665761738 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189852 | alc; tiss; unknown tissue |
| 665761739 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189853 | alc; tiss; unknown tissue |
| 665761740 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189854 | alc; tiss; unknown tissue |
| 665761741 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 189859 | skull; asr; tiss; unknown tissue |
| 665761742 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 189860 | skull; asr; tiss; unknown tissue |
| 665763116 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191269 | skull; asr; tiss; unknown tissue |
| 665763117 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191268 | skull; asr; tiss; unknown tissue |
| 665763118 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191275 | skull; asr; tiss; unknown tissue |
| 665763119 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191283 | skull; asr; tiss; unknown tissue |
| 665763120 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191284 | skull; asr; tiss; unknown tissue |
| 665763121 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191285 | skull; asr; tiss; unknown tissue |
| 665763122 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191286 | skull; asr; tiss; unknown tissue |
| 665763123 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191270 | skull; asr; tiss; unknown tissue |
| 665763124 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191287 | skull; asr; tiss; unknown tissue |
| 665763125 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191288 | skull; asr; tiss; unknown tissue |
| 665763126 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2006 | Mammals | 191289 | skull; asr; tiss; unknown tissue |
| 665763127 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191276 | alc; tiss; unknown tissue |
| 665763128 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191277 | skull; asr; tiss; unknown tissue |
| 665763129 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191278 | skull; asr; tiss; unknown tissue |
| 665763130 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191279 | skull; asr; tiss; unknown tissue |
| 665763131 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191280 | skull; asr; tiss; unknown tissue |
| 665763137 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191290 | skull; asr; tiss; unknown tissue |
| 665763138 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191281 | skull; asr; tiss; unknown tissue |
| 665763139 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191291 | skull; asr; tiss; unknown tissue |
| 665763140 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191271 | skull; asr; tiss; unknown tissue |
| 665763144 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191272 | skull; asr; tiss; unknown tissue |
| 665764973 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189851 | skull; asr; tiss; unknown tissue |
| 665767632 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191282 | skull; asr; tiss; unknown tissue |
| 665767637 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2006 | Mammals | 191273 | alc; tiss; unknown tissue |
| 665767639 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2006 | Mammals | 191274 | skull; asr; tiss; unknown tissue |
| 665768039 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191342 | skull; asr; tiss; unknown tissue |
| 665760270 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190099 | skull; asr; tiss; unknown tissue |
| 665761626 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189855 | skull; asr; tiss; unknown tissue |
| 665761627 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189856 | alc; tiss; unknown tissue |
| 665761628 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189857 | skull; asr; tiss; unknown tissue |
| 665761629 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 189858 | skull; asr; tiss; unknown tissue |
| 665767649 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191343 | skull; asr; tiss; unknown tissue |
| 665767651 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2006 | Mammals | 191292 | skull; asr; tiss; unknown tissue |
| 665767653 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2006 | Mammals | 191293 | skull; asr; tiss; unknown tissue |
| 665767656 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191294 | skull; asr; tiss; unknown tissue |
| 665767658 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191295 | skull; asr; tiss; unknown tissue |
| 665767663 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191296 | skull; asr; tiss; unknown tissue |
| 665767665 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191297 | skull; asr; tiss; unknown tissue |
| 665767667 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191298 | skull; asr; tiss; unknown tissue |
| 1427519866 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215899 | skull; asr; tiss; unknown tissue |
| 1427519898 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215878 | skull; asr; tiss; unknown tissue |
| 1427519903 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215865 | skull; asr; tiss; unknown tissue |
| 1427519912 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215901 | skull; asr; tiss; unknown tissue |
| 1427519949 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215903 | skull; asr; tiss; unknown tissue |
| 1427520065 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215904 | skull; asr; tiss; unknown tissue |
| 1427520073 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215848 | skull; asr; tiss; unknown tissue |
| 1427520076 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215905 | skull; asr; tiss; unknown tissue |
| 1427520087 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215850 | skull; asr; tiss; unknown tissue |
| 1427520093 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215867 | skull; asr; tiss; unknown tissue |
| 1427520110 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215906 | skull; asr; tiss; unknown tissue |
| 1427520119 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215907 | skull; asr; tiss; unknown tissue |
| 1427520149 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215879 | skull; asr; tiss; unknown tissue |
| 1427520174 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215883 | skull; asr; tiss; unknown tissue |
| 1427520176 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215885 | skull; asr; tiss; unknown tissue |
| 1427520177 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215887 | skull; asr; tiss; unknown tissue |
| 1427520179 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215886 | skull; asr; tiss; unknown tissue |
| 1427520191 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215855 | skull; asr; tiss; unknown tissue |
| 1427520196 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215909 | skull; asr; tiss; unknown tissue |
| 1427520202 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215911 | skull; asr; tiss; unknown tissue |
| 1427520203 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215908 | skull; asr; tiss; unknown tissue |
| 1427520208 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215910 | skull; asr; tiss; unknown tissue |
| 1427520226 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215898 | skull; asr; tiss; unknown tissue |
| 1427520249 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215846 | skull; asr; tiss; unknown tissue |
| 1427520263 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215847 | skull; asr; tiss; unknown tissue |
| 1427520264 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215854 | skull; asr; tiss; unknown tissue |
| 1427520266 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215856 | skull; asr; tiss; unknown tissue |
| 1427520267 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215852 | skull; asr; tiss; unknown tissue |
| 1427520268 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215851 | skull; asr; tiss; unknown tissue |
| 1427520318 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215900 | skull; asr; tiss; unknown tissue |
| 1427520321 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215902 | skull; asr; tiss; unknown tissue |
| 1427520329 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215882 | skull; asr; tiss; unknown tissue |
| 1427520378 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215857 | skull; asr; tiss; unknown tissue |
| 1427520380 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215858 | skull; asr; tiss; unknown tissue |
| 1427520397 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215912 | skull; asr; tiss; unknown tissue |
| 1427520467 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215859 | skull; asr; tiss; unknown tissue |
| 1427521418 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | kenya | 2006 | Mammals | 215888 | skull; asr; tiss; unknown tissue |
| 1427521444 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215880 | skull; asr; tiss; unknown tissue |
| 1427521469 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215913 | skull; asr; tiss; unknown tissue |
| 1427521477 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | kenya | 2006 | Mammals | 215889 | skull; asr; tiss; unknown tissue |
| 1427521483 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215884 | skull; asr; tiss; unknown tissue |
| 1427521503 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215849 | skull; asr; tiss; unknown tissue |
| 1427521505 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215881 | skull; asr; tiss; unknown tissue |
| 1427522510 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | kenya | 2006 | Mammals | 215890 | skull; asr; tiss; unknown tissue |
| 1427522550 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215860 | skull; asr; tiss; unknown tissue |
| 1427522655 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215861 | skull; asr; tiss; unknown tissue |
| 1427523032 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215871 | skull; asr; tiss; unknown tissue |
| 1427523048 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215862 | skull; asr; tiss; unknown tissue |
| 1427523079 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215864 | skull; asr; tiss; unknown tissue |
| 1427523087 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215863 | skull; asr; tiss; unknown tissue |
| 1427523147 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215866 | skull; asr; tiss; unknown tissue |
| 1427523154 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215868 | skull; asr; tiss; unknown tissue |
| 1427523155 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215853 | skull; asr; tiss; unknown tissue |
| 1427523157 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215870 | skull; asr; tiss; unknown tissue |
| 1427523158 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215869 | skull; asr; tiss; unknown tissue |
| 1427523183 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215872 | skull; asr; tiss; unknown tissue |
| 1427523256 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215873 | skull; asr; tiss; unknown tissue |
| 1427523268 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215874 | skull; asr; tiss; unknown tissue |
| 1427523278 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215875 | skull; asr; tiss; unknown tissue |
| 1427523378 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215877 | skull; asr; tiss; unknown tissue |
| 1427523381 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | kenya | 2006 | Mammals | 215876 | skull; asr; tiss; unknown tissue |
| 1427523460 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215891 | skull; asr; tiss; unknown tissue |
| 1427523512 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215893 | skull; asr; tiss; unknown tissue |
| 1427523518 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215895 | skull; asr; tiss; unknown tissue |
| 1427523520 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215892 | skull; asr; tiss; unknown tissue |
| 1427523528 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215894 | skull; asr; tiss; unknown tissue |
| 1427523532 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215896 | skull; asr; tiss; unknown tissue |
| 1427523572 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | kenya | 2006 | Mammals | 215897 | skull; asr; tiss; unknown tissue |
| 665737274 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2006 | Mammals | 192229 | skull; asr; tiss; unknown tissue |
| 665761275 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190755 | skull; asr; tiss; unknown tissue |
| 665761276 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190756 | skull; asr; tiss; unknown tissue |
| 665761277 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190757 | skull; asr; tiss; unknown tissue |
| 665762363 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190753 | alc; tiss; unknown tissue |
| 665763819 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190754 | skull; asr; tiss; unknown tissue |
| 665765705 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190746 | alc; tiss; unknown tissue |
| 665765708 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190747 | skull; asr; tiss; unknown tissue |
| 665765709 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190748 | skull; asr; tiss; unknown tissue |
| 665765710 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190749 | skull; asr; tiss; unknown tissue |
| 665765712 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190750 | alc; tiss; unknown tissue |
| 665765713 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190751 | skull; asr; tiss; unknown tissue |
| 665765717 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2006 | Mammals | 190752 | skull; asr; tiss; unknown tissue |
| 665766544 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 190761 | skull; asr; tiss; unknown tissue |
| 665766545 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2006 | Mammals | 190759 | skull; asr; tiss; unknown tissue |
| 665766548 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus subrufus | philippines | 2006 | Mammals | 190760 | skull; asr; tiss; unknown tissue |
| 3028111614 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | manis | manis pentadactyla | NA | 2006 | MAMM | usnm 599829 | tissue & parts |
| 665759493 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190079 | alc; tiss; unknown tissue |
| 665759494 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190080 | skull; asr; tiss; unknown tissue |
| 665759495 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190081 | skull; asr; tiss; unknown tissue |
| 665759497 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190083 | alc; tiss; unknown tissue |
| 665759498 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190084 | skull; asr; tiss; unknown tissue |
| 665759499 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190085 | alc; tiss; unknown tissue |
| 665759500 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190086 | alc; tiss; unknown tissue |
| 665759501 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190087 | skull; asr; tiss; unknown tissue |
| 665759503 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190100 | skull; asr; tiss; unknown tissue |
| 665876704 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2006 | Mammals | 192231 | skull; asr; tiss; unknown tissue |
| 665878858 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2006 | Mammals | 192230 | alc; tiss; unknown tissue |
| 665759502 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190088 | alc; tiss; unknown tissue |
| 665759504 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190101 | alc; tiss; unknown tissue |
| 665760667 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190089 | skull; asr; tiss; unknown tissue |
| 665760668 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190090 | skull; asr; tiss; unknown tissue |
| 665760669 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190091 | alc; tiss; unknown tissue |
| 665760680 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190092 | alc; tiss; unknown tissue |
| 665760681 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190102 | alc; tiss; unknown tissue |
| 665760682 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190093 | skull; asr; tiss; unknown tissue |
| 665760684 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190103 | alc; tiss; unknown tissue |
| 665760685 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190094 | alc; tiss; unknown tissue |
| 665760689 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190095 | alc; tiss; unknown tissue |
| 665760690 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190096 | alc; tiss; unknown tissue |
| 665760692 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190097 | skull; asr; tiss; unknown tissue |
| 665760693 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 190098 | skull; asr; tiss; unknown tissue |
| 665760697 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190104 | skull; asr; tiss; unknown tissue |
| 665760699 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190105 | skull; asr; tiss; unknown tissue |
| 665760703 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190106 | skull; asr; tiss; unknown tissue |
| 665760704 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190107 | skull; asr; tiss; unknown tissue |
| 665760705 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 190108 | alc; tiss; unknown tissue |
| 665915537 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus deckenii | tanzania, united republic of | 2006 | Mammals | 192782 | alc; tiss; unknown tissue |
| 665915538 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus deckenii | tanzania, united republic of | 2006 | Mammals | 192783 | alc; tiss; unknown tissue |
| 4857889823 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus trifoliatus | malaysia | 2006 | TTU-M | 108238 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857889826 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus trifoliatus | malaysia | 2006 | TTU-M | 108250 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857889845 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus sedulus | malaysia | 2006 | TTU-M | 108325 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857889849 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus luctus | malaysia | 2006 | TTU-M | 108343 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857889861 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus borneensis | malaysia | 2006 | TTU-M | 108393 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857889864 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus luctus | malaysia | 2006 | TTU-M | 108408 | whole fluid&#124;tissue(s) |
| 4857897051 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus robinsoni | malaysia | 2006 | TTU-M | 108185 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857897091 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus sedulus | malaysia | 2006 | TTU-M | 108341 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857897092 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus luctus | malaysia | 2006 | TTU-M | 108345 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857897096 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus affinis | malaysia | 2006 | TTU-M | 108360 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857897103 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus borneensis | malaysia | 2006 | TTU-M | 108388 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857897105 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus luctus | malaysia | 2006 | TTU-M | 108395 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972850 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus stheno | malaysia | 2006 | TTU-M | 108171 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972851 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus stheno | malaysia | 2006 | TTU-M | 108177 | whole fluid&#124;tissue(s) |
| 4857972864 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus | malaysia | 2006 | TTU-M | 108228 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972876 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus trifoliatus | malaysia | 2006 | TTU-M | 108275 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972884 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus borneensis | malaysia | 2006 | TTU-M | 108308 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972886 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus trifoliatus | malaysia | 2006 | TTU-M | 108315 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972892 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus sedulus | malaysia | 2006 | TTU-M | 108344 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972895 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus philippinensis | malaysia | 2006 | TTU-M | 108359 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972896 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus affinis | malaysia | 2006 | TTU-M | 108362 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857972901 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus philippinensis | malaysia | 2006 | TTU-M | 108380 | skull&#124;skeleton&#124;tissue(s) |
| 4857972904 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus sedulus | malaysia | 2006 | TTU-M | 108394 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857975649 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus trifoliatus | malaysia | 2006 | TTU-M | 108173 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857975674 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus trifoliatus | malaysia | 2006 | TTU-M | 108273 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857975692 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus luctus | malaysia | 2006 | TTU-M | 108342 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857975695 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus affinis | malaysia | 2006 | TTU-M | 108353 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857975697 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus affinis | malaysia | 2006 | TTU-M | 108361 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857975703 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus borneensis | malaysia | 2006 | TTU-M | 108385 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857975706 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus sedulus | malaysia | 2006 | TTU-M | 108396 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 4857975709 | 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | ttu | rhinolophus | rhinolophus luctus | malaysia | 2006 | TTU-M | 108407 | skin&#124;skull&#124;skeleton&#124;tissue(s) |
| 686491726 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164653 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491727 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164654 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491728 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164655 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491729 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164656 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491730 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164657 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491731 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164658 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491732 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164659 | etoh complete, tissue tusk; tissue preservation - frozen |
| 686491733 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164660 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491734 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164661 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491735 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164662 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491736 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164663 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491737 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164664 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491738 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 164665 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 665759548 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191392 | alc; tiss; unknown tissue |
| 665759549 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191393 | skull; asr; tiss; unknown tissue |
| 665759550 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191398 | alc; tiss; unknown tissue |
| 665759551 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191399 | skull; asr; tiss; unknown tissue |
| 665759805 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191396 | alc; tiss; unknown tissue |
| 665760248 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191394 | skull; asr; tiss; unknown tissue |
| 665760249 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2006 | Mammals | 191395 | alc; tiss; unknown tissue |
| 665760250 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2006 | Mammals | 191400 | skull; asr; tiss; unknown tissue |
| 665760251 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191401 | skull; asr; tiss; unknown tissue |
| 665760252 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191402 | alc; tiss; unknown tissue |
| 665760253 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191403 | alc; tiss; unknown tissue |
| 665760254 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191404 | skull; asr; tiss; unknown tissue |
| 665760255 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2006 | Mammals | 191405 | skull; asr; tiss; unknown tissue |
| 686492046 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2006 | KUM | 164973 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686492229 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 165156 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686492230 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2006 | KUM | 165157 | etoh partial, skull complete, tissue unspecified; tissue preservation - frozen |
| 3027966382 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3027970143 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3027981472 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3027984150 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3027997995 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028004374 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028015072 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028020351 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028024108 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028037645 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028057013 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028064844 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028072350 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028072356 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028076388 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028086273 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028095001 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028106088 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028122166 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus philippinensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028127119 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028131193 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 3028135898 | 26098c25-8f7f-4c71-97ac-1d3db181c65e | usnm | rhinolophus | rhinolophus borneensis | malaysia | 2005 | MAMM | NA | tissue & parts |
| 665764723 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 183300 | skull; asr; tiss; unknown tissue |
| 665886544 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 183298 | skull; asr; tiss; unknown tissue |
| 665886545 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 183299 | skull; asr; tiss; unknown tissue |
| 665886547 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 183302 | alc; tiss; unknown tissue |
| 665765434 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 185798 | skull; asr; tiss; unknown tissue |
| 665765439 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2005 | Mammals | 185799 | skull; asr; tiss; unknown tissue |
| 665766446 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 185993 | skull; asr; tiss; unknown tissue |
| 665766448 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 185994 | skull; asr; tiss; unknown tissue |
| 665766450 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 185995 | skull; asr; tiss; unknown tissue |
| 665766453 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 185996 | skull; asr; tiss; unknown tissue |
| 665766457 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 185997 | skull; asr; tiss; unknown tissue |
| 665763294 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 185998 | skull; asr; tiss; unknown tissue |
| 665763295 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 185999 | skull; asr; tiss; unknown tissue |
| 665763296 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 186000 | skull; asr; tiss; unknown tissue |
| 665763297 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 186001 | skull; asr; tiss; unknown tissue |
| 665763298 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 186002 | skull; asr; tiss; unknown tissue |
| 665763303 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 186003 | skull; asr; tiss; unknown tissue |
| 665763306 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186007 | skull; asr; tiss; unknown tissue |
| 665763307 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186008 | alc; tiss; unknown tissue |
| 665763312 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186009 | alc; tiss; unknown tissue |
| 665763314 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 186004 | skull; asr; tiss; unknown tissue |
| 665763326 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186010 | alc; tiss; unknown tissue |
| 665862181 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus | congo, the democratic republic of the | 2005 | Mammals | 189123 | skull; asr; tiss; unknown tissue |
| 665889613 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 186006 | skull; asr; tiss; unknown tissue |
| 665889614 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186011 | skull; asr; tiss; unknown tissue |
| 665889615 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186012 | skull; asr; tiss; unknown tissue |
| 665889616 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186013 | skull; asr; tiss; unknown tissue |
| 665889617 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186014 | skull; asr; tiss; unknown tissue |
| 665889618 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186015 | skull; asr; tiss; unknown tissue |
| 665889619 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2005 | Mammals | 186016 | skull; asr; tiss; unknown tissue |
| 665889620 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2005 | Mammals | 186017 | skull; asr; tiss; unknown tissue |
| 665889621 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2005 | Mammals | 186018 | skull; asr; tiss; unknown tissue |
| 665889622 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2005 | Mammals | 186019 | skull; asr; tiss; unknown tissue |
| 665907565 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2005 | Mammals | 186005 | skull; asr; tiss; unknown tissue |
| 665731976 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2005 | Mammals | 192079 | alc; tiss; unknown tissue |
| 665731977 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | malawi | 2005 | Mammals | 192074 | skull; asr; tiss; unknown tissue |
| 665766645 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2005 | Mammals | 186721 | skull; asr; tiss; unknown tissue |
| 665766646 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2005 | Mammals | 186722 | alc; tiss; unknown tissue |
| 665766649 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus | philippines | 2005 | Mammals | 186723 | skull; asr; tiss; unknown tissue |
| 665885855 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2005 | Mammals | 192067 | skull; asr; tiss; unknown tissue |
| 665885856 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2005 | Mammals | 192068 | alc; tiss; unknown tissue |
| 665885862 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | malawi | 2005 | Mammals | 192075 | skull; asr; tiss; unknown tissue |
| 665885863 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | malawi | 2005 | Mammals | 192076 | skull; asr; tiss; unknown tissue |
| 665885864 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | malawi | 2005 | Mammals | 192077 | skull; asr; tiss; unknown tissue |
| 665885865 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus clivosus | malawi | 2005 | Mammals | 192078 | skull; asr; tiss; unknown tissue |
| 665885866 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2005 | Mammals | 192080 | skull; asr; tiss; unknown tissue |
| 665885868 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2005 | Mammals | 192081 | skull; asr; tiss; unknown tissue |
| 665885870 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2005 | Mammals | 192082 | skull; asr; tiss; unknown tissue |
| 665885875 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2005 | Mammals | 192087 | skull; asr; tiss; unknown tissue |
| 665885882 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192094 | skull; asr; tiss; unknown tissue |
| 665885883 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192095 | skull; asr; tiss; unknown tissue |
| 665885884 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192096 | skull; asr; tiss; unknown tissue |
| 665885885 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192097 | skull; asr; tiss; unknown tissue |
| 665885886 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192098 | skull; asr; tiss; unknown tissue |
| 665885887 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192099 | skull; asr; tiss; unknown tissue |
| 665885888 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192100 | skull; asr; tiss; unknown tissue |
| 665885889 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192101 | skull; asr; tiss; unknown tissue |
| 665885857 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2005 | Mammals | 192069 | alc; tiss; unknown tissue |
| 665885858 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2005 | Mammals | 192070 | alc; tiss; unknown tissue |
| 665885859 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2005 | Mammals | 192071 | alc; tiss; unknown tissue |
| 665885860 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2005 | Mammals | 192072 | alc; tiss; unknown tissue |
| 665885861 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus blasii | malawi | 2005 | Mammals | 192073 | alc; tiss; unknown tissue |
| 665885871 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2005 | Mammals | 192083 | skull; asr; tiss; unknown tissue |
| 665885872 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2005 | Mammals | 192084 | skull; asr; tiss; unknown tissue |
| 665885873 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2005 | Mammals | 192085 | skull; asr; tiss; unknown tissue |
| 665885874 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2005 | Mammals | 192086 | skull; asr; tiss; unknown tissue |
| 665885876 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2005 | Mammals | 192088 | alc; tiss; unknown tissue |
| 665885877 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2005 | Mammals | 192089 | skull; asr; tiss; unknown tissue |
| 665885878 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2005 | Mammals | 192090 | skull; asr; tiss; unknown tissue |
| 665885879 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2005 | Mammals | 192091 | skull; asr; tiss; unknown tissue |
| 665885880 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2005 | Mammals | 192092 | skull; asr; tiss; unknown tissue |
| 665885881 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus hildebrandtii | malawi | 2005 | Mammals | 192093 | skull; asr; tiss; unknown tissue |
| 665885890 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192102 | skull; asr; tiss; unknown tissue |
| 665885891 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192103 | skull; asr; tiss; unknown tissue |
| 665885892 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192104 | skull; asr; tiss; unknown tissue |
| 665885893 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2005 | Mammals | 192105 | skull; asr; tiss; unknown tissue |
| 686491436 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2005 | KUM | 164324 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491437 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2005 | KUM | 164325 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491438 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2005 | KUM | 164326 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491439 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2005 | KUM | 164327 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491440 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus arcuatus | philippines | 2005 | KUM | 164328 | etoh complete, tissue unspecified; tissue preservation - frozen |
| 686491460 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2005 | KUM | 164348 | etoh partial, skull complete, tissue unspecified; tissue preservation - frozen |
| 686491461 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus subrufus | philippines | 2005 | KUM | 164349 | etoh partial, skull complete, tissue unspecified; tissue preservation - frozen |
| 686491479 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2005 | KUM | 164367 | etoh partial, skull complete, tissue unspecified; tissue preservation - frozen |
| 686491480 | 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | ku | rhinolophus | rhinolophus virgo | philippines | 2005 | KUM | 164368 | etoh partial, skull complete, tissue unspecified; tissue preservation - frozen |
| 665761570 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 178245 | skull; asr; tiss; unknown tissue |
| 665761571 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 178246 | skull; asr; tiss; unknown tissue |
| 859395912 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275547 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 859395931 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275621 | fluid, skull, tissue, body with skull removed, cranium and mandible, unknown tissue, with skin, not mounted, frozen |
| 859395933 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275620 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 859395947 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275584 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 859395948 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pusillus | viet nam | 2004 | Mammals | m-275592 | skull, fluid, tissue, cranium and mandible, body with skull removed, unknown tissue, not mounted, with skin, frozen |
| 859395949 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275585 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 859395958 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275609 | skull, fluid, tissue, cranium and mandible, body with skull removed, unknown tissue, not mounted, with skin, frozen |
| 859396039 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275697 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 859396042 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275703 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 859396043 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275701 | skull, tissue, fluid, cranium and mandible, unknown tissue, body with skull removed, not mounted, frozen, with skin |
| 859396044 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275699 | tissue, skull, fluid, unknown tissue, cranium and mandible, body with skull removed, frozen, not mounted, with skin |
| 859396045 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275698 | fluid, tissue, whole body, unknown tissue, with skin, frozen |
| 859396047 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275704 | tissue, skull, fluid, unknown tissue, cranium and mandible, body with skull removed, frozen, not mounted, with skin |
| 859396050 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275707 | tissue, skull, fluid, unknown tissue, cranium and mandible, body with skull removed, frozen, not mounted, with skin |
| 859396051 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275705 | tissue, skull, fluid, unknown tissue, cranium and mandible, body with skull removed, frozen, not mounted, with skin |
| 859396053 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275706 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 859396060 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275722 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 859396063 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus stheno subsp. microglobosus | viet nam | 2004 | Mammals | m-275720 | skull, fluid, tissue, cranium and mandible, body with skull removed, unknown tissue, not mounted, with skin, frozen |
| 859427108 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275557 | tissue, skull, fluid, unknown tissue, cranium and mandibles, body with skull removed, frozen, not mounted, with skin |
| 859557783 | 96ca66b4-f762-11e1-a439-00145eb45e9a | amnh | rhinolophus | rhinolophus pearsonii | viet nam | 2004 | Mammals | m-275567 | fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted |
| 665765764 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180275 | skull; asr; tiss; unknown tissue |
| 665765765 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180276 | skull; asr; tiss; unknown tissue |
| 665765767 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180262 | skull; asr; tiss; unknown tissue |
| 665765771 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180271 | alc; tiss; unknown tissue |
| 665765773 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180263 | skull; asr; tiss; unknown tissue |
| 665765774 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180264 | alc; tiss; unknown tissue |
| 665765775 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180265 | skull; asr; tiss; unknown tissue |
| 665765776 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180270 | skull; asr; tiss; unknown tissue |
| 665765777 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180272 | skull; asr; tiss; unknown tissue |
| 665765779 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180266 | alc; tiss; unknown tissue |
| 665765780 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180267 | skull; asr; tiss; unknown tissue |
| 665765781 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180268 | skull; asr; tiss; unknown tissue |
| 665895980 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180269 | skull; asr; tiss; unknown tissue |
| 665726947 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2004 | Mammals | 191586 | skull; asr; tiss; unknown tissue |
| 665735518 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus simulator | malawi | 2004 | Mammals | 191588 | skull; asr; tiss; unknown tissue |
| 665735520 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus simulator | malawi | 2004 | Mammals | 191589 | skull; asr; tiss; unknown tissue |
| 665735543 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2004 | Mammals | 191590 | skull; asr; tiss; unknown tissue |
| 665901571 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2004 | Mammals | 191585 | skull; asr; tiss; unknown tissue |
| 665901637 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus fumigatus | malawi | 2004 | Mammals | 191587 | skull; asr; tiss; unknown tissue |
| 665901642 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus swinnyi | malawi | 2004 | Mammals | 191591 | skull; asr; tiss; unknown tissue |
| 665761375 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180138 | skull; asr; tiss; unknown tissue |
| 665761377 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180140 | skull; asr; tiss; unknown tissue |
| 665761378 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180141 | skull; asr; tiss; unknown tissue |
| 665761379 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180142 | skull; asr; tiss; unknown tissue |
| 665761380 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180155 | skull; asr; tiss; unknown tissue |
| 665761381 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180156 | skull; asr; tiss; unknown tissue |
| 665761382 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180157 | skull; asr; tiss; unknown tissue |
| 665761383 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180158 | skull; asr; tiss; unknown tissue |
| 665761384 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180164 | skull; asr; tiss; unknown tissue |
| 665761385 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180165 | skull; asr; tiss; unknown tissue |
| 665761386 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180166 | skull; asr; tiss; unknown tissue |
| 665761387 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180167 | skull; asr; tiss; unknown tissue |
| 665761388 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180168 | alc; tiss; unknown tissue |
| 665761389 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180173 | skull; asr; tiss; unknown tissue |
| 665761390 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2004 | Mammals | 180175 | skull; asr; tiss; unknown tissue |
| 665761391 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus macrotis subsp. hirsutus | philippines | 2004 | Mammals | 180176 | skull; asr; tiss; unknown tissue |
| 665761392 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180177 | skull; asr; tiss; unknown tissue |
| 665761393 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180178 | skull; asr; tiss; unknown tissue |
| 665761394 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180179 | alc; tiss; unknown tissue |
| 665761395 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180185 | skull; asr; tiss; unknown tissue |
| 665761396 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180186 | skull; asr; tiss; unknown tissue |
| 665761397 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180187 | skull; asr; tiss; unknown tissue |
| 665764418 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180146 | alc; tiss; unknown tissue |
| 665764419 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180160 | skull; asr; tiss; unknown tissue |
| 665764420 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180161 | skull; asr; tiss; unknown tissue |
| 665764421 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180162 | alc; tiss; unknown tissue |
| 665764422 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180163 | skull; asr; tiss; unknown tissue |
| 665764423 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180169 | skull; asr; tiss; unknown tissue |
| 665764424 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180170 | skull; asr; tiss; unknown tissue |
| 665764425 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180180 | skull; asr; tiss; unknown tissue |
| 665764427 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180152 | skull; asr; tiss; unknown tissue |
| 665764428 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180153 | skull; asr; tiss; unknown tissue |
| 665764430 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180172 | skull; asr; tiss; unknown tissue |
| 665764431 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180154 | skull; asr; tiss; unknown tissue |
| 665764493 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180147 | skull; asr; tiss; unknown tissue |
| 665764494 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180148 | skull; asr; tiss; unknown tissue |
| 665764496 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2004 | Mammals | 180174 | skull; asr; tiss; unknown tissue |
| 665764498 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180149 | skull; asr; tiss; unknown tissue |
| 665764499 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180150 | skull; asr; tiss; unknown tissue |
| 665766480 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180159 | skull; asr; tiss; unknown tissue |
| 665766482 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180143 | skull; asr; tiss; unknown tissue |
| 665766484 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180144 | skull; asr; tiss; unknown tissue |
| 665766485 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180145 | skull; asr; tiss; unknown tissue |
| 665766486 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180181 | skull; asr; tiss; unknown tissue |
| 665766487 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180182 | skull; asr; tiss; unknown tissue |
| 665766488 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180183 | skull; asr; tiss; unknown tissue |
| 665766489 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus virgo | philippines | 2004 | Mammals | 180184 | skull; asr; tiss; unknown tissue |
| 665766490 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2004 | Mammals | 180151 | skull; asr; tiss; unknown tissue |
| 665762586 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175627 | skull; skel; tiss; unknown tissue |
| 665762587 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175628 | skull; skel; tiss; unknown tissue |
| 665762588 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175407 | alc; tiss; unknown tissue |
| 665762591 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175629 | skull; skel; tiss; unknown tissue |
| 665762592 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175408 | skull; asr; tiss; unknown tissue |
| 665762597 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175409 | skull; asr; tiss; unknown tissue |
| 665762608 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2003 | Mammals | 175621 | alc; tiss; unknown tissue |
| 665762610 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175410 | alc; tiss; unknown tissue |
| 665762611 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175411 | alc; tiss; unknown tissue |
| 665762618 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175405 | skull; asr; tiss; unknown tissue |
| 665762619 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175406 | alc; tiss; unknown tissue |
| 665762620 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus inops | philippines | 2003 | Mammals | 175620 | skull; asr; tiss; unknown tissue |
| 665761522 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 175412 | alc; tiss; unknown tissue |
| 665760725 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 177459 | skull; asr; tiss; unknown tissue |
| 665760726 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 177460 | skull; asr; tiss; unknown tissue |
| 665760727 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus arcuatus subsp. arcuatus | philippines | 2003 | Mammals | 177461 | skull; asr; tiss; unknown tissue |
| 665911214 | 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | fmnh | rhinolophus | rhinolophus capensis | mozambique | 2003 | Mammals | 177108 | alc; tiss; unknown tissue |

We can view the preparation distinct values present in our subset of
data to see if there are any other values we might want to filter on:

| data.dwc:preparations | n |
|:---|---:|
| alc; asr; tiss; unknown tissue | 2 |
| alc; tiss; liver (frozen) | 1 |
| alc; tiss; liver, kidney (frozen); colon (frozen); liver (dna/rna shield) shield; muscle (95% etoh) | 1 |
| alc; tiss; spleen, liver (frozen); gonads (frozen); heart, kidney (frozen); colon (frozen); liver (dna/rna shield) shield; muscle (95% etoh) | 1 |
| alc; tiss; unknown tissue | 390 |
| alc; tiss; unknown tissue (etoh) | 1 |
| alc; tiss; whole blood (frozen); spleen, liver (frozen); gonads (frozen); heart, kidney (frozen); colon (frozen); liver (dna/rna shield); muscle (95% etoh) | 1 |
| alc; tiss; whole blood (frozen); spleen, liver (frozen); gonads (frozen); heart, kidney (frozen); colon (frozen); muscle (95% etoh); liver (dna/rna shield) | 1 |
| carcass (ethanol 70%; formalin-fixed); skin, study; skull; tissue (dmso/edta) | 4 |
| embryo (ethanol 70%; formalin-fixed); skin, study; skull; tissue (dmso/edta) | 1 |
| etoh complete, tissue tusk; tissue preservation - frozen | 1 |
| etoh complete, tissue unspecified; tissue preservation - frozen | 19 |
| etoh partial, skull complete, tissue unspecified; tissue preservation - frozen | 5 |
| fluid, skull, tissue, body with skull removed, cranium and mandible, unknown tissue, with skin, not mounted, frozen | 1 |
| fluid, tissue, skull, body with skull removed, unknown tissue, cranium and mandible, with skin, frozen, not mounted | 9 |
| fluid, tissue, whole body, unknown tissue, with skin, frozen | 1 |
| head (formalin-fixed&#124;ethanol 70%); skeleton; skin, study; tissue (frozen) | 1 |
| skeleton; skin, study; tissue (frozen) | 1 |
| skin, study; skull; tissue (dmso/edta) | 20 |
| skin; skull; skel; tiss; liver (frozen) | 1 |
| skin; skull; skel; tiss; unknown tissue | 9 |
| skin&#124;skull&#124;skeleton&#124;tissue(s) | 44 |
| skull, fluid, tissue, cranium and mandible, body with skull removed, unknown tissue, not mounted, with skin, frozen | 3 |
| skull, tissue, fluid, cranium and mandible, unknown tissue, body with skull removed, not mounted, frozen, with skin | 1 |
| skull; asr; tiss; liver (frozen) | 3 |
| skull; asr; tiss; liver (frozen); muscle | 1 |
| skull; asr; tiss; liver, muscle (frozen); | 7 |
| skull; asr; tiss; liver, muscle, heart (frozen); | 1 |
| skull; asr; tiss; unknown tissue | 937 |
| skull; asr; tiss; unknown tissue (95% etoh); | 25 |
| skull; asr; tiss; unknown tissue (etoh) | 3 |
| skull; asr; tiss; unknown tissue (frozen) | 16 |
| skull; skel; tiss; unknown tissue | 91 |
| skull&#124;skeleton&#124;tissue(s) | 1 |
| tiss; unknown tissue | 6 |
| tissue | 1 |
| tissue & parts | 85 |
| tissue (dmso/edta); whole organism (ethanol 70%; formalin-fixed) | 11 |
| tissue (frozen) | 1 |
| tissue (frozen); whole organism (ethanol 70%; formalin-fixed) | 9 |
| tissue tissue unspecified; tissue preservation - ethanol, etoh complete | 33 |
| tissue tissue unspecified; tissue preservation - ethanol, skeleton complete, skull complete | 1 |
| tissue tissue unspecified; tissue preservation - ethanol, skeleton complete, skull complete, skin complete | 5 |
| tissue tissue unspecified; tissue preservation - frozen, etoh complete | 51 |
| tissue tissue unspecified; tissue preservation - frozen, etoh complete, skull complete | 1 |
| tissue tissue unspecified; tissue preservation - frozen, skeleton complete, skull complete | 4 |
| tissue tissue unspecified; tissue preservation - unknown, etoh complete | 1 |
| tissue unspecified; tissue preservation - frozen, etoh complete | 3 |
| tissue, skull, fluid, unknown tissue, cranium and mandible, body with skull removed, frozen, not mounted, with skin | 4 |
| tissue, skull, fluid, unknown tissue, cranium and mandibles, body with skull removed, frozen, not mounted, with skin | 1 |
| tissue; tissue preservation - frozen, etoh | 28 |
| tissue; tissue preservation - frozen, skeleton, skull | 1 |
| tissue; tissue preservation - frozen, skull, etoh | 6 |
| whole fluid&#124;tissue(s) | 33 |

## Contact institutions with specimens of interest

These data come from from multiple institutions, and if we wanted to
examine the physical specimens or inquire about getting tissue samples,
we would need to contact each institution. Each collection is a GBIF
dataset, and the contacts for every dataset in the results are attached
to the `records` data frame as its “attribution”.

``` r

# Count how many filtered records were contributed by each recordset
recordtally <- recordsfiltered %>%
  group_by(recordset) %>%
  tally()

# Get the contacts from the attributes of the `records` data frame
collections <- tibble(collection = attr(records, "attribution")) %>%
  # Expand information captured in nested lists
  hoist(collection,
        recordset_uuid = "uuid",
        recordset_name = "name",
        recordset_url = "gbif_url",
        contacts = "contacts") %>%
  # Get rid of extraneous attribution metadata
  select(-collection) %>%
  # One row per contact, one column per contact detail
  unnest_longer(contacts) %>%
  unnest_wider(contacts) %>%
  # Remove any contacts without an email address listed
  filter(!is.na(email)) %>%
  # Group first and last names together in the same column
  unite(col = "contact_name", first_name, last_name, sep = " ", na.rm = TRUE) %>%
  # Get rid of duplicate contacts within the same recordset
  distinct(recordset_uuid, contact_email = email, .keep_all = TRUE) %>%
  select(recordset_uuid, recordset_name, recordset_url,
         contact_name, contact_role = role, contact_email) %>%
  # Keep only the recordsets that contributed filtered records, and how many
  inner_join(recordtally, by = c("recordset_uuid" = "recordset"))
```

Our newly constructed `collections` data frame contains contact
information for each of the collections (i.e. recordsets) providing
data, with one row per contact, and looks like this:

| recordset_uuid | recordset_name | recordset_url | contact_name | contact_role | contact_email | n |
|:---|:---|:---|:---|:---|:---|---:|
| 0daed095-478a-4af6-abf5-18acb790fbb2 | MVZ Mammal Collection (Arctos) | <https://www.gbif.org/dataset/0daed095-478a-4af6-abf5-18acb790fbb2> | Chris Conroy | ORIGINATOR | <ondatra@berkeley.edu> | 45 |
| 0daed095-478a-4af6-abf5-18acb790fbb2 | MVZ Mammal Collection (Arctos) | <https://www.gbif.org/dataset/0daed095-478a-4af6-abf5-18acb790fbb2> | David Bloom | PROGRAMMER | <dbloom@vertnet.org> | 45 |
| 0daed095-478a-4af6-abf5-18acb790fbb2 | MVZ Mammal Collection (Arctos) | <https://www.gbif.org/dataset/0daed095-478a-4af6-abf5-18acb790fbb2> | Dusty McDonald | PROGRAMMER | <dustymc@gmail.com> | 45 |
| 0daed095-478a-4af6-abf5-18acb790fbb2 | MVZ Mammal Collection (Arctos) | <https://www.gbif.org/dataset/0daed095-478a-4af6-abf5-18acb790fbb2> | Eileen Lacey | POINT_OF_CONTACT | <ealacey@berkeley.edu> | 45 |
| 0daed095-478a-4af6-abf5-18acb790fbb2 | MVZ Mammal Collection (Arctos) | <https://www.gbif.org/dataset/0daed095-478a-4af6-abf5-18acb790fbb2> | James Patton | POINT_OF_CONTACT | <patton@berkeley.edu> | 45 |
| 0daed095-478a-4af6-abf5-18acb790fbb2 | MVZ Mammal Collection (Arctos) | <https://www.gbif.org/dataset/0daed095-478a-4af6-abf5-18acb790fbb2> | Michael Nachman | POINT_OF_CONTACT | <mnachman@berkeley.edu> | 45 |
| 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | KUBI Mammalogy Collection | <https://www.gbif.org/dataset/1d04e739-98a9-4e16-9970-8f8f3bf9e9e3> | Andrew Bentley | ORIGINATOR | <abentley@ku.edu> | 159 |
| 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | KUBI Mammalogy Collection | <https://www.gbif.org/dataset/1d04e739-98a9-4e16-9970-8f8f3bf9e9e3> | Dianna Krejsa | METADATA_AUTHOR | <krejsa@ku.edu> | 159 |
| 1d04e739-98a9-4e16-9970-8f8f3bf9e9e3 | KUBI Mammalogy Collection | <https://www.gbif.org/dataset/1d04e739-98a9-4e16-9970-8f8f3bf9e9e3> | Jocelyn Colella | CURATOR | <colella@ku.edu> | 159 |
| 26098c25-8f7f-4c71-97ac-1d3db181c65e | NMNH Material Samples (USNM) | <https://www.gbif.org/dataset/26098c25-8f7f-4c71-97ac-1d3db181c65e> | Thomas Orrell | ORIGINATOR | <orrellt@si.edu> | 85 |
| 26098c25-8f7f-4c71-97ac-1d3db181c65e | NMNH Material Samples (USNM) | <https://www.gbif.org/dataset/26098c25-8f7f-4c71-97ac-1d3db181c65e> | Informatics and Data Science Center, Digital Stewardship Team | ORIGINATOR | <informaticshelp@si.edu> | 85 |
| 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | Field Museum of Natural History (Zoology) Mammal Collection | <https://www.gbif.org/dataset/41fc5c40-5e81-496f-9733-6b5681b3b7a5> | Sharon Grant | ORIGINATOR | <sgrant@fieldmuseum.org> | 1498 |
| 41fc5c40-5e81-496f-9733-6b5681b3b7a5 | Field Museum of Natural History (Zoology) Mammal Collection | <https://www.gbif.org/dataset/41fc5c40-5e81-496f-9733-6b5681b3b7a5> | Adam Ferguson | METADATA_AUTHOR | <mammals@fieldmuseum.org> | 1498 |
| 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | Museum of Texas Tech University Mammalogy Collection | <https://www.gbif.org/dataset/4885f6dd-9c4d-4242-8ce7-24769a2cfd6d> |  | ORIGINATOR | <egilbert@ku.edu> | 78 |
| 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | Museum of Texas Tech University Mammalogy Collection | <https://www.gbif.org/dataset/4885f6dd-9c4d-4242-8ce7-24769a2cfd6d> |  | ADMINISTRATIVE_POINT_OF_CONTACT | <heath.garner@ttu.edu> | 78 |
| 4885f6dd-9c4d-4242-8ce7-24769a2cfd6d | Museum of Texas Tech University Mammalogy Collection | <https://www.gbif.org/dataset/4885f6dd-9c4d-4242-8ce7-24769a2cfd6d> | Robert D. Bradley | CONTENT_PROVIDER | <robert.bradley@ttu.edu> | 78 |
| 830eb5d0-f762-11e1-a439-00145eb45e9a | UWBM Mammalogy Collection (Arctos) | <https://www.gbif.org/dataset/830eb5d0-f762-11e1-a439-00145eb45e9a> | Jeff Bradley | ORIGINATOR | <jebrad@uw.edu> | 4 |
| 830eb5d0-f762-11e1-a439-00145eb45e9a | UWBM Mammalogy Collection (Arctos) | <https://www.gbif.org/dataset/830eb5d0-f762-11e1-a439-00145eb45e9a> | David Bloom | PROGRAMMER | <dbloom@vertnet.org> | 4 |
| 830eb5d0-f762-11e1-a439-00145eb45e9a | UWBM Mammalogy Collection (Arctos) | <https://www.gbif.org/dataset/830eb5d0-f762-11e1-a439-00145eb45e9a> | Dusty McDonald | POINT_OF_CONTACT | <dlmcdonald@alaska.edu> | 4 |
| 96ca66b4-f762-11e1-a439-00145eb45e9a | AMNH Mammal Collections | <https://www.gbif.org/dataset/96ca66b4-f762-11e1-a439-00145eb45e9a> | Tom Trombone | ORIGINATOR | <trombone@amnh.org> | 20 |
| 96ca66b4-f762-11e1-a439-00145eb45e9a | AMNH Mammal Collections | <https://www.gbif.org/dataset/96ca66b4-f762-11e1-a439-00145eb45e9a> | David Bloom | PROGRAMMER | <dbloom@vertnet.org> | 20 |
| 96ca66b4-f762-11e1-a439-00145eb45e9a | AMNH Mammal Collections | <https://www.gbif.org/dataset/96ca66b4-f762-11e1-a439-00145eb45e9a> | John Wieczorek | PROGRAMMER | <tuco@berkeley.edu> | 20 |
