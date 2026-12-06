##' List of fields in iDigBio.
##'
##' Return a list of media or specimen fields that can be returned and
##' searched. Indexed fields use the iDigBio field names; each entry gives the
##' iDigBio type and the GBIF field it comes from. Raw fields are Darwin Core
##' terms as published to GBIF and are requested as \code{"data.dwc:<term>"}.
##' @title meta fields endpoint
##' @param type string type of fields to return, defaults to "records"
##' @param subset set of fields to return, "indexed", "raw", or unset for all
##' @param ... ignored, kept for compatibility
##' @return list of fields of the requested type
##' @author Matthew Collins
##' @export
idig_meta_fields <- function(type = "records", subset = FALSE, ...) {
  type <- match.arg(type, c("records", "media"))
  if (type == "records") {
    rf <- record_fields()
    indexed <- lapply(seq_len(nrow(rf)), function(i) {
      list(
        type = rf$type[i], fieldName = rf$idig[i], gbif = rf$gbif[i],
        searchable = rf$q[i] != "none", summarizable = !is.na(rf$facet[i])
      )
    })
    names(indexed) <- rf$idig
    raw_terms <- paste0("dwc:", RAW_DWC_TERMS)
  } else {
    mf <- media_fields()
    mf <- mf[!grepl("^data\\.", mf$idig), ]
    indexed <- lapply(seq_len(nrow(mf)), function(i) {
      list(type = mf$type[i], fieldName = mf$idig[i], gbif = mf$gbif[i])
    })
    names(indexed) <- mf$idig
    raw_terms <- c(
      "ac:accessURI", "dcterms:format", "dcterms:type", "dcterms:title",
      "dcterms:description", "dcterms:creator", "dcterms:rightsHolder",
      "dcterms:license", "dcterms:references", "dcterms:created"
    )
  }
  raw <- lapply(raw_terms, function(t) list(type = "string", fieldName = t))
  names(raw) <- raw_terms

  if (identical(subset, "indexed")) {
    indexed
  } else if (identical(subset, "raw")) {
    raw
  } else {
    c(indexed, list(data = raw))
  }
}
