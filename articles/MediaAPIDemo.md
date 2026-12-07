# Media API Demo

Code here written by [Erica
Krimmel](https://orcid.org/0000-0003-3192-0080), and updated for GBIF.

## General Overview

In this demo we will cover how to:

1.  Write a query to search for specimens using `idig_search_media`
2.  Download media records

## Load Packages

``` r

# Load core libraries; install these packages if you have not already
library(ridigbio)
library(tidyverse)

# Load library for making nice HTML output
library(kableExtra)
```

## Write a query to search for specimen records

First, you need to find all the media records for which you are
interested in downloading media files. Do this using the
`idig_search_media` function from the ridigbio package, which allows you
to search for media based on data contained in linked specimen records,
like species or collecting locality. Media are part of each specimen
record on GBIF, so you get one row per media file. In this example, we
want to search for images of herbarium specimens of species in the genus
*Acer* that were collected in the United States.

``` r

# Edit the fields (e.g. `genus`) and values (e.g. "acer") in `list()`
# to adjust your query and the fields (e.g. `uuid`) in `fields` to adjust the
# columns returned in your results; edit the number after `limit` to adjust the
# number of records you will retrieve images for
records <- idig_search_media(rq =
  list(genus = "acer",
       country = "united states"),
  mq = list(mediatype = "images"),
  fields = c("accessuri",
             "rights",
             "format",
             "records"),
  limit = 10)
```

The result of the code above is a data frame called `records`:

| accessuri | rights | format | records |
|:---|:---|:---|:---|
| <https://nansh.org/media/nansh/VT/UVMVT345/UVMVT345626.jpg> | NA | image/jpeg | 6556222305 |
| <https://s3.amazonaws.com/huhspecimenimages/JPG/02756438.jpg> | <https://huh.harvard.edu/access-digital-reproductions-works-public-domain> | image/jpeg | 6558603302 |
| <https://s3.amazonaws.com/huhspecimenimages/JPG/02756440.jpg> | <https://huh.harvard.edu/access-digital-reproductions-works-public-domain> | image/jpeg | 6558684331 |
| <https://media01.symbiota.org/media/cch2/LOB/LOB125/LOB125136.jpg> | NA | image/jpeg | 5101045326 |
| <https://web.corral.tacc.utexas.edu/brit/BRIT/BRIT1153000/BRIT1153453.jpg> | NA | image/jpeg | 5833070634 |
| <https://images.chrb.njaes.rutgers.edu/2025_09_30/CHRB0141555.jpg> | <http://creativecommons.org/licenses/by-nc/4.0/> | image/jpeg | 5833298352 |
| <https://sernecportal.org/media/sernec/UNCC_UNCC/UNCC_52/UNCC_52174.JPG> | NA | image/jpeg | 6161438349 |
| <https://cdn.floridamuseum.ufl.edu/Herbarium/d75314ed-f6db-4a2f-8e28-5b2e82153b40> | <http://creativecommons.org/licenses/by-nc/4.0/> | image/jpeg | 6186459867 |
| <https://s3.amazonaws.com/huhspecimenimages/JPG/02756371.jpg> | <https://huh.harvard.edu/access-digital-reproductions-works-public-domain> | image/jpeg | 6558617325 |
| <https://s3.amazonaws.com/huhspecimenimages/JPG/02756374.jpg> | <https://huh.harvard.edu/access-digital-reproductions-works-public-domain> | image/jpeg | 6558620302 |

## Generate a list of URLs

Now that we know what media records are of interest to us, we need to
isolate the URLs that link to the actual media files so that we can
download them. The files are hosted by the data provider, and the
`accessuri` field holds their address.

``` r

# Assemble a vector of download URLs from `records`
mediaurl <- records$accessuri
```

This vector looks like this:

``` r

mediaurl
```

    ##  [1] "https://nansh.org/media/nansh/VT/UVMVT345/UVMVT345626.jpg"                       
    ##  [2] "https://s3.amazonaws.com/huhspecimenimages/JPG/02756438.jpg"                     
    ##  [3] "https://s3.amazonaws.com/huhspecimenimages/JPG/02756440.jpg"                     
    ##  [4] "https://media01.symbiota.org/media/cch2/LOB/LOB125/LOB125136.jpg"                
    ##  [5] "https://web.corral.tacc.utexas.edu/brit/BRIT/BRIT1153000/BRIT1153453.jpg"        
    ##  [6] "https://images.chrb.njaes.rutgers.edu/2025_09_30/CHRB0141555.jpg"                
    ##  [7] "https://sernecportal.org/media/sernec/UNCC_UNCC/UNCC_52/UNCC_52174.JPG"          
    ##  [8] "https://cdn.floridamuseum.ufl.edu/Herbarium/d75314ed-f6db-4a2f-8e28-5b2e82153b40"
    ##  [9] "https://s3.amazonaws.com/huhspecimenimages/JPG/02756371.jpg"                     
    ## [10] "https://s3.amazonaws.com/huhspecimenimages/JPG/02756374.jpg"

## Download media

We can use the download URLs that we assembled in the step above to go
and download each media file. We will name each file after the GBIF
occurrence key of its specimen (the `records` field) and its position in
the list.

``` r

# Create a new directory to save media files in
dir.create("jpgs")

# Assemble another vector of file paths to use when saving media; please note
# that it's probably not a great idea to assume these files are all jpgs, as
# we're doing here...
mediapath <- paste0("jpgs/", records$records, "_", seq_along(mediaurl), ".jpg")

# Add a check to deal with URLs that are broken links
possibly_download.file <- purrr::possibly(download.file,
                                          otherwise = "cannot download")

# Iterate through the action of downloading whatever file is at each URL;
# mode = "wb" keeps image files intact on Windows
purrr::walk2(.x = mediaurl,
             .y = mediapath,
             possibly_download.file,
             mode = "wb")
```

You should now have a folder with ten downloaded images. Note that we
only downloaded ten images here for brevity’s sake, but you can increase
this using the `limit` argument in the first step.
