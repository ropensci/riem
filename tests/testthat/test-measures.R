#######################
# test required params
#######################

test_that("riem_measures fails if required 'station' param is absent", {
  expect_snapshot_error(riem_measures(date_start = "2014-03-01"))
})

test_that("riem_measures fails if required 'date_start' param is absent", {
  expect_snapshot_error(riem_measures(station = "VOHY"))
})


###################
# param validation
###################

test_that("riem_measures validates 'station' param", {
  # wrong type
  expect_snapshot_error(riem_measures(station = 11111L,
                                      date_start = "2014-03-01"))
  # invalid value
  expect_snapshot_error(riem_measures(station = "ZZZZZ",
                                      date_start = "2014-03-01"))
})

test_that("riem_measures validates dates", {
  # date_start is invalid value
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "somethingelse"))
  # date_start is badly formatted
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2015 31 01"))

  # date_end is invalid value
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      date_end = "somethingelse"))
  # date_end is badly formatted
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      date_end = "2015 31 01"))

  # date_end is before date_start
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2015-12-01",
                                      date_end = "2013-12-01"))
})

test_that("riem_measures validates 'elev' param", {
  # wrong type
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      elev = 11111L))
  # wrong type
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      elev = "ZZZZZ"))
})

test_that("riem_measures validates 'latlon' param", {
  # wrong type
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      latlon = 11111L))
  # wrong type
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      latlon = "ZZZZZ"))
})

test_that("riem_measures validates 'report_type' param", {
  # wrong type
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      report_type = 11111L))
  # 1 invalid value (of 1)
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      report_type = "ZZZZZ"))
  # 1 invalid value (of multiple)
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      report_type = c("routine", "ZZZZZ")))
})

test_that("riem_measures validates 'missing' param", {
  # wrong type
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      missing = 11111L))
  # invalid value
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      missing = "ZZZZZ"))
  # multiple values (partial)
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      missing = c("M", "null")))
  # multiple values (all)
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      missing = c("M", "null", "empty")))
})

test_that("riem_measures validates 'trace' param", {
  # wrong type
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      trace = 11111L))
  # wrong type (numeric instead of string)
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      trace = 0.0001))
  # invalid value
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      trace = "ZZZZZ"))
  # multiple values (partial)
  expect_snapshot_error(riem_measures(station = "VOHY",
                                      date_start = "2014-03-01",
                                      trace = c("T", "0.0001")))
  # multiple values (all)
  expect_snapshot_error(riem_measures(
    station = "VOHY",
    date_start = "2014-03-01",
    trace = c("T", "null", "empty", "0.0001")
  ))
})


###################
# nominal behavior
###################

test_that("riem_measures returns the right output for a default query", {
  httptest2::with_mock_dir(file.path("fixtures", "measures"), {
    output <- riem_measures(
      station = "VOHY",
      date_start = "2014-03-01",
      date_end = "2014-04-05" # keep it bounded and deterministic
    )
  })
  expect_s3_class(output, "tbl_df")

  expect_setequal(names(output), c("station", "valid", "tmpf", "dwpf", "relh", "drct", "sknt", "p01i", "alti", "mslp", "vsby", "gust", "skyc1", "skyc2", "skyc3", "skyc4", "skyl1", "skyl2", "skyl3", "skyl4", "wxcodes", "feel", "ice_accretion_1hr", "ice_accretion_3hr", "ice_accretion_6hr", "peak_wind_gust", "peak_wind_drct", "peak_wind_time", "metar", "snowdepth")) # nolint: line_length_linter

  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["tmpf"]], "double")
  expect_type(output[["dwpf"]], "double")
  expect_type(output[["relh"]], "double")
  expect_type(output[["drct"]], "double")
  expect_type(output[["sknt"]], "double")
  expect_type(output[["p01i"]], "double")
  expect_type(output[["alti"]], "double")
  expect_true(class(output[["mslp"]]) %in% c("character", "logical")) # nolint: class_equals_linter
  expect_type(output[["vsby"]], "double")
  expect_true(class(output[["gust"]]) %in% c("character", "numeric", "logical")) # nolint: class_equals_linter
  expect_type(output[["skyc1"]], "character")
  expect_type(output[["skyc2"]], "character")
  expect_type(output[["skyc3"]], "character")
  expect_type(output[["skyc4"]], "character")
  expect_type(output[["skyl1"]], "double")
  expect_type(output[["skyl2"]], "double")
  expect_type(output[["skyl3"]], "double")
  expect_type(output[["skyl4"]], "double")
  expect_type(output[["wxcodes"]], "character")
  expect_type(output[["metar"]], "character")
})

test_that("riem_measures parses all params", {
  httptest2::with_mock_dir(file.path("fixtures", "measures2"), {
    output <- riem_measures(
      station = "VOHY",
      date_start = "2014-03-01",
      date_end = "2014-04-05", # keep it bounded and deterministic
      data = "tmpf", # single field (not 'all')
      elev = TRUE, # opposite default value
      latlon = TRUE, # opposite default value
      report_type = "specials"
    )
  })
  expect_s3_class(output, "tbl_df")

  expect_setequal(names(output), c("station", "valid", "lon", "lat", "elevation", "tmpf"))

  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["lon"]], "double")
  expect_type(output[["lat"]], "double")
  expect_type(output[["tmpf"]], "double")
  expect_type(output[["elevation"]], "double")

  httptest2::with_mock_dir(file.path("fixtures", "measures-multiple-data"), {
    output <- riem_measures(
      station = "VOHY",
      date_start = "2014-03-01",
      date_end = "2014-04-05", # keep it bounded and deterministic
      data = c("tmpf", "dwpf"), # multiple fields
      elev = TRUE, # opposite default value
      report_type = "specials"
    )
  })
  expect_s3_class(output, "tbl_df")

  expect_setequal(names(output), c("station", "valid", "elevation", "tmpf", "dwpf")) # nolint: line_length_linter

  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["tmpf"]], "double")
  expect_type(output[["dwpf"]], "double")
  expect_type(output[["elevation"]], "double")
})

test_that("riem_measures provides proper report types (6 combinations)", {
  # report_type = hfmetar   # nolint: commented_code_linter
  httptest2::with_mock_dir(file.path("fixtures", "measures-hfmetar"), {
    output <- riem_measures(
      station = "KCVG", # choose a second station (VOHY used elsewhere)
      date_start = "2024-03-01",
      date_end = "2024-03-02", # keep it bounded and deterministic
      data = "metar", # single field (not 'all')
      elev = FALSE,
      report_type = "hfmetar"
    )
  })
  expect_s3_class(output, "tbl_df")
  expect_setequal(names(output), c("station", "valid", "metar"))
  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["metar"]], "character")

  # report_type = routine   # nolint: commented_code_linter
  httptest2::with_mock_dir(file.path("fixtures", "measures-routine"), {
    output <- riem_measures(
      station = "KCVG", # choose a second station (VOHY used elsewhere)
      date_start = "2024-03-01",
      date_end = "2024-03-02", # keep it bounded and deterministic
      data = "metar", # single field (not 'all')
      elev = FALSE,
      report_type = "routine"
    )
  })
  expect_s3_class(output, "tbl_df")
  expect_setequal(names(output), c("station", "valid", "metar"))
  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["metar"]], "character")

  # report_type = specials   # nolint: commented_code_linter
  httptest2::with_mock_dir(file.path("fixtures", "measures-specials"), {
    output <- riem_measures(
      station = "KCVG", # choose a second station (VOHY used elsewhere)
      date_start = "2024-03-01",
      date_end = "2024-03-02", # keep it bounded and deterministic
      data = "metar", # single field (not 'all')
      elev = FALSE,
      report_type = "specials"
    )
  })
  expect_s3_class(output, "tbl_df")
  expect_setequal(names(output), c("station", "valid", "metar"))
  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["metar"]], "character")

  # report_type = hfmetar, routine
  httptest2::with_mock_dir(file.path("fixtures", "measures-hfmetar-routine"), {
    output <- riem_measures(
      station = "KCVG", # choose a second station (VOHY used elsewhere)
      date_start = "2024-03-01",
      date_end = "2024-03-02", # keep it bounded and deterministic
      data = "metar", # single field (not 'all')
      elev = FALSE,
      report_type = c("hfmetar", "routine")
    )
  })
  expect_s3_class(output, "tbl_df")
  expect_setequal(names(output), c("station", "valid", "metar"))
  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["metar"]], "character")

  # report_type = hfmetar, specials
  httptest2::with_mock_dir(file.path("fixtures", "measures-hfmetar-specials"), {
    output <- riem_measures(
      station = "KCVG", # choose a second station (VOHY used elsewhere)
      date_start = "2024-03-01",
      date_end = "2024-03-02", # keep it bounded and deterministic
      data = "metar", # single field (not 'all')
      elev = FALSE,
      report_type = c("hfmetar", "specials")
    )
  })
  expect_s3_class(output, "tbl_df")
  expect_setequal(names(output), c("station", "valid", "metar"))
  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["metar"]], "character")

  # report_type = hfmetar, routine, specials
  httptest2::with_mock_dir(file.path("fixtures", "measures-all-reports"), {
    output <- riem_measures(
      station = "KCVG", # choose a second station (VOHY used elsewhere)
      date_start = "2024-03-01",
      date_end = "2024-03-02", # keep it bounded and deterministic
      data = "metar", # single field (not 'all')
      elev = FALSE,
      report_type = c("hfmetar", "routine", "specials")
    )
  })
  expect_s3_class(output, "tbl_df")
  expect_setequal(names(output), c("station", "valid", "metar"))
  expect_type(output[["station"]], "character")
  expect_s3_class(output[["valid"]], "POSIXct")
  expect_type(output[["metar"]], "character")
})

test_that("riem_measures outputs warning if no results", {
  httptest2::with_mock_dir(file.path("fixtures", "warnings"), {
    expect_warning(
      riem_measures(
        station = "VOHY",
        date_start = "3050-12-01",
        date_end = "3055-12-01"
      ),
      "No results for this query."
    )
  })
})

test_that("riem_measures handles 'missing' param options", {
  make_mock <- function(expected_missing, missing_token) {
    function(req) {
      expect_match(
        req[["url"]],
        paste0("missing=", expected_missing),
        fixed = TRUE
      )
      txt <- paste(
        c(
          "#DEBUG: Format Typ    -> tdf",
          "#DEBUG: Time Period   -> 2014-03-01 2014-03-02",
          "#DEBUG: Time Zone     -> UTC",
          "#DEBUG: Data Contact   -> daryl herzmann",
          "#DEBUG: Entries Found -> -1",
          "station\tvalid\ttmpf\tmslp",
          sprintf("VOHY\t2014-03-01 00:40\t69.80\t%s", missing_token),
          sprintf(
            "VOHY\t2014-03-01 01:40\t%s\t%s",
            missing_token,
            missing_token
          )
        ),
        collapse = "\n"
      )
      httr2::response(
        status_code = 200L,
        body = charToRaw(txt)
      )
    }
  }

  cases <- list(
    M = "M",
    null = "null",
    empty = ""
  )

  for (opt in names(cases)) {
    httr2::local_mocked_responses(make_mock(opt, cases[[opt]]))
    output <- riem_measures(
      station = "VOHY",
      date_start = "2014-03-01",
      date_end = "2014-03-02",
      data = c("tmpf", "mslp"),
      missing = opt
    )
    expect_s3_class(output, "tbl_df")
    expect_type(output[["tmpf"]], "double")
    expect_identical(output[["tmpf"]], c(69.80, NA_real_))
    expect_true(all(is.na(output[["mslp"]])))
  }
})

test_that("riem_measures handles 'trace' param options", {
  make_mock <- function(expected_trace, trace_token) {
    function(req) {
      expect_match(
        req[["url"]],
        paste0("trace=", expected_trace),
        fixed = TRUE
      )
      txt <- paste(
        c(
          "#DEBUG: Format Typ    -> tdf",
          "#DEBUG: Time Period   -> 2024-03-04 2024-03-05",
          "#DEBUG: Time Zone     -> UTC",
          "#DEBUG: Data Contact   -> daryl herzmann",
          "#DEBUG: Entries Found -> -1",
          "station\tvalid\tp01i",
          "DSM\t2024-03-04 11:54\t0.00",
          sprintf("DSM\t2024-03-04 12:54\t%s", trace_token)
        ),
        collapse = "\n"
      )
      httr2::response(
        status_code = 200L,
        body = charToRaw(txt)
      )
    }
  }

  httr2::local_mocked_responses(make_mock("T", "T"))
  output_t <- riem_measures(
    station = "DSM",
    date_start = "2024-03-04",
    date_end = "2024-03-05",
    data = "p01i",
    trace = "T"
  )
  expect_type(output_t[["p01i"]], "character")
  expect_identical(output_t[["p01i"]], c("0.00", "T"))

  httr2::local_mocked_responses(function(req) {
    expect_match(req[["url"]], "missing=null", fixed = TRUE)
    expect_match(req[["url"]], "trace=T", fixed = TRUE)
    txt <- paste(
      c(
        "#DEBUG: Format Typ    -> tdf",
        "#DEBUG: Time Period   -> 2024-03-04 2024-03-05",
        "#DEBUG: Time Zone     -> UTC",
        "#DEBUG: Data Contact   -> daryl herzmann",
        "#DEBUG: Entries Found -> -1",
        paste(
          "station\tvalid\tp01i\tice_accretion_1hr",
          "ice_accretion_3hr\tice_accretion_6hr",
          sep = "\t"
        ),
        "DSM\t2024-03-04 11:54\tT\tT\tT\tT",
        "DSM\t2024-03-04 12:54\tnull\tnull\tnull\tnull"
      ),
      collapse = "\n"
    )
    httr2::response(
      status_code = 200L,
      body = charToRaw(txt)
    )
  })
  output_all_t <- riem_measures(
    station = "DSM",
    date_start = "2024-03-04",
    date_end = "2024-03-05",
    data = c(
      "p01i",
      "ice_accretion_1hr",
      "ice_accretion_3hr",
      "ice_accretion_6hr"
    ),
    missing = "null",
    trace = "T"
  )
  trace_cols <- c(
    "p01i",
    "ice_accretion_1hr",
    "ice_accretion_3hr",
    "ice_accretion_6hr"
  )
  for (col in trace_cols) {
    expect_type(output_all_t[[col]], "character")
    expect_identical(output_all_t[[col]], c("T", NA_character_))
  }

  httr2::local_mocked_responses(make_mock("0.0001", "0.0001"))
  output_num <- riem_measures(
    station = "DSM",
    date_start = "2024-03-04",
    date_end = "2024-03-05",
    data = "p01i",
    trace = "0.0001"
  )
  expect_type(output_num[["p01i"]], "double")
  expect_identical(output_num[["p01i"]], c(0.0, 0.0001))

  for (opt in c("null", "empty")) {
    token <- if (opt == "null") "null" else ""
    httr2::local_mocked_responses(make_mock(opt, token))
    output_na <- riem_measures(
      station = "DSM",
      date_start = "2024-03-04",
      date_end = "2024-03-05",
      data = "p01i",
      trace = opt
    )
    expect_type(output_na[["p01i"]], "double")
    expect_identical(output_na[["p01i"]], c(0.0, NA_real_))
  }
})
