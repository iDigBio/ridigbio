context("counts and top summaries")

test_that("counts use a zero-row GBIF search", {
  calls <- local_mock_gbif()
  n <- idig_count_records(rq = list(genus = "encelia"))
  expect_equal(n, 74L)
  expect_equal(last_args(calls)$limit, 0)
  expect_equal(last_args(calls)$scientificName, "Encelia")

  n <- idig_count_media(rq = list(genus = "encelia"), mq = list(mediatype = "sounds"))
  expect_equal(last_args(calls)$mediaType, "Sound")

  idig_count_records()
  expect_null(last_args(calls)$scientificName)
})

test_that("top records nest facets in the iDigBio format", {
  facets <- list(
    country = data.frame(name = c("US", "MX"), count = c(40L, 30L), stringsAsFactors = FALSE),
    familyKey = data.frame(name = "3065", count = 30L, stringsAsFactors = FALSE)
  )
  calls <- local_mock_gbif(facets)
  top <- idig_top_records(rq = list(genus = "encelia"), top_fields = c("country", "family"), count = 5)

  expect_equal(top$itemCount, 74L)
  expect_named(top$country, c("united states", "mexico"))
  expect_equal(top$country[["mexico"]]$itemCount, 30L)
  expect_equal(top$country[["mexico"]]$family[["taxon3065"]]$itemCount, 30L)

  # first call facets on country, later calls filter on each country
  expect_equal(calls$args[[1]]$facet, "country")
  expect_equal(calls$args[[1]]$facetLimit, 5)
  expect_equal(calls$args[[3]]$country, "MX")
  expect_equal(calls$args[[3]]$facet, "familyKey")
})

test_that("top defaults to 10 scientific names", {
  facets <- list(scientificName = data.frame(name = "Encelia californica Nutt.", count = 70L, stringsAsFactors = FALSE))
  calls <- local_mock_gbif(facets)
  top <- idig_top_records()
  expect_equal(calls$args[[1]]$facetLimit, 10)
  expect_equal(top$scientificname[["encelia californica nutt."]]$itemCount, 70L)
  expect_error(idig_top_records(top_fields = "county"), "Cannot summarize")
})

test_that("top media counts by recordset by default", {
  facets <- list(datasetKey = data.frame(name = "abc", count = 3L, stringsAsFactors = FALSE))
  calls <- local_mock_gbif(facets)
  top <- idig_top_media(rq = list(genus = "encelia"))
  expect_equal(top$recordset$abc$itemCount, 3L)
  expect_equal(calls$args[[1]]$mediaType, "StillImage;MovingImage;Sound")
})

test_that("live GBIF counts and tops work", {
  skip_if_no_gbif()
  expect_true(idig_count_records() > 20 * 1000 * 1000)
  top <- idig_top_records(top_fields = "country", count = 3)
  expect_length(top$country, 3)
  expect_true("united states" %in% names(top$country))
})
