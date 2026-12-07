context("test idig_search_records")

fields <- c("uuid", "genus", "specificepithet", "data.dwc:occurrenceID")

test_that("searches are limited to the iDigBio network", {
  calls <- local_mock_gbif()
  idig_search_records(rq = list(genus = "encelia"), limit = 5)
  a <- last_args(calls)
  expect_equal(a$scientificName, "Encelia")
  expect_equal(a$limit, 5)
  expect_equal(a$start, 0)
})

test_that("default fields keep iDigBio names", {
  local_mock_gbif()
  df <- idig_search_records(rq = list(genus = "encelia"), limit = 10)

  expect_s3_class(df, "data.frame")
  expect_equal(nrow(df), 10)
  expect_equal(colnames(df), c(
    "uuid", "occurrenceid", "catalognumber", "family", "genus",
    "scientificname", "country", "stateprovince", "geopoint.lon",
    "geopoint.lat", "data.dwc:eventDate", "data.dwc:year", "data.dwc:month",
    "data.dwc:day", "collector", "recordset"
  ))
  expect_equal(df$uuid[1], "1426455438")
  expect_true(all(df$genus == "encelia"))
  expect_equal(df$family[1], "asteraceae")
  expect_equal(df$scientificname[1], "encelia californica")
  expect_equal(df$scientificname[5], "encelia californica var. californica")
  expect_equal(df$country[1], "mexico")
  expect_equal(df$stateprovince[1], "baja california")
  expect_type(df$geopoint.lat, "double")
  expect_equal(df[["data.dwc:eventDate"]][1], "1991-02-24")
  expect_equal(df$recordset[1], "f934f8e2-32ca-46a7-b2f8-b032a4740454")
  expect_equal(attr(df, "itemCount"), 74L)
  expect_true(length(attr(df, "attribution")) > 2)
})

test_that("full results page through all matches", {
  calls <- local_mock_gbif()
  df <- idig_search_records(rq = list(genus = "encelia"))
  expect_equal(nrow(df), 74)
  expect_equal(calls$args[[1]]$limit, 0)
  expect_equal(calls$args[[2]]$limit, 74)
})

test_that("custom fields, raw fields and list fields work", {
  local_mock_gbif()
  df <- idig_search_records(rq = list(genus = "encelia"), fields = fields, limit = 10)
  expect_equal(colnames(df), fields)
  expect_equal(df[["data.dwc:occurrenceID"]][1], "urn:catalog:CAS:BOT-BC:404811")
  expect_equal(df$specificepithet[1], "californica")

  special <- c("uuid", "geopoint", "mediarecords", "flags", "recordids", "hasImage", "countrycode", "basisofrecord")
  df <- idig_search_records(rq = list(genus = "encelia"), fields = special, limit = 10)
  expect_equal(ncol(df), length(special) + 1)
  expect_type(df$flags, "list")
  expect_type(df$mediarecords, "list")
  expect_match(df$mediarecords[[1]], "^https://")
  expect_type(df$flags[[1]], "character")
  expect_true(df$hasImage[1])
  expect_equal(df$countrycode[1], "mex")
  expect_equal(df$basisofrecord[1], "preservedspecimen")
  df2 <- idig_search_records(rq = list(genus = "encelia"), fields = c("uuid", "institutionid", "data.dwc:notAField"), limit = 2)
  expect_type(df2$institutionid, "character")
  expect_type(df2[["data.dwc:notAField"]], "character")
  expect_equal(df$flags[[2]], c("coordinate_rounded", "occurrence_status_inferred_from_individual_count"))
})

test_that("all fields returns every mapped field", {
  local_mock_gbif()
  df <- idig_search_records(rq = list(genus = "encelia"), fields = "all", limit = 3)
  expect_equal(nrow(df), 3)
  expect_true(ncol(df) > 40)
})

test_that("offset is passed as start", {
  calls <- local_mock_gbif()
  df <- idig_search_records(rq = list(genus = "encelia"), fields = fields, limit = 2, offset = 1)
  expect_equal(last_args(calls)$start, 1)
  expect_equal(df$uuid[1], "1895465904")
})

test_that("sorting is applied to the returned records", {
  local_mock_gbif()
  df <- idig_search_records(rq = list(genus = "encelia"), fields = fields, sort = "uuid")
  expect_false(is.unsorted(df$uuid))
  expect_equal(colnames(df), fields)
  expect_warning(
    idig_search_records(rq = list(genus = "encelia"), fields = fields, limit = 5, sort = "uuid"),
    "retrieved records"
  )
})

test_that("requests past 100,000 records are refused", {
  local_mock_gbif()
  expect_error(
    idig_search_records(rq = list(genus = "encelia"), offset = 99000, limit = 2000),
    "disabled"
  )
  expect_error(
    idig_search_records(rq = list(genus = "encelia"), max_items = 50),
    "disabled"
  )
})

test_that("queries that cannot match return an empty data.frame", {
  calls <- local_mock_gbif()
  expect_warning(
    df <- idig_search_records(rq = list(uuid = "nobodyhome"), fields = fields),
    "GBIF occurrence keys"
  )
  expect_equal(nrow(df), 0)
  expect_equal(colnames(df), fields)
  expect_equal(attr(df, "itemCount"), 0L)
  expect_length(calls$args, 0)
})

test_that("invalid inputs are rejected", {
  expect_error(idig_search_records(rq = "genus"), "rq is not a list")
  expect_error(idig_search_records(rq = list()), "0 length")
  expect_error(idig_search_records(rq = list(genus = "acer"), fields = 1), "Invalid value")
})

test_that("live GBIF search works", {
  skip_if_no_gbif()
  df <- idig_search_records(rq = list(scientificname = "galax urceolata"), limit = 10)
  expect_equal(nrow(df), 10)
  expect_true(attr(df, "itemCount") > 1000)
  expect_true(all(grepl("^galax urceolata", df$scientificname)))
})
