##' View individual specimen records.
##'
##' View all information about a specific specimen record.
##' @title view specimen endpoint
##' @param uuid GBIF occurrence key of the specimen record (the \code{uuid}
##' column returned by \code{\link{idig_search_records}})
##' @param ... additional parameters passed to \code{rgbif::occ_search()}
##' @return nested list with \code{uuid}, \code{type}, \code{data} (the
##' verbatim Darwin Core record as published, names prefixed with "dwc:"),
##' \code{indexTerms} (the record in iDigBio field names) and
##' \code{attribution} (the GBIF dataset)
##' @author Matthew Collins
##' @export
##'
idig_view_records <- function(uuid, ...) {
  uuid <- as.character(uuid)
  if (length(uuid) != 1 || !grepl("^[0-9]+$", uuid)) {
    stop("uuid must be a single GBIF occurrence key (a number); iDigBio ",
      "UUIDs cannot be looked up on GBIF.",
      call. = FALSE
    )
  }
  res <- gbif_occ_search(gbifId = uuid, limit = 1, ...)
  if (is.null(res$data) || nrow(res$data) == 0) {
    stop("No iDigBio record with key ", uuid, " on GBIF.", call. = FALSE)
  }

  index <- gbif_records_to_df(res, record_fields()$idig)
  index_terms <- lapply(as.list(index[1, , drop = FALSE]), function(x) {
    if (is.list(x)) x[[1]] else x
  })
  index_terms$geopoint <- list(
    lon = index_terms[["geopoint.lon"]], lat = index_terms[["geopoint.lat"]]
  )
  index_terms[["geopoint.lon"]] <- NULL
  index_terms[["geopoint.lat"]] <- NULL
  index_terms <- Filter(function(x) !(length(x) == 1 && is.na(x)), index_terms)

  raw <- tryCatch(
    rgbif::occ_get_verbatim(key = as.numeric(uuid), fields = "all"),
    error = function(e) res$data
  )
  raw <- Filter(function(x) !(length(x) == 1 && is.na(x)), as.list(raw[1, , drop = FALSE]))
  names(raw) <- ifelse(grepl(":", names(raw)), names(raw), paste0("dwc:", names(raw)))

  list(
    uuid = uuid,
    type = "records",
    data = raw,
    indexTerms = index_terms,
    attribution = dataset_info(as.character(res$data$datasetKey[1]))
  )
}
