##' Count media records matching a query.
##'
##' Quickly return a count matching the query(s) provided. GBIF counts
##' occurrences rather than individual media files, so this is the number of
##' matching iDigBio specimen records that have media.
##' @title Count media endpoint
##' @param rq iDigBio record query in nested list format
##' @param mq iDigBio media query in nested list format (see
##' \code{\link{idig_search_media}}; fields matched after download are
##' ignored here)
##' @param ... additional parameters passed to \code{rgbif::occ_search()}
##' @return count of records with media matching the query(s)
##' @author Matthew Collins
##' @export
idig_count_media <- function(rq = FALSE, mq = FALSE, ...) {
  params <- rq_to_gbif(if (inherits(rq, "list")) rq else list())
  mq_gbif <- mq_to_gbif(if (inherits(mq, "list")) mq else list())
  if (isTRUE(attr(mq_gbif$params, "no_match"))) attr(params, "no_match") <- TRUE
  for (nm in names(mq_gbif$params)) params[[nm]] <- mq_gbif$params[[nm]]
  gbif_count(params, ...)
}
