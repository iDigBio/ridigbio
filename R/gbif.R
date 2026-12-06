## Internal helpers that run ridigbio queries against GBIF.
##
## iDigBio publishes its records to GBIF, where they are grouped under the
## iDigBio network. Every search in this package is limited to that network
## with rgbif::occ_search(networkKey = ...), and results are renamed to the
## field names that the iDigBio search API used, so code written for earlier
## versions of ridigbio keeps working.

# The GBIF network key for iDigBio. Can be overridden with
# options(ridigbio.network_key = "...") (e.g. for testing).
IDIGBIO_NETWORK_KEY <- "68e8e67a-43e6-44a3-8817-dc0e6b70f973"

# GBIF Backbone taxonomy, used to get numeric taxon keys for facets.
GBIF_BACKBONE_KEY <- "d7dddbf4-2cf0-4f39-9b2a-bb099caae36c"

# GBIF (like iDigBio) refuses to page past 100,000 results.
MAX_RESULTS <- 100000

ALL_MEDIA_TYPES <- "StillImage;MovingImage;Sound"

idigbio_network_key <- function() {
  getOption("ridigbio.network_key", IDIGBIO_NETWORK_KEY)
}

##' Run a search on GBIF limited to the iDigBio network.
##'
##' Thin wrapper around \code{rgbif::occ_search()} that always adds the iDigBio
##' network key and includes both present and absent records (as iDigBio did).
##' Not exported.
##' @param ... parameters passed to \code{rgbif::occ_search()}
##' @return the \code{rgbif::occ_search()} result
##' @keywords internal
gbif_occ_search <- function(...) {
  args <- list(...)
  args$networkKey <- idigbio_network_key()
  if (!"occurrenceStatus" %in% names(args)) {
    args["occurrenceStatus"] <- list(NULL)
  }
  do.call(rgbif::occ_search, args)
}

# Count matching records.
gbif_count <- function(params, ...) {
  if (isTRUE(attr(params, "no_match"))) {
    return(0L)
  }
  res <- do.call(gbif_occ_search, c(params, list(limit = 0), list(...)))
  as.integer(res$meta$count)
}

stop_too_many <- function() {
  stop(paste0(
    "You have requested more than 100,000 results. This functionality is ",
    "currently disabled. GBIF limits searches to 100,000 records; use ",
    "rgbif::occ_download() with networkKey = \"", IDIGBIO_NETWORK_KEY,
    "\" for larger requests."
  ), call. = FALSE)
}

# Fetch records with paging handled by rgbif. Returns the occ_search result
# with meta$count set to the total number of matching records.
gbif_fetch <- function(params, max_items = MAX_RESULTS, limit = 0, offset = 0,
                       ...) {
  if (max_items > MAX_RESULTS || (offset + max(limit, 0)) > MAX_RESULTS) {
    stop_too_many()
  }

  empty <- list(meta = list(count = 0L), data = NULL, media = NULL)
  if (isTRUE(attr(params, "no_match"))) {
    return(empty)
  }

  if (limit > 0) {
    n <- limit
    total <- NULL
  } else {
    total <- gbif_count(params, ...)
    if (total > max_items) {
      stop_too_many()
    }
    n <- min(max(total - offset, 0), MAX_RESULTS - offset)
  }

  if (n == 0) {
    empty$meta$count <- if (is.null(total)) 0L else total
    return(empty)
  }

  res <- do.call(gbif_occ_search, c(
    params, list(limit = n, start = offset), list(...)
  ))
  if (!is.null(total)) res$meta$count <- total
  res
}

## ---------------------------------------------------------------------------
## Field definitions
## ---------------------------------------------------------------------------

# One row per iDigBio indexed record field.
#   idig  - iDigBio field name
#   gbif  - GBIF column the value comes from
#   param - rgbif::occ_search() parameter used to search on the field
#   type  - iDigBio type, reported by idig_meta_fields()
#   out   - how to convert the GBIF value for output
#   q     - how to convert a query value into the GBIF parameter
#   facet - GBIF facet name used by idig_top_records()
record_fields <- function() {
  x <- utils::read.table(text = "
idig                  gbif                          param                         type     out        q        facet
uuid                  key                           gbifId                        string   id         id       NA
occurrenceid          occurrenceID                  occurrenceId                  string   raw        text     occurrenceId
catalognumber         catalogNumber                 catalogNumber                 string   lower      text     catalogNumber
recordnumber          recordNumber                  recordNumber                  string   lower      text     recordNumber
fieldnumber           fieldNumber                   fieldNumber                   string   lower      text     fieldNumber
institutioncode       institutionCode               institutionCode               string   lower      text     institutionCode
collectioncode        collectionCode                collectionCode                string   lower      text     collectionCode
basisofrecord         basisOfRecord                 basisOfRecord                 string   enum       enum     basisOfRecord
typestatus            typeStatus                    typeStatus                    string   lower      enum     typeStatus
kingdom               kingdom                       NA                            string   lower      taxon    kingdomKey
phylum                phylum                        NA                            string   lower      taxon    phylumKey
class                 class                         NA                            string   lower      taxon    classKey
order                 order                         NA                            string   lower      taxon    orderKey
family                family                        NA                            string   lower      taxon    familyKey
genus                 genus                         NA                            string   lower      taxon    genusKey
specificepithet       specificEpithet               NA                            string   lower      taxon    NA
infraspecificepithet  infraspecificEpithet          NA                            string   lower      taxon    NA
scientificname        scientificName                scientificName                string   canonical  taxon    scientificName
taxonrank             taxonRank                     NA                            string   lower      none     NA
highertaxon           higherClassification          NA                            string   lower      none     NA
commonname            vernacularName                NA                            string   lower      none     NA
country               countryCode                   country                       string   isoname    country  country
countrycode           countryCode                   country                       string   iso3       country  country
continent             continent                     continent                     string   enum       enum     continent
stateprovince         stateProvince                 stateProvince                 string   lower      text     stateProvince
county                county                        NA                            string   lower      none     NA
municipality          municipality                  NA                            string   lower      none     NA
locality              locality                      locality                      string   lower      text     NA
verbatimlocality      verbatimLocality              NA                            string   lower      none     NA
waterbody             waterBody                     waterBody                     string   lower      text     waterBody
geopoint              decimalLatitude               NA                            geo_point geopoint  geopoint NA
coordinateuncertainty coordinateUncertaintyInMeters coordinateUncertaintyInMeters float    num        num      NA
minelevation          elevation                     elevation                     float    num        num      NA
maxelevation          elevation                     elevation                     float    num        num      NA
mindepth              depth                         depth                         float    num        num      NA
maxdepth              depth                         depth                         float    num        num      NA
datecollected         eventDate                     eventDate                     date     date       date     NA
startdayofyear        startDayOfYear                startDayOfYear                integer  num        num      NA
collector             recordedBy                    recordedBy                    string   lower      text     recordedBy
recordset             datasetKey                    datasetKey                    string   raw        text     datasetKey
hasImage              key                           mediaType                     boolean  hasimage   hasimage NA
hasMedia              key                           mediaType                     boolean  hasmedia   hasmedia NA
mediarecords          key                           NA                            list     media      none     NA
flags                 issues                        issue                         list     flags      issue    issue
recordids             occurrenceID                  NA                            list     list       none     NA
institutionid         institutionID                 NA                            string   raw        none     NA
collectionid          collectionID                  NA                            string   raw        none     NA
datasetid             datasetID                     datasetId                     string   raw        text     NA
datemodified          modified                      NA                            date     raw        none     NA
", header = TRUE, stringsAsFactors = FALSE, na.strings = "NA")
  x
}

DEFAULT_RECORD_FIELDS <- c(
  "uuid", "occurrenceid", "catalognumber", "family", "genus",
  "scientificname", "country", "stateprovince", "geopoint",
  "data.dwc:eventDate", "data.dwc:year", "data.dwc:month", "data.dwc:day",
  "collector", "recordset"
)

# Fields of a media "record" built from a GBIF occurrence's media list.
media_fields <- function() {
  data.frame(
    idig = c(
      "uuid", "accessuri", "format", "type", "mediatype", "rights",
      "webstatement", "records", "recordset", "data.ac:accessURI",
      "data.dcterms:format", "data.dcterms:type", "data.dcterms:title",
      "data.dcterms:description", "data.dcterms:creator",
      "data.dcterms:rightsHolder", "data.dcterms:license",
      "data.dcterms:references", "data.dcterms:created"
    ),
    gbif = c(
      "identifier", "identifier", "format", "type", "type", "license",
      "license", "key", "datasetKey", "identifier", "format", "type",
      "title", "description", "creator", "rightsHolder", "license",
      "references", "created"
    ),
    type = rep("string", 19),
    stringsAsFactors = FALSE
  )
}

# Common Darwin Core terms that GBIF returns. Used by idig_meta_fields() for
# the "raw" subset; any GBIF column can be requested as "data.dwc:<term>".
RAW_DWC_TERMS <- c(
  "occurrenceID", "catalogNumber", "recordNumber", "fieldNumber",
  "institutionCode", "collectionCode", "institutionID", "collectionID",
  "basisOfRecord", "typeStatus", "preparations", "disposition",
  "otherCatalogNumbers", "recordedBy", "identifiedBy", "dateIdentified",
  "eventDate", "verbatimEventDate", "year", "month", "day", "startDayOfYear",
  "endDayOfYear", "habitat", "continent", "country", "countryCode",
  "stateProvince", "county", "municipality", "locality", "verbatimLocality",
  "waterBody", "island", "islandGroup", "decimalLatitude", "decimalLongitude",
  "geodeticDatum", "coordinateUncertaintyInMeters", "georeferencedBy",
  "georeferenceProtocol", "elevation", "elevationAccuracy", "depth",
  "depthAccuracy", "scientificName", "scientificNameAuthorship",
  "acceptedScientificName", "verbatimScientificName", "kingdom", "phylum",
  "class", "order", "family", "genus", "specificEpithet",
  "infraspecificEpithet", "taxonRank", "vernacularName", "sex", "lifeStage",
  "individualCount", "establishmentMeans", "occurrenceRemarks",
  "dynamicProperties", "associatedSequences", "rightsHolder", "license",
  "references", "modified", "datasetName", "ownerInstitutionCode"
)

## ---------------------------------------------------------------------------
## Value helpers
## ---------------------------------------------------------------------------

capitalize <- function(x) {
  x <- trimws(as.character(x))
  paste0(toupper(substr(x, 1, 1)), substring(x, 2))
}

or_values <- function(x) {
  paste(as.character(unlist(x)), collapse = ";")
}

basis_lookup <- c(
  preservedspecimen = "PRESERVED_SPECIMEN",
  fossilspecimen = "FOSSIL_SPECIMEN",
  livingspecimen = "LIVING_SPECIMEN",
  materialsample = "MATERIAL_SAMPLE",
  materialcitation = "MATERIAL_CITATION",
  humanobservation = "HUMAN_OBSERVATION",
  machineobservation = "MACHINE_OBSERVATION",
  observation = "OBSERVATION",
  occurrence = "OCCURRENCE"
)

to_enum <- function(x) {
  x <- tolower(trimws(as.character(x)))
  key <- gsub("[^a-z]", "", x)
  ifelse(key %in% names(basis_lookup), basis_lookup[key],
    toupper(gsub("[ -]+", "_", x))
  )
}

from_enum <- function(x) {
  tolower(gsub("_", "", x))
}

country_to_iso2 <- function(x) {
  x <- tolower(trimws(as.character(x)))
  out <- country_aliases$alpha2[match(x, country_aliases$name)]
  is_a2 <- is.na(out) & toupper(x) %in% iso_countries$alpha2
  out[is_a2] <- toupper(x[is_a2])
  is_a3 <- is.na(out) & toupper(x) %in% iso_countries$alpha3
  out[is_a3] <- iso_countries$alpha2[match(toupper(x[is_a3]),
                                           iso_countries$alpha3)]
  if (any(is.na(out))) {
    stop("Unrecognized country: ", paste(x[is.na(out)], collapse = ", "),
      ". Use a country name or an ISO 3166-1 code such as \"US\".",
      call. = FALSE
    )
  }
  out
}

iso2_to_name <- function(x) {
  nm <- iso_countries$name[match(toupper(x), iso_countries$alpha2)]
  ifelse(is.na(nm), tolower(x), nm)
}

iso2_to_iso3 <- function(x) {
  tolower(iso_countries$alpha3[match(toupper(x), iso_countries$alpha2)])
}

range_value <- function(v, field, fmt = identity) {
  if (!is.null(v[["gt"]]) || !is.null(v[["lt"]])) {
    warning("GBIF ranges are inclusive; treating 'gt'/'lt' on '", field,
      "' as 'gte'/'lte'.",
      call. = FALSE
    )
  }
  lo <- if (!is.null(v[["gte"]])) v[["gte"]] else v[["gt"]]
  hi <- if (!is.null(v[["lte"]])) v[["lte"]] else v[["lt"]]
  lo <- if (is.null(lo)) "*" else fmt(lo)
  hi <- if (is.null(hi)) "*" else fmt(hi)
  paste(lo, hi, sep = ",")
}

fmt_date <- function(x) substr(as.character(x), 1, 10)

# iDigBio data quality flags with a GBIF issue that means the same thing.
idigbio_flag_lookup <- c(
  rev_geocode_lat_sign = "PRESUMED_NEGATED_LATITUDE",
  rev_geocode_lon_sign = "PRESUMED_NEGATED_LONGITUDE",
  rev_geocode_flip = "PRESUMED_SWAPPED_COORDINATE",
  rev_geocode_mismatch = "COUNTRY_COORDINATE_MISMATCH",
  geopoint_datum_missing = "GEODETIC_DATUM_ASSUMED_WGS84"
)

# Accepts GBIF issue names (any case), rgbif issue abbreviations, or the
# iDigBio flags in idigbio_flag_lookup. Returns a vector: rgbif sends each
# value as its own issue parameter.
to_gbif_issue <- function(x) {
  x <- as.character(unlist(x))
  out <- toupper(x)
  known <- out %in% gbif_issue_codes$issue
  abbr <- !known & x %in% gbif_issue_codes$code
  out[abbr] <- gbif_issue_codes$issue[match(x[abbr], gbif_issue_codes$code)]
  flag <- !known & !abbr & tolower(x) %in% names(idigbio_flag_lookup)
  out[flag] <- idigbio_flag_lookup[tolower(x[flag])]
  bad <- !(known | abbr | flag)
  if (any(bad)) {
    stop("No GBIF issue matches the flag(s): ", paste(x[bad], collapse = ", "),
      ". Use GBIF issue names (see the rgbif issue documentation).",
      call. = FALSE
    )
  }
  unique(unname(out))
}

unsupported <- function(field, what = NULL) {
  stop("The query on '", field, "' ",
    if (is.null(what)) "is not supported" else paste0("(", what, ") is not supported"),
    " by GBIF searches.",
    call. = FALSE
  )
}

## ---------------------------------------------------------------------------
## Query translation: iDigBio rq -> rgbif::occ_search() parameters
## ---------------------------------------------------------------------------

add_param <- function(params, name, value) {
  if (!is.null(params[[name]]) && !identical(params[[name]], value)) {
    stop("More than one query term maps to the GBIF parameter '", name,
      "'. Combine them into one term.",
      call. = FALSE
    )
  }
  params[[name]] <- value
  params
}

# Resolve taxonomic terms to a single GBIF scientificName. GBIF includes all
# child taxa and synonyms of the matched name, so genus = "acer" becomes
# scientificName = "Acer".
taxon_param <- function(taxa) {
  if (length(taxa) == 0) return(NULL)
  for (nm in names(taxa)) {
    v <- taxa[[nm]]
    if (is.list(v) && !is.null(v$type)) {
      if (!identical(v$type, "exists")) {
        unsupported(nm, paste0("type = \"", v$type, "\""))
      }
      taxa[nm] <- list(NULL)
    }
  }
  taxa <- Filter(Negate(is.null), taxa)
  if (length(taxa) == 0) return(NULL)

  used <- NULL
  if (!is.null(taxa$scientificname)) {
    value <- capitalize(unlist(taxa$scientificname))
    used <- "scientificname"
  } else if (!is.null(taxa$specificepithet)) {
    if (is.null(taxa$genus) || length(unlist(taxa$genus)) != 1 ||
        length(unlist(taxa$specificepithet)) != 1) {
      stop("'specificepithet' can only be searched together with a single ",
        "'genus' value.",
        call. = FALSE
      )
    }
    value <- paste(capitalize(unlist(taxa$genus)),
                   tolower(unlist(taxa$specificepithet)))
    if (!is.null(taxa$infraspecificepithet)) {
      value <- paste(value, tolower(unlist(taxa$infraspecificepithet)))
    }
    used <- c("genus", "specificepithet", "infraspecificepithet")
  } else {
    for (rank in c("genus", "family", "order", "class", "phylum", "kingdom")) {
      if (!is.null(taxa[[rank]])) {
        value <- capitalize(unlist(taxa[[rank]]))
        used <- rank
        break
      }
    }
    if (is.null(used)) {
      stop("'infraspecificepithet' can only be searched together with ",
        "'genus' and 'specificepithet'.",
        call. = FALSE
      )
    }
  }
  ignored <- setdiff(names(taxa), used)
  if (length(ignored) > 0) {
    warning("Only the most specific taxon is sent to GBIF; ignoring: ",
      paste(ignored, collapse = ", "),
      call. = FALSE
    )
  }
  or_values(value)
}

# Find the occ_search() parameter for a raw "data.dwc:<term>" field.
raw_term_param <- function(term) {
  term <- sub("^data\\.", "", term)
  term <- sub("^[a-z]+:", "", term)
  formals_nms <- names(formals(rgbif::occ_search))
  formals_nms[match(tolower(term), tolower(formals_nms))]
}

translate_value <- function(params, field, spec, v) {
  kind <- spec$q
  param <- spec$param
  typed <- is.list(v) && !is.null(v$type)

  if (kind == "none") unsupported(field)

  if (kind == "geopoint") {
    if (!typed) unsupported(field, "plain values")
    if (v$type == "exists") return(add_param(params, "hasCoordinate", TRUE))
    if (v$type == "missing") return(add_param(params, "hasCoordinate", FALSE))
    if (v$type == "geo_bounding_box") {
      tl <- v$top_left
      br <- v$bottom_right
      if (tl$lon > br$lon) {
        unsupported(field, "boxes crossing the antimeridian")
      }
      params <- add_param(params, "decimalLatitude", paste(br$lat, tl$lat, sep = ","))
      return(add_param(params, "decimalLongitude", paste(tl$lon, br$lon, sep = ",")))
    }
    if (v$type == "geo_distance") {
      return(add_param(params, "geoDistance", paste(v$lat, v$lon, v$distance, sep = ",")))
    }
    unsupported(field, paste0("type = \"", v$type, "\""))
  }

  if (typed) {
    if (v$type == "fulltext") {
      return(add_param(params, "search", as.character(v$value)))
    }
    if (v$type == "range" && kind %in% c("num", "date", "text")) {
      fmt <- if (kind == "date") fmt_date else as.character
      value <- range_value(v, field, fmt)
      if (field %in% c("minelevation", "mindepth")) value <- sub(",.*$", ",*", value)
      if (field %in% c("maxelevation", "maxdepth")) value <- sub("^.*,", "*,", value)
      return(add_param(params, param, value))
    }
    unsupported(field, paste0("type = \"", v$type, "\""))
  }

  values <- unlist(v)
  value <- switch(kind,
    id = {
      if (!all(grepl("^[0-9]+$", values))) {
        warning("Records are identified by GBIF occurrence keys (numbers); ",
          "iDigBio UUIDs cannot be searched.",
          call. = FALSE
        )
        attr(params, "no_match") <- TRUE
        return(params)
      }
      or_values(values)
    },
    text = or_values(values),
    num = or_values(values),
    date = or_values(fmt_date(values)),
    enum = or_values(to_enum(values)),
    country = or_values(country_to_iso2(values)),
    issue = return(add_param(params, param, to_gbif_issue(values))),
    hasimage = ,
    hasmedia = {
      if (!all(tolower(as.character(values)) == "true")) {
        unsupported(field, "false")
      }
      if (kind == "hasimage") "StillImage" else ALL_MEDIA_TYPES
    },
    unsupported(field)
  )
  add_param(params, param, value)
}

##' Translate an iDigBio record query into rgbif::occ_search() parameters.
##'
##' Not exported.
##' @param rq iDigBio record query in nested list format
##' @return named list of parameters. If the query cannot match any GBIF
##' record the list has the attribute \code{no_match = TRUE}.
##' @keywords internal
rq_to_gbif <- function(rq) {
  params <- list()
  if (!is.list(rq) || length(rq) == 0) {
    return(params)
  }
  if (is.null(names(rq)) || any(names(rq) == "")) {
    stop("All rq terms must be named", call. = FALSE)
  }

  rf <- record_fields()
  taxa <- rq[names(rq) %in% rf$idig[rf$q == "taxon"]]
  params <- add_param(params, "scientificName", taxon_param(taxa))

  for (field in setdiff(names(rq), names(taxa))) {
    v <- rq[[field]]
    i <- match(field, rf$idig)
    if (is.na(i)) {
      if (!grepl("^data\\.", field)) {
        stop("Unknown or unsupported field '", field, "'. See ",
          "idig_meta_fields() for supported fields.",
          call. = FALSE
        )
      }
      param <- raw_term_param(field)
      if (is.na(param)) {
        warning("GBIF cannot search the raw field '", field, "' directly; ",
          "using a full-text search for its value instead.",
          call. = FALSE
        )
        value <- if (is.list(v) && !is.null(v$value)) v$value else unlist(v)
        params <- add_param(params, "search", paste(value, collapse = " "))
        next
      }
      spec <- list(param = param, q = "text")
    } else {
      spec <- as.list(rf[i, ])
    }
    params <- translate_value(params, field, spec, v)
  }
  params
}

##' Translate an iDigBio media query into GBIF parameters and local filters.
##'
##' Not exported.
##' @param mq iDigBio media query in nested list format
##' @return list with \code{params} (for occ_search) and \code{filters}
##' (applied to the media table after download)
##' @keywords internal
mq_to_gbif <- function(mq) {
  out <- list(params = list(mediaType = ALL_MEDIA_TYPES), filters = list())
  if (!is.list(mq) || length(mq) == 0) {
    return(out)
  }
  type_map <- c(
    images = "StillImage", image = "StillImage", stillimage = "StillImage",
    sounds = "Sound", sound = "Sound", video = "MovingImage",
    movingimage = "MovingImage"
  )
  for (field in names(mq)) {
    v <- mq[[field]]
    if (is.list(v) && !is.null(v$type)) {
      unsupported(field, paste0("media type = \"", v$type, "\""))
    }
    values <- as.character(unlist(v))
    if (field %in% c("mediatype", "type")) {
      gt <- type_map[tolower(values)]
      if (any(is.na(gt))) unsupported(field, paste(values, collapse = ", "))
      out$params$mediaType <- or_values(unique(gt))
    } else if (field == "records") {
      if (!all(grepl("^[0-9]+$", values))) {
        warning("Records are identified by GBIF occurrence keys (numbers); ",
          "iDigBio UUIDs cannot be searched.",
          call. = FALSE
        )
        attr(out$params, "no_match") <- TRUE
      }
      out$params$gbifId <- or_values(values)
    } else if (field == "recordset") {
      out$params$datasetKey <- or_values(values)
    } else if (field %in% c("format", "uuid", "accessuri", "rights",
                            "webstatement")) {
      out$filters[[field]] <- values
    } else {
      unsupported(field, "media field")
    }
  }
  out
}

## ---------------------------------------------------------------------------
## Result formatting: GBIF -> iDigBio column names
## ---------------------------------------------------------------------------

get_col <- function(data, name, n) {
  if (!is.null(data) && name %in% colnames(data)) {
    x <- data[[name]]
    if (is.list(x)) {
      x <- vapply(x, function(z) {
        if (length(z) == 0) NA_character_ else paste(unlist(z), collapse = ", ")
      }, "")
    }
    x
  } else {
    rep(NA_character_, n)
  }
}

# Scientific name without authorship, like iDigBio's scientificname. rgbif
# does not return scientificNameAuthorship, so the name is rebuilt from its
# parts.
canonical_name <- function(data, n) {
  col <- function(nm) as.character(get_col(data, nm, n))
  sn <- col("scientificName")
  gen <- col("genericName")
  sp <- col("specificEpithet")
  infra <- col("infraspecificEpithet")
  rank <- toupper(col("taxonRank"))
  marker <- c(SUBSPECIES = "subsp.", VARIETY = "var.", FORM = "f.")

  out <- sn
  has_sp <- !is.na(gen) & !is.na(sp)
  out[has_sp] <- paste(gen[has_sp], sp[has_sp])
  has_infra <- has_sp & !is.na(infra)
  m <- unname(marker[rank[has_infra]])
  out[has_infra] <- ifelse(is.na(m),
    paste(out[has_infra], infra[has_infra]),
    paste(out[has_infra], m, infra[has_infra])
  )
  for (r in c("genus", "family", "order", "class", "phylum", "kingdom")) {
    use <- !has_sp & rank == toupper(r)
    if (any(use)) {
      v <- col(r)
      out[use & !is.na(v)] <- v[use & !is.na(v)]
    }
  }
  tolower(out)
}

# Map of occurrence key -> list of media items, from occ_search()$media.
media_by_key <- function(media) {
  out <- list()
  for (m in media) {
    if (length(m) == 0) next
    inner <- m[[1]]
    key <- as.character(inner$key)
    if (length(key) == 0) key <- names(m)[1]
    nms <- names(inner)
    if (is.null(nms)) nms <- rep("", length(inner))
    items <- inner[nms == ""]
    items <- Filter(function(z) is.list(z) && !is.null(z$identifier), items)
    if (length(items) > 0) out[[key]] <- items
  }
  out
}

record_column <- function(field, res, rf, n) {
  data <- res$data
  i <- match(field, rf$idig)
  if (is.na(i)) {
    # raw data field, e.g. data.dwc:eventDate -> GBIF column eventDate
    term <- sub("^data\\.", "", field)
    term <- sub("^[a-z]+:", "", term)
    cols <- colnames(data)
    j <- match(tolower(term), tolower(cols))
    return(if (is.na(j)) rep(NA_character_, n) else get_col(data, cols[j], n))
  }
  spec <- rf[i, ]
  x <- get_col(data, spec$gbif, n)
  switch(spec$out,
    id = as.character(x),
    raw = x,
    num = suppressWarnings(as.numeric(x)),
    lower = tolower(x),
    enum = from_enum(x),
    iso3 = iso2_to_iso3(x),
    isoname = ifelse(is.na(x), NA_character_, iso2_to_name(x)),
    date = fmt_date(x),
    canonical = canonical_name(data, n),
    list = lapply(as.character(x), function(z) {
      if (is.na(z) || !nzchar(z)) character() else strsplit(z, ",\\s*")[[1]]
    }),
    flags = lapply(as.character(x), function(z) {
      if (is.na(z) || !nzchar(z)) return(character())
      codes <- strsplit(z, ",\\s*")[[1]]
      full <- gbif_issue_codes$issue[match(codes, gbif_issue_codes$code)]
      tolower(ifelse(is.na(full), codes, full))
    }),
    media = {
      mk <- media_by_key(res$media)
      lapply(as.character(x), function(k) {
        vapply(mk[[k]], function(z) as.character(z$identifier), "")
      })
    },
    hasimage = ,
    hasmedia = {
      mk <- media_by_key(res$media)
      vapply(as.character(x), function(k) {
        items <- mk[[k]]
        if (spec$out == "hasimage") {
          any(vapply(items, function(z) identical(z$type, "StillImage"), TRUE))
        } else {
          length(items) > 0
        }
      }, TRUE, USE.NAMES = FALSE)
    },
    x
  )
}

# Expand "geopoint" into "geopoint.lon" and "geopoint.lat".
expand_fields <- function(fields) {
  out <- character()
  for (f in fields) {
    out <- c(out, if (f == "geopoint") c("geopoint.lon", "geopoint.lat") else f)
  }
  out
}

##' Convert an rgbif occurrence search result to an iDigBio-style data.frame.
##'
##' Not exported.
##' @param res result of \code{rgbif::occ_search()}
##' @param fields iDigBio field names to return
##' @return data.frame
##' @keywords internal
gbif_records_to_df <- function(res, fields) {
  rf <- record_fields()
  data <- res$data
  n <- if (is.null(data)) 0L else nrow(data)
  cols <- list()
  for (f in fields) {
    if (f == "geopoint") {
      cols[["geopoint.lon"]] <- suppressWarnings(as.numeric(get_col(data, "decimalLongitude", n)))
      cols[["geopoint.lat"]] <- suppressWarnings(as.numeric(get_col(data, "decimalLatitude", n)))
    } else {
      x <- record_column(f, res, rf, n)
      cols[[f]] <- if (is.list(x)) I(x) else x
    }
  }
  df <- as.data.frame(cols, stringsAsFactors = FALSE, optional = TRUE)
  if (n == 0) {
    df <- df[0, , drop = FALSE]
  }
  for (f in names(df)) {
    if (inherits(df[[f]], "AsIs")) class(df[[f]]) <- setdiff(class(df[[f]]), "AsIs")
  }
  colnames(df) <- expand_fields(fields)
  rownames(df) <- NULL
  df
}

##' Convert an rgbif occurrence search result to an iDigBio-style media table.
##'
##' One row per media item. Not exported.
##' @param res result of \code{rgbif::occ_search()}
##' @return data.frame with every media field
##' @keywords internal
gbif_media_to_df <- function(res) {
  mf <- media_fields()
  mk <- media_by_key(res$media)
  dataset <- character()
  if (!is.null(res$data) && nrow(res$data) > 0) {
    dataset <- stats::setNames(
      as.character(res$data$datasetKey), as.character(res$data$key)
    )
  }
  type_names <- c(StillImage = "images", Sound = "sounds", MovingImage = "video")
  rows <- list()
  for (key in names(mk)) {
    for (item in mk[[key]]) {
      item$key <- key
      item$datasetKey <- unname(dataset[key])
      row <- lapply(seq_len(nrow(mf)), function(i) {
        v <- item[[mf$gbif[i]]]
        if (is.null(v) || length(v) == 0) NA_character_ else as.character(v[[1]])
      })
      names(row) <- mf$idig
      rows[[length(rows) + 1]] <- row
    }
  }
  if (length(rows) == 0) {
    df <- as.data.frame(
      stats::setNames(replicate(nrow(mf), character(), simplify = FALSE), mf$idig),
      stringsAsFactors = FALSE, optional = TRUE
    )
  } else {
    df <- do.call(rbind, lapply(rows, as.data.frame,
      stringsAsFactors = FALSE,
      optional = TRUE
    ))
  }
  colnames(df) <- mf$idig
  df$mediatype <- unname(ifelse(df$mediatype %in% names(type_names),
    type_names[df$mediatype], tolower(df$mediatype)
  ))
  rownames(df) <- NULL
  df
}

# Sort locally; GBIF has no sort parameter.
sort_df <- function(df, sort) {
  if (inherits(sort, "logical") || length(sort) == 0 || nrow(df) < 2) {
    return(df)
  }
  keys <- lapply(sort, function(s) {
    if (!s %in% colnames(df)) {
      stop("Sort field '", s, "' must also be a returned field.", call. = FALSE)
    }
    df[[s]]
  })
  df[do.call(order, c(keys, list(na.last = TRUE))), , drop = FALSE]
}

## ---------------------------------------------------------------------------
## Attribution
## ---------------------------------------------------------------------------

.ridigbio_cache <- new.env(parent = emptyenv())

first_value <- function(x) {
  if (is.null(x) || length(x) == 0) return(NA_character_)
  v <- unlist(x)
  if (length(v) == 0) NA_character_ else as.character(v[[1]])
}

# GBIF dataset contacts (a data.frame or a list of lists) in the shape
# iDigBio used: first_name, last_name, email, role.
parse_contacts <- function(x) {
  if (is.null(x) || length(x) == 0) return(list())
  if (is.list(x) && !is.data.frame(x) && length(x) == 1 &&
      is.data.frame(x[[1]])) {
    x <- x[[1]]
  }
  rows <- if (is.data.frame(x)) {
    lapply(seq_len(nrow(x)), function(i) lapply(x, function(col) col[[i]]))
  } else {
    x
  }
  lapply(rows, function(r) {
    list(
      first_name = first_value(r$firstName),
      last_name = first_value(r$lastName),
      email = first_value(r$email),
      role = first_value(r$type)
    )
  })
}

dataset_entry <- function(key, title, description, license, homepage,
                          contacts) {
  homepage <- first_value(homepage)
  list(
    uuid = key,
    name = first_value(title),
    description = first_value(description),
    data_rights = first_value(license),
    url = if (is.na(homepage)) paste0("https://www.gbif.org/dataset/", key) else homepage,
    gbif_url = paste0("https://www.gbif.org/dataset/", key),
    contacts = parse_contacts(contacts)
  )
}

dataset_info <- function(key) {
  cache <- .ridigbio_cache$datasets
  if (is.null(cache)) cache <- list()
  if (is.null(cache[[key]])) {
    d <- tryCatch(rgbif::dataset_get(key), error = function(e) NULL)
    cache[[key]] <- dataset_entry(
      key, d[["title"]], d[["description"]], d[["license"]],
      d[["homepage"]], d[["contacts"]]
    )
    .ridigbio_cache$datasets <- cache
  }
  cache[[key]]
}

# Cache the title, license and contacts of every dataset in the iDigBio
# network with a few paged requests, instead of one request per dataset.
# Runs once per session.
load_network_datasets <- function() {
  if (isTRUE(.ridigbio_cache$network_loaded)) return(invisible())
  .ridigbio_cache$network_loaded <- TRUE
  cache <- .ridigbio_cache$datasets
  if (is.null(cache)) cache <- list()
  page <- 1000
  for (i in 0:19) {
    res <- tryCatch(
      rgbif::network_constituents(idigbio_network_key(),
        limit = page, start = i * page
      ),
      error = function(e) NULL
    )
    if (is.null(res) || NROW(res) == 0) break
    col <- function(name, j) if (name %in% names(res)) res[[name]][[j]] else NULL
    for (j in seq_len(nrow(res))) {
      key <- first_value(col("datasetKey", j))
      if (is.na(key)) next
      cache[[key]] <- dataset_entry(
        key, col("title", j), col("description", j), col("license", j),
        col("homepage", j), col("contacts", j)
      )
    }
    if (nrow(res) < page) break
  }
  .ridigbio_cache$datasets <- cache
  invisible()
}

##' Build the attribution list for a set of GBIF records.
##'
##' One entry per dataset (iDigBio recordset) with its GBIF title, license
##' and the number of returned records. Not exported.
##' @param dataset_keys vector of GBIF datasetKey values
##' @return list
##' @keywords internal
build_attribution <- function(dataset_keys) {
  dataset_keys <- as.character(dataset_keys[!is.na(dataset_keys)])
  if (length(dataset_keys) == 0 ||
      !isTRUE(getOption("ridigbio.attribution", TRUE))) {
    return(list())
  }
  counts <- table(dataset_keys)
  uncached <- setdiff(names(counts), names(.ridigbio_cache$datasets))
  if (length(uncached) > 10) load_network_datasets()
  lapply(names(counts), function(k) {
    a <- dataset_info(k)
    a$itemCount <- as.integer(counts[[k]])
    a
  })
}

## ---------------------------------------------------------------------------
## Facets (top records)
## ---------------------------------------------------------------------------

taxon_name <- function(key) {
  cache <- .ridigbio_cache$taxa
  if (is.null(cache)) cache <- list()
  k <- as.character(key)
  if (is.null(cache[[k]])) {
    nm <- tryCatch(
      rgbif::name_usage(key = as.numeric(key))$data$canonicalName[1],
      error = function(e) NA_character_
    )
    cache[[k]] <- if (is.null(nm) || is.na(nm)) k else tolower(nm)
    .ridigbio_cache$taxa <- cache
  }
  cache[[k]]
}

# Taxon key facets are only meaningful with the numeric GBIF Backbone keys.
backbone_params <- function() {
  if ("checklistKey" %in% names(formals(rgbif::occ_search))) {
    list(checklistKey = GBIF_BACKBONE_KEY)
  } else {
    list()
  }
}

facet_spec <- function(field, type = "records") {
  if (type == "media" && field == "mediatype") {
    return(list(
      facet = "mediaType",
      label = function(x) {
        m <- c(StillImage = "images", Sound = "sounds", MovingImage = "video")
        ifelse(x %in% names(m), m[x], tolower(x))
      },
      filter = function(x) list(mediaType = x)
    ))
  }
  rf <- record_fields()
  i <- match(field, rf$idig)
  if (is.na(i) || is.na(rf$facet[i])) {
    stop("Cannot summarize by '", field, "' with GBIF.", call. = FALSE)
  }
  facet <- rf$facet[i]
  spec <- list(
    facet = facet,
    label = function(x) tolower(x),
    filter = function(x) stats::setNames(list(x), facet),
    extra = list()
  )
  if (grepl("Key$", facet) && facet != "datasetKey") {
    spec$extra <- backbone_params()
    spec$label <- function(x) vapply(x, taxon_name, "", USE.NAMES = FALSE)
    spec$filter <- function(x) c(stats::setNames(list(x), facet), backbone_params())
  } else if (field == "country") {
    spec$label <- iso2_to_name
  } else if (field == "countrycode") {
    spec$label <- iso2_to_iso3
  } else if (rf$out[i] == "enum") {
    spec$label <- from_enum
  } else if (field == "recordset") {
    spec$label <- identity
  }
  spec
}

# Recursive facet summary in the iDigBio "top" format.
gbif_top <- function(params, top_fields, count, type = "records", ...) {
  field <- top_fields[[1]]
  spec <- facet_spec(field, type)
  p <- utils::modifyList(params, if (is.null(spec$extra)) list() else spec$extra)
  if (isTRUE(attr(params, "no_match"))) {
    return(stats::setNames(list(0L, list()), c("itemCount", field)))
  }
  res <- do.call(gbif_occ_search, c(
    p, list(limit = 0, facet = spec$facet, facetLimit = count), list(...)
  ))
  fac <- if (length(res$facets) > 0) res$facets[[1]] else NULL
  out <- list()
  if (!is.null(fac) && nrow(fac) > 0) {
    labels <- spec$label(as.character(fac$name))
    for (j in seq_len(nrow(fac))) {
      entry <- list(itemCount = as.integer(fac$count[j]))
      if (length(top_fields) > 1) {
        sub_params <- utils::modifyList(params, spec$filter(as.character(fac$name[j])))
        sub <- gbif_top(sub_params, top_fields[-1], count, type, ...)
        entry[[top_fields[[2]]]] <- sub[[top_fields[[2]]]]
      }
      out[[labels[j]]] <- entry
    }
  }
  result <- list(itemCount = as.integer(res$meta$count))
  result[[field]] <- out
  result
}
