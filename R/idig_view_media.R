##' View individual media records.
##'
##' View the media attached to a specimen record. GBIF has no stand-alone
##' media records, so media are looked up by the GBIF occurrence key of the
##' specimen they belong to.
##' @title view media endpoint
##' @param uuid GBIF occurrence key of the specimen record
##' @param ... additional parameters passed to \code{rgbif::occ_search()}
##' @return list with one element per media item, each a list of the media
##' fields described in \code{\link{idig_search_media}}
##' @author Matthew Collins
##' @export
##'
idig_view_media <- function(uuid, ...) {
  uuid <- as.character(uuid)
  if (length(uuid) != 1 || !grepl("^[0-9]+$", uuid)) {
    stop("GBIF has no stand-alone media records; pass the GBIF occurrence ",
      "key of the specimen record, or use idig_search_media().",
      call. = FALSE
    )
  }
  res <- gbif_occ_search(gbifId = uuid, limit = 1, ...)
  df <- gbif_media_to_df(res)
  lapply(seq_len(nrow(df)), function(i) as.list(df[i, , drop = FALSE]))
}
