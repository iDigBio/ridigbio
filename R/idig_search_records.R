##' Function to query iDigBio specimen records (served through GBIF)
##'
##' Wraps \code{\link{idig_search}} to provide defaults specific to searching
##' specimen records. Using this function instead of \code{\link{idig_search}}
##' directly is recommened.
##'
##' iDigBio records are retrieved from GBIF with \code{rgbif::occ_search()},
##' restricted to the iDigBio network
##' (networkKey \code{68e8e67a-43e6-44a3-8817-dc0e6b70f973}). Queries keep the
##' iDigBio nested list format and are translated to GBIF search parameters:
##' \preformatted{
##' rq <- list("scientificname" = list("type" = "exists"),
##'            "family" = "asteraceae")
##' }
##' \itemize{
##' \item Taxon fields (\code{kingdom}, \code{phylum}, \code{class},
##' \code{order}, \code{family}, \code{genus}, \code{scientificname}, and
##' \code{genus} + \code{specificepithet}) become a GBIF \code{scientificName}
##' search, which includes child taxa and synonyms. Only the most specific
##' taxon is used.
##' \item \code{country} accepts country names or ISO codes; it is sent to GBIF
##' as a 2-letter code.
##' \item A vector of values is an OR search, as in iDigBio.
##' \item Supported query types: \code{exists}/\code{missing} on
##' \code{geopoint}, \code{geo_bounding_box}, \code{geo_distance},
##' \code{range} (dates and numbers) and \code{fulltext}.
##' \item Raw fields such as \code{"data.dwc:year"} are searched with the
##' matching GBIF parameter when one exists, otherwise with a full-text search
##' (with a warning).
##' \item Unsupported fields or query types stop with an error rather than
##' silently returning different results.
##' }
##' See \code{\link{idig_meta_fields}} for the supported fields.
##'
##' Returned \code{"data.dwc:<term>"} fields hold the value of that Darwin
##' Core term in GBIF's search results, which for most terms is GBIF's
##' interpreted value rather than the verbatim value the provider sent. Use
##' \code{\link{idig_view_records}} to see a record's verbatim data.
##' \code{flags} holds GBIF issue names (e.g. "coordinate_rounded"); a few
##' iDigBio flags such as "rev_geocode_flip" can still be searched and are
##' matched to the equivalent GBIF issue.
##'
##' Identifiers come from GBIF: \code{uuid} is the GBIF occurrence key and
##' \code{recordset} is the GBIF dataset key. iDigBio UUIDs cannot be used.
##'
##' All matching results are returned up to the max_items cap (default
##' 100,000), which is also the most GBIF will page through. For larger
##' requests use \code{rgbif::occ_download()} with the iDigBio networkKey.
##' Use \code{\link{idig_count_records}} to find out how many records a query
##' will return; it is fast.
##'
##' Limit and offset are availible if manual paging of results is needed
##' though the max_items cap still applies. The item count comes from the
##' results header not the count of actual records in the limit/offset window.
##'
##' Return is a data.frame containing the requested fields (or the default
##' fields). Attribution (one entry per GBIF dataset) and the total item count
##' are attached to the data.frame's attributes. (I.e. \code{attributes(df)})
##' @title Searching of iDigBio records
##' @param rq iDigBio record query in nested list format
##' @param fields vector of fields that will be contained in the data.frame,
##' limited set returned by default, use "all" to get all indexed fields
##' @param max_items maximum number of results allowed to be retrieved (fail
##' -safe)
##' @param limit maximum number of results returned
##' @param offset number of results to skip before returning results
##' @param sort vector of fields to sort the returned data.frame by (sorting
##' is done locally on the retrieved records)
##' @param ... additional parameters passed to \code{rgbif::occ_search()}
##' @return A data frame with fields requested or the following default fields:
##' \itemize{
##' \item{uuid: GBIF occurrence key.}   
##' \item{[occurrenceID](https://dwc.tdwg.org/list/#dwc_occurrenceID)}  
##' \item{[catalognumber](https://rs.tdwg.org/dwc/terms/catalogNumber)}   
##' \item{[family](https://rs.tdwg.org/dwc/terms/family) - may be reassigned by iDigBio}   
##' \item{[genus](https://dwc.tdwg.org/list/#dwc_genus) - may be reassigned by iDigBio}   
##' \item{[scientificname](https://rs.tdwg.org/dwc/terms/scientificName) - may be reassigned by iDigBio}   
##' \item{[country](https://rs.tdwg.org/dwc/terms/country) - may be modified by iDigBio}   
##' \item{[stateprovince](https://rs.tdwg.org/dwc/terms/stateProvince) }   
##' \item{geopoint: GBIF decimalLongitude/decimalLatitude, returned as
##' geopoint.lon and geopoint.lat.}     
##' \item{[data.dwc:eventDate](https://dwc.tdwg.org/list/#dwc_eventDate)}   
##' \item{[data.dwc:year](https://dwc.tdwg.org/list/#dwc_year)}   
##' \item{[data.dwc:month](https://dwc.tdwg.org/list/#dwc_month)}   
##' \item{[data.dwc:day](https://dwc.tdwg.org/list/#dwc_day)}   
##' \item{collector: GBIF recordedBy.}      
##' \item{recordset: GBIF dataset key.}   
##' }  
##' @author Matthew Collins
##' @examples
##' \dontrun{
##' # Simple example of retriving records in a genus:
##' idig_search_records(rq=list(genus="acer"), limit=10)
##'
##' # This complex query shows that booleans passed to the API are represented
##' # as strings in R, fields used in the query don't have to be returned, and
##' # the syntax for accessing raw data fields:
##' idig_search_records(rq=list("hasImage"="true", genus="acer"),
##'             fields=c("uuid", "data.dwc:verbatimLatitude"), limit=100)
##'
##' # Full-text search, returning a raw Darwin Core field:
##' idig_search_records(rq=list(genus="acer",
##'                             "data.dwc:dynamicProperties"="parasite"),
##'             fields=c("uuid", "data.dwc:dynamicProperties"), limit=100)
##'
##' # Retriving a data.frame for use with MaxEnt. Notice geopoint is expanded
##' # to two columns in the data.frame: gepoint.lat and geopoint.lon:
##' df <- idig_search_records(rq=list(genus="acer", geopoint=list(type="exists")),
##'           fields=c("uuid", "geopoint"), limit=10)
##' write.csv(df[c("uuid", "geopoint.lon", "geopoint.lat")],
##'           file="acer_occurrences.csv", row.names=FALSE)
##'
##' }
##' @export
##'

idig_search_records <- function(rq, fields = FALSE, max_items = 100000, limit = 0,
                                offset = 0, sort = FALSE, ...) {
  # Validate inputs
  if (!(inherits(rq, "list"))) {
    stop("rq is not a list")
  }

  if (!(length(rq) > 0)) {
    stop("rq must not be 0 length")
  }

  if (inherits(fields, "logical") && fields == FALSE) {
    fields <- DEFAULT_RECORD_FIELDS
  }

  fields_eq_all <- length(fields) == 1 && fields == "all"
  if (!fields_eq_all && !(inherits(fields, "character"))) {
    stop("Invalid value for fields")
  }

  idig_search(
    rq = rq, fields = fields, max_items = max_items, limit = limit,
    offset = offset, sort = sort, ...
  )
}
