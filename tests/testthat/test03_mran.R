context("CRAN snapshots")

test_that("dated URLs use Posit by default and retain the mirror option", {
    withr::local_options(list(checkpoint.mranUrl=NULL, repos=c(CRAN="@CRAN@", Other="https://example.org")))
    use_mran_snapshot(as.Date("2023-01-07"))
    expect_identical(getOption("repos"), c(
        CRAN="https://packagemanager.posit.co/snapshot/2023-01-07",
        Other="https://example.org"
    ))

    options(checkpoint.mranUrl="https://example.org/mirror/")
    use_mran_snapshot("2016-02-29")
    expect_identical(unname(getOption("repos")["CRAN"]),
                     "https://example.org/mirror/snapshot/2016-02-29")
    expect_identical(snapshot_url("file://localdir"), "file://localdir/snapshot")
    expect_identical(snapshot_url("http://hostname"), "http://hostname/snapshot")
})

test_that("listing and exact validation use the supplied mirror", {
    withr::local_options(list(checkpoint.mranUrl=NULL, repos=c(CRAN="@CRAN@")))
    mirror <- tempfile("snapshot mirror ")
    dir.create(file.path(mirror, "snapshot", "2016-02-29"), recursive=TRUE)
    dir.create(file.path(mirror, "snapshot", "2023-01-06"))
    file.create(file.path(mirror, "snapshot", "notes-2023-01-07.txt"))
    withr::defer(unlink(mirror, recursive=TRUE))
    path <- normalizePath(mirror, winslash="/")
    if(.Platform$OS.type == "windows")
        path <- paste0("/", path)
    mirror_url <- paste0("file://", utils::URLencode(path))
    expect_identical(list_mran_snapshots(mirror_url), c("2016-02-29", "2023-01-06"))
    use_mran_snapshot("2016-02-29", mirror_url, validate=TRUE)
    expect_identical(unname(getOption("repos")["CRAN"]), snapshot_url(mirror_url, "2016-02-29"))
    expect_error(use_mran_snapshot("2023-01-07", mirror_url, validate=TRUE), "not listed")
})

test_that("unsupported Posit dates do not create a checkpoint or block an existing one", {
    withr::local_options(list(checkpoint.mranUrl=NULL, repos=c(CRAN="@CRAN@")))
    location <- tempfile("checkpoint-")
    dir.create(location)
    original_libpaths <- .libPaths()
    withr::defer({
        .libPaths(original_libpaths)
        unlink(location, recursive=TRUE)
    })
    old_date <- "2017-10-09"
    expect_error(create_checkpoint(old_date, checkpoint_location=location), "2017-10-10")
    expect_false(dir.exists(file.path(location, ".checkpoint")))
    expect_error(use_mran_snapshot(old_date, validate=TRUE), "2017-10-10")

    create_checkpoint(old_date, checkpoint_location=location, scan_now=FALSE)
    checkpoint(as.Date(old_date), checkpoint_location=location)
    expect_identical(.libPaths()[1L], checkpoint_dir(old_date, location, getRversion()))
    for(date in list("2023-02-29", "2023-01-06-extra", NA_character_, character())) {
        expect_error(checkpoint(date, checkpoint_location=location), "Invalid date")
    }
})

test_that("the live snapshot listing includes the earliest Posit snapshot", {
    skip_on_cran()
    withr::local_options(list(checkpoint.mranUrl=NULL, repos=c(CRAN="@CRAN@")))
    listed <- list_mran_snapshots()
    expect_identical(min(listed), "2017-10-10")
    expect_true("2023-01-06" %in% listed)
    expect_silent(use_mran_snapshot("2023-01-06", validate=TRUE))
})
