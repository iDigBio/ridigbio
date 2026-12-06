##' Count specimen records matching a query.
##'
##' Quickly return a count of the iDigBio specimen records on GBIF matching
##' the query provided.
##' @title Count record endpoint
##' @param rq iDigBio record query in nested list format
##' @param ... additional parameters passed to \code{rgbif::occ_search()}
##' @return count of specimen records matching the query(s)
##' @author Matthew Collins
##' @examples
##' \dontrun{
##' idig_count_records(rq = list(scientificname = "galax urceolata"))
##' }
##' @export
idig_count_records <- function(rq = FALSE, ...) {
  params <- rq_to_gbif(if (inherits(rq, "list")) rq else list())
  gbif_count(params, ...)
}
