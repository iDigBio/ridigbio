# Offline tests replace the GBIF call with a recorded rgbif::occ_search()
# result (see data-raw/occ_search_fixture.R) and record the parameters that
# would have been sent to GBIF.

gbif_fixture <- function() {
  readRDS(testthat::test_path("fixtures", "occ_search_encelia.rds"))
}

local_mock_gbif <- function(facets = list(), env = parent.frame()) {
  calls <- new.env()
  calls$args <- list()
  fx <- gbif_fixture()
  testthat::local_mocked_bindings(
    gbif_occ_search = function(...) {
      a <- list(...)
      calls$args[[length(calls$args) + 1]] <- a
      out <- fx
      start <- if (is.null(a$start)) 0 else a$start
      if (a$limit == 0) {
        out$data <- NULL
        out$media <- NULL
      } else {
        idx <- start + seq_len(max(0, min(a$limit, nrow(fx$data) - start)))
        out$data <- fx$data[idx, ]
        keys <- as.character(out$data$key)
        out$media <- Filter(function(m) names(m)[1] %in% keys, fx$media)
      }
      out$facets <- list()
      if (!is.null(a$facet)) {
        out$facets[[a$facet]] <- facets[[a$facet]]
      }
      out
    },
    dataset_info = function(key) {
      list(
        uuid = key, name = paste("Dataset", key), description = NA,
        data_rights = "CC0", url = paste0("https://www.gbif.org/dataset/", key)
      )
    },
    taxon_name = function(key) paste0("taxon", key),
    .env = env
  )
  calls
}

last_args <- function(calls) calls$args[[length(calls$args)]]

skip_if_no_gbif <- function() {
  testthat::skip_on_cran()
  testthat::skip_if_offline("api.gbif.org")
}
