context("translating iDigBio queries to GBIF")

test_that("taxon fields become one scientificName search", {
  expect_equal(rq_to_gbif(list(genus = "acer"))$scientificName, "Acer")
  expect_equal(
    rq_to_gbif(list(scientificname = "galax urceolata"))$scientificName,
    "Galax urceolata"
  )
  expect_equal(
    rq_to_gbif(list(genus = "acer", specificepithet = "rubrum"))$scientificName,
    "Acer rubrum"
  )
  expect_warning(
    p <- rq_to_gbif(list(family = "sapindaceae", genus = "acer")),
    "ignoring: family"
  )
  expect_equal(p$scientificName, "Acer")
  expect_equal(
    rq_to_gbif(list(scientificname = list(type = "exists"))),
    list()
  )
  expect_error(rq_to_gbif(list(specificepithet = "rubrum")), "genus")
  # the bounding-box example from the BasicUsage vignette
  p <- rq_to_gbif(list(
    scientificname = list(type = "exists"), family = "Diapensiaceae",
    geopoint = list(type = "geo_bounding_box",
                    top_left = list(lon = -98.16, lat = 48.92),
                    bottom_right = list(lon = -64.02, lat = 23.06))
  ))
  expect_equal(p$scientificName, "Diapensiaceae")
  expect_equal(p$decimalLatitude, "23.06,48.92")
})

test_that("vectors are OR searches", {
  p <- rq_to_gbif(list(genus = c("acer", "quercus"), stateprovince = c("florida", "georgia")))
  expect_equal(p$scientificName, "Acer;Quercus")
  expect_equal(p$stateProvince, "florida;georgia")
})

test_that("countries are sent as ISO codes", {
  expect_equal(rq_to_gbif(list(country = "united states"))$country, "US")
  expect_equal(rq_to_gbif(list(country = "Bolivia"))$country, "BO")
  expect_equal(rq_to_gbif(list(country = "mx"))$country, "MX")
  expect_equal(rq_to_gbif(list(countrycode = "usa"))$country, "US")
  expect_error(rq_to_gbif(list(country = "atlantis")), "Unrecognized country")
})

test_that("enumerations are converted", {
  expect_equal(
    rq_to_gbif(list(basisofrecord = "preservedspecimen"))$basisOfRecord,
    "PRESERVED_SPECIMEN"
  )
  expect_equal(rq_to_gbif(list(typestatus = "holotype"))$typeStatus, "HOLOTYPE")
  expect_equal(rq_to_gbif(list(continent = "north america"))$continent, "NORTH_AMERICA")
})

test_that("geopoint queries are translated", {
  expect_true(rq_to_gbif(list(geopoint = list(type = "exists")))$hasCoordinate)
  expect_false(rq_to_gbif(list(geopoint = list(type = "missing")))$hasCoordinate)
  p <- rq_to_gbif(list(geopoint = list(
    type = "geo_bounding_box",
    top_left = list(lat = 19.23, lon = -130),
    bottom_right = list(lat = -45.1119, lon = 179.99999)
  )))
  expect_equal(p$decimalLatitude, "-45.1119,19.23")
  expect_equal(p$decimalLongitude, "-130,179.99999")
  p <- rq_to_gbif(list(geopoint = list(type = "geo_distance", distance = "10km", lat = 30, lon = -84)))
  expect_equal(p$geoDistance, "30,-84,10km")
})

test_that("ranges, dates and raw fields are translated", {
  p <- rq_to_gbif(list(datecollected = list(type = "range", gte = "1990-01-01", lte = "1991-06-30")))
  expect_equal(p$eventDate, "1990-01-01,1991-06-30")
  expect_equal(rq_to_gbif(list(minelevation = list(type = "range", gte = 100)))$elevation, "100,*")
  expect_warning(
    p <- rq_to_gbif(list(datecollected = list(type = "range", gt = "1990-01-01"))),
    "inclusive"
  )
  expect_equal(p$eventDate, "1990-01-01,*")
  expect_equal(rq_to_gbif(list("data.dwc:year" = 1990))$year, "1990")
  expect_equal(rq_to_gbif(list("data.dwc:recordedBy" = "smith"))$recordedBy, "smith")
  expect_warning(
    p <- rq_to_gbif(list("data.dwc:dynamicProperties" = "parasite")),
    "full-text"
  )
  expect_equal(p$search, "parasite")
})

test_that("media flags and identifiers are translated", {
  expect_equal(rq_to_gbif(list(hasImage = "true"))$mediaType, "StillImage")
  expect_equal(rq_to_gbif(list(hasMedia = TRUE))$mediaType, "StillImage;MovingImage;Sound")
  expect_equal(rq_to_gbif(list(uuid = "1426455438"))$gbifId, "1426455438")
  expect_warning(p <- rq_to_gbif(list(uuid = "not-a-key")), "GBIF occurrence keys")
  expect_true(attr(p, "no_match"))
})

test_that("flags are matched to GBIF issues", {
  expect_equal(rq_to_gbif(list(flags = "rev_geocode_flip"))$issue, "PRESUMED_SWAPPED_COORDINATE")
  expect_equal(
    rq_to_gbif(list(flags = c("coordinate_rounded", "preneglat")))$issue,
    c("COORDINATE_ROUNDED", "PRESUMED_NEGATED_LATITUDE")
  )
  expect_error(rq_to_gbif(list(flags = "dwc_kingdom_suspect")), "No GBIF issue")
})

test_that("unsupported queries fail clearly", {
  expect_error(rq_to_gbif(list(asdf = "asdf")), "Unknown or unsupported field")
  expect_error(rq_to_gbif(list(county = "leon")), "not supported")
  expect_error(rq_to_gbif(list(hasImage = "false")), "not supported")
  expect_error(rq_to_gbif(list(catalognumber = list(type = "prefix", value = "a"))), "prefix")
  expect_error(
    rq_to_gbif(list(minelevation = list(type = "range", gte = 1), maxelevation = list(type = "range", lte = 5))),
    "Combine them"
  )
})

test_that("media queries are translated", {
  m <- mq_to_gbif(list(mediatype = "images", format = "image/jpeg"))
  expect_equal(m$params$mediaType, "StillImage")
  expect_equal(m$filters$format, "image/jpeg")
  expect_equal(mq_to_gbif(list())$params$mediaType, "StillImage;MovingImage;Sound")
  expect_error(mq_to_gbif(list(dqs = list(type = "range", gte = 0.2))), "not supported")
})
