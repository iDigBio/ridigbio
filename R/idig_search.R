##' Base function to query iDigBio records through GBIF
##'
##' This function is wrapped for media and specimen record searches. Please
##' consider using \code{\link{idig_search_media}} or
##' \code{\link{idig_search_records}} instead as they supply nice defaults to
##' this function depending on the type of records desired.
##'
##' Searches run on GBIF with \code{rgbif::occ_search()}, limited to the
##' iDigBio network (networkKey \code{68e8e67a-43e6-44a3-8817-dc0e6b70f973}).
##' Fuller documentation of parameters is in the
##' \code{\link{idig_search_records}} function's help.
##'
##' Exported to facilitate wrapping this package in other packages.
##' @title Basic searching of iDigBio records
##' @param type string type of records to query, "records" (default) or
##' "media"
##' @param mq iDigBio media query in nested list format
##' @param rq iDigBio record query in nested list format
##' @param fields vector of fields that will be contained in the data.frame
##' @param max_items maximum number of results allowed to be retrieved
##' (fail-safe, at most 100,000)
##' @param limit maximum number of results returned
##' @param offset number of results to skip before returning results
##' @param sort vector of fields to sort the returned data.frame by. GBIF has
##' no server-side sorting, so sorting is applied to the retrieved records.
##' @param ... additional parameters passed to \code{rgbif::occ_search()},
##' e.g. \code{curlopts}
##' @return a data frame
##' @author Francois Michonneau
##' @export
##' @examples
##' \dontrun{
##' # Ten media records related to genus Acer specimens
##' idig_search(type="media", rq=list(genus="acer"), limit=10)
##' }
##'
idig_search <- function(type = "records", mq = FALSE, rq = FALSE, fields = FALSE,
                        max_items = 100000, limit = 0, offset = 0, sort = FALSE, ...) {
  type <- match.arg(type, c("records", "media"))
  params <- rq_to_gbif(if (inherits(rq, "logical")) list() else rq)

  if (type == "media") {
    return(search_media(params, mq, fields, max_items, limit, offset, sort, ...))
  }

  if (inherits(fields, "logical") || (length(fields) == 1 && fields == "all")) {
    fields <- record_fields()$idig
  }

  res <- gbif_fetch(params,
    max_items = max_items, limit = limit, offset = offset, ...
  )
  item_count <- as.integer(res$meta$count)

  sort_fields <- if (inherits(sort, "logical")) character() else sort
  extra <- setdiff(sort_fields, fields)
  dat <- gbif_records_to_df(res, c(fields, extra))
  if (length(sort_fields) > 0) {
    if (limit > 0 && item_count > nrow(dat)) {
      warning("GBIF cannot sort on the server; only the ", nrow(dat),
        " retrieved records were sorted.",
        call. = FALSE
      )
    }
    dat <- sort_df(dat, sort_fields)
    dat <- dat[, expand_fields(fields), drop = FALSE]
    rownames(dat) <- NULL
  }

  keys <- if (is.null(res$data)) character() else res$data$datasetKey
  a <- attributes(dat)
  a[["itemCount"]] <- item_count
  a[["attribution"]] <- build_attribution(keys)
  attributes(dat) <- a
  dat
}

search_media <- function(params, mq, fields, max_items, limit, offset, sort,
                         ...) {
  mq_gbif <- mq_to_gbif(if (inherits(mq, "logical")) list() else mq)
  if (isTRUE(attr(mq_gbif$params, "no_match"))) attr(params, "no_match") <- TRUE
  for (nm in names(mq_gbif$params)) {
    params[[nm]] <- mq_gbif$params[[nm]]
  }

  res <- gbif_fetch(params,
    max_items = max_items, limit = limit, offset = offset, ...
  )
  dat <- gbif_media_to_df(res)

  for (f in names(mq_gbif$filters)) {
    dat <- dat[tolower(dat[[f]]) %in% tolower(mq_gbif$filters[[f]]), ,
      drop = FALSE
    ]
  }

  all_fields <- media_fields()$idig
  if (inherits(fields, "logical") || (length(fields) == 1 && fields == "all")) {
    fields <- all_fields
  }
  missing <- setdiff(fields, all_fields)
  if (length(missing) > 0) {
    stop("Media field(s) not available from GBIF: ",
      paste(missing, collapse = ", "),
      call. = FALSE
    )
  }
  if (!inherits(sort, "logical")) dat <- sort_df(dat, sort)
  if (limit > 0 && nrow(dat) > limit) dat <- dat[seq_len(limit), , drop = FALSE]
  dat <- dat[, fields, drop = FALSE]
  rownames(dat) <- NULL

  keys <- if (is.null(res$data)) character() else res$data$datasetKey
  a <- attributes(dat)
  a[["itemCount"]] <- as.integer(res$meta$count)
  a[["attribution"]] <- build_attribution(keys)
  attributes(dat) <- a
  dat
}
