context("test idig_search_media")

test_that("media rows are built from GBIF occurrence media", {
  calls <- local_mock_gbif()
  df <- idig_search_media(rq = list(genus = "encelia"), limit = 74)

  expect_equal(last_args(calls)$mediaType, "StillImage;MovingImage;Sound")
  expect_true(nrow(df) > 5)
  expect_match(df$uuid[1], "^https://")
  expect_equal(df$accessuri, df[["data.ac:accessURI"]])
  expect_equal(df$mediatype[1], "images")
  expect_equal(df$records[1], "1426455438")
  expect_equal(df$recordset[1], "f934f8e2-32ca-46a7-b2f8-b032a4740454")
  expect_equal(attr(df, "itemCount"), 74L)
})

test_that("mq filters and custom fields work", {
  calls <- local_mock_gbif()
  df <- idig_search_media(
    rq = list(genus = "encelia"), mq = list(mediatype = "images", format = "image/jpeg"),
    fields = c("uuid", "format", "data.ac:accessURI"), limit = 3
  )
  expect_equal(last_args(calls)$mediaType, "StillImage")
  expect_equal(colnames(df), c("uuid", "format", "data.ac:accessURI"))
  expect_true(nrow(df) <= 3)
  expect_true(all(df$format == "image/jpeg"))
  expect_error(idig_search_media(rq = list(genus = "x"), fields = "dqs"), "not available")
})

test_that("view media returns the media of a record", {
  local_mock_gbif()
  m <- idig_view_media("1426455438")
  expect_type(m, "list")
  expect_match(m[[1]]$accessuri, "^https://")
  expect_error(idig_view_media("00d96710-77dd-492c-9d5c-095a8cf9ee5a"), "occurrence key")
})

test_that("live GBIF media search works", {
  skip_if_no_gbif()
  df <- idig_search_media(rq = list(genus = "acer"), mq = list(mediatype = "images"), limit = 5)
  expect_true(nrow(df) > 0)
  expect_true(all(df$mediatype == "images"))
})
