context("view records, meta fields and attribution")

test_that("viewing a record returns iDigBio-style information", {
  calls <- local_mock_gbif()
  local_mocked_bindings(
    occ_get_verbatim = function(key, fields) {
      data.frame(occurrenceID = "urn:catalog:CAS:BOT-BC:404811", catalogNumber = "404811")
    },
    .package = "rgbif"
  )
  rec <- idig_view_records("1426455438")

  expect_equal(last_args(calls)$gbifId, "1426455438")
  expect_equal(rec$uuid, "1426455438")
  expect_equal(rec$data[["dwc:catalogNumber"]], "404811")
  expect_equal(rec$indexTerms$uuid, "1426455438")
  expect_equal(rec$indexTerms$genus, "encelia")
  expect_equal(rec$attribution$data_rights, "CC0")
  expect_error(idig_view_records("d4f6974f-a7d6-4bfb-b70c-4c815b516a0b"), "occurrence key")
})

test_that("meta fields list indexed and raw fields", {
  f <- idig_meta_fields()
  expect_type(f[["data"]], "list")
  expect_equal(f[["uuid"]][["type"]], "string")

  f <- idig_meta_fields(subset = "indexed")
  expect_null(f[["data"]])
  expect_equal(f[["geopoint"]][["type"]], "geo_point")

  f <- idig_meta_fields(subset = "raw")
  expect_null(f[["uuid"]])
  expect_equal(f[["dwc:occurrenceID"]][["type"]], "string")

  f <- idig_meta_fields(type = "media", subset = "raw")
  expect_equal(f[["ac:accessURI"]][["type"]], "string")
  expect_equal(idig_meta_fields(type = "media", subset = "indexed")$uuid$type, "string")
})

test_that("attribution counts match the returned records", {
  local_mock_gbif()
  df <- idig_search_records(rq = list(genus = "encelia"), limit = 10)
  tt <- idig_build_attrib(df)
  expect_s3_class(tt, "data.frame")
  expect_equal(sum(tt$itemCount), 10)
  expect_match(tt$collection[1], "^Dataset ")
})

test_that("many datasets are looked up with one network listing", {
  calls <- 0
  local_mocked_bindings(
    network_constituents = function(uuid, limit, start) {
      calls <<- calls + 1
      data.frame(datasetKey = paste0("d", 1:20), title = paste("Title", 1:20), license = "CC0")
    },
    dataset_get = function(...) stop("should not be called"),
    .package = "rgbif"
  )
  local({
    old <- .ridigbio_cache$datasets
    on.exit({.ridigbio_cache$datasets <- old; .ridigbio_cache$network_loaded <- NULL})
    .ridigbio_cache$datasets <- NULL
    .ridigbio_cache$network_loaded <- NULL
    a <- build_attribution(paste0("d", c(1:15, 1)))
    expect_equal(calls, 1)
    expect_length(a, 15)
    expect_equal(a[[1]]$name, "Title 1")
    expect_equal(a[[1]]$itemCount, 2L)
  })
})
