##' Top specimen records summaries.
##'
##' Summarize the count of specimen records in iDigBio according to unique
##' values in the fields passed. This operates similarly to a SELECT DISTINCT
##' count(field_name) query in SQL. When multiple fields are passed, the
##' summaries are nested eg fields=c("country", "genus") would result in
##' counting the top 10 genera in each of the top 10 countries for a total of
##' 100 counts.
##'
##' Summaries use GBIF facets. Taxon summaries (\code{kingdom} to
##' \code{genus}) are based on the GBIF Backbone taxonomy, and
##' \code{scientificname} values include the authorship as GBIF reports it.
##' Nested summaries make one GBIF request per value, so keep \code{count}
##' small when nesting.
##' @title Top records endpoint
##' @param rq iDigBio record query in nested list format
##' @param top_fields vector of field names to summarize by, defaults to
##' "scientificname"
##' @param count maximum number of results to return, defaults to 10 and is
##' capped at 1000
##' @param ... additional parameters passed to \code{rgbif::occ_search()}
##' @return nested list of field values with counts of specimen records
##' @author Matthew Collins
##' @examples
##' \dontrun{
##' idig_top_records(rq = list(genus = "acer"), top_fields = "country")
##' }
##' @export
##'
idig_top_records <- function(rq = FALSE, top_fields = FALSE, count = 0, ...) {
  params <- rq_to_gbif(if (inherits(rq, "list")) rq else list())
  top(params, top_fields, count, "records", ...)
}

top <- function(params, top_fields, count, type, ...) {
  if (!(inherits(top_fields, "character") && length(top_fields) > 0)) {
    top_fields <- "scientificname"
  }
  count <- if (count > 0) min(count, 1000) else 10
  gbif_top(params, as.list(top_fields), count, type, ...)
}
