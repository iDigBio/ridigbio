##' Function to query iDigBio media records (served through GBIF)
##'
##' Also see \code{\link{idig_search_records}} for the full examples of all the
##' parameters related to searching iDigBio.
##'
##' Wraps \code{\link{idig_search}} to provide defaults specific to searching
##' media records. Record queries and media queries objects are allowed
##' (rq and mq parameters) and media records returned will match the
##' requirements of both.
##'
##' GBIF stores media as part of each occurrence, so this function searches
##' iDigBio occurrences on GBIF that have media and returns one row per media
##' item. Supported \code{mq} fields are \code{mediatype} ("images",
##' "sounds", "video"), \code{records} (GBIF occurrence keys),
##' \code{recordset} (GBIF dataset keys), and \code{format}, \code{uuid},
##' \code{accessuri}, \code{rights} and \code{webstatement}, which are
##' matched after download. \code{limit}, \code{offset} and
##' \code{max_items} count occurrences, and the \code{itemCount} attribute
##' is the number of matching occurrences with media.
##'
##' This function defaults to returning all media fields.
##' @title Searching of iDigBio media records
##' @param mq iDigBio media query in nested list format
##' @param rq iDigBio record query in nested list format
##' @param fields vector of fields that will be contained in the data.frame,
##' defaults to "all" which is all media fields
##' @param max_items maximum number of results allowed to be retrieved (fail
##' -safe)
##' @param limit maximum number of results returned
##' @param offset number of results to skip before returning results
##' @param sort vector of fields to sort the returned data.frame by
##' @param ... additional parameters passed to \code{rgbif::occ_search()}
##' @return A data frame with fields requested or the following default fields: 
##' \itemize{  
##' \item{uuid: the media URL (GBIF has no separate media identifier).}
##' \item{[accessuri](https://ac.tdwg.org/termlist/#ac_accessURI) }  
##' \item{[format](https://purl.org/dc/terms/format) }          
##' \item{[type](https://purl.org/dc/terms/type): StillImage, Sound or MovingImage.}          
##' \item{mediatype: images, sounds or video.}          
##' \item{[rights](https://purl.org/dc/terms/rights)}          
##' \item{[webstatement](https://developer.adobe.com/xmp/docs/XMPNamespaces/xmpRights/)}          
##' \item{records: GBIF occurrence key of the associated record; matches
##' the uuid column of \\code{\\link{idig_search_records}}.}          
##' \item{recordset: GBIF dataset key.}          
##' \item{data.ac:accessURI, data.dcterms:format, data.dcterms:type,
##' data.dcterms:title, data.dcterms:description, data.dcterms:creator,
##' data.dcterms:rightsHolder, data.dcterms:license, data.dcterms:references,
##' data.dcterms:created: the media fields as published to GBIF.}
##' }
##' 
##' @author Matthew Collins
##' @examples
##' \dontrun{
##' # Searching for media using a query on related specimen information - first
##' # 10 media records with image URIs related to a specimen in the genus Acer:
##' df <- idig_search_media(rq=list(genus="acer"),
##'                         mq=list(mediatype="images"),
##'                         fields=c("uuid","data.ac:accessURI"), limit=10)
##' }
##' @export
##'
idig_search_media <- function(mq = FALSE, rq = FALSE, fields = FALSE,
                              max_items = 100000, limit = 0, offset = 0, sort = FALSE,
                              ...) {
  DEFAULT_FIELDS <- "all"

  if (!(length(mq) > 0) && !(length(rq) > 0)) {
    stop("mq or rq must not be 0 length")
  }

  if (inherits(fields, "logical") && fields == FALSE) {
    fields <- DEFAULT_FIELDS
  }

  fields_eq_all <- (length(fields) == 1 && fields == "all")
  fields_are_char <- inherits(fields, "character")
  if (!fields_eq_all && !fields_are_char) {
    stop("Invalid value for fields")
  }

  idig_search(
    type = "media", mq = mq, rq = rq, fields = fields, max_items = max_items,
    limit = limit, offset = offset, sort = sort, ...
  )
}
