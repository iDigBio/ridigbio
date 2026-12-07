##' Top media records summaries.
##'
##' Summarize the count of media records in iDigBio according to unique values
##' in the fields passed. This operates similarly to a SELECT DISTINCT count(
##' field_name) query in SQL. When multiple fields are passed, the summaries are
##' nested eg fields=c("country", "genus") would result in counting the top 10
##' genera in each of the top 10 countries for a total of 100 counts.
##'
##' Counts are of specimen records with media (see
##' \code{\link{idig_count_media}}). \code{top_fields} can be any field
##' supported by \code{\link{idig_top_records}}, plus \code{mediatype}.
##' @title Top media endpoint
##' @param rq iDigBio record query in nested list format
##' @param mq iDigBio media query in nested list format
##' @param top_fields vector of field names to summarize by
##' @param count maximum number of results to return, capped at 1000
##' @param ... additional parameters passed to \code{rgbif::occ_search()}
##' @return nested list of field values with counts of media records
##' @author Matthew Collins
##' @export
##'
idig_top_media <- function(rq = FALSE, mq = FALSE, top_fields = FALSE, count = 0, ...) {
  params <- rq_to_gbif(if (inherits(rq, "list")) rq else list())
  mq_gbif <- mq_to_gbif(if (inherits(mq, "list")) mq else list())
  if (isTRUE(attr(mq_gbif$params, "no_match"))) attr(params, "no_match") <- TRUE
  for (nm in names(mq_gbif$params)) params[[nm]] <- mq_gbif$params[[nm]]
  if (!(inherits(top_fields, "character") && length(top_fields) > 0)) {
    top_fields <- "recordset"
  }
  top(params, top_fields, count, "media", ...)
}
