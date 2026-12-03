#' Utilities for working with CRAN snapshots
#'
#' `use_mran_snapshot` sets the CRAN mirror for your session to a dated snapshot.
#' `list_mran_snapshots` returns the dates listed by the snapshot server.
#' The default is Posit Public Package Manager, which supports MRAN-style URLs.
#' It serves the most recent preceding snapshot for dates without a snapshot.
#'
#' @param snapshot_date A date in `YYYY-MM-DD` format or a Date object.
#'   The default service covers dates from 2017-10-10.
#' @param mran_url The base URL of an MRAN-compatible snapshot server. The
#'   `checkpoint.mranUrl` option overrides the default,
#'   `https://packagemanager.posit.co`.
#' @param validate For `use_mran_snapshot`, require the exact date to appear in
#'   the snapshot listing, rather than relying on date aliases.
#' @return
#' For `use_mran_snapshot`, the new value of `getOption("repos")`, invisibly. For `list_mran_snapshots`, a character vector of snapshot dates.
#' @example inst/examples/example_mran.Rex
#' @rdname mran
#' @export
use_mran_snapshot <- function(snapshot_date,
                              mran_url=getOption("checkpoint.mranUrl", posit_snapshot_host),
                              validate=FALSE
                             )
{
    snapshot_date <- verify_date(snapshot_date)

    if(!grepl("^(https?|file)://", mran_url))
        stop("Not a HTTP[S] or file URL", call.=FALSE)
    if(validate)
    {
        verify_snapshot_coverage(snapshot_date, mran_url)
        if(!(snapshot_date %in% list_mran_snapshots(mran_url)))
            stop("Snapshot date is not listed by the snapshot server", call.=FALSE)
    }

    # replace all unnamed repos and CRAN-repos
    repos <- getOption("repos")
    repo_names <- names(repos)
    if(is.null(repo_names))
        options(repos=c(CRAN=snapshot_url(mran_url, snapshot_date)))
    else
    {
        unnamed_or_cran <- repo_names %in% c("", "CRAN")
        repos <- c(CRAN=snapshot_url(mran_url, snapshot_date), repos[!unnamed_or_cran])
        options(repos=repos)
    }
    invisible(getOption("repos"))
}

#' @rdname mran
#' @export
list_mran_snapshots <- function(mran_url=getOption("checkpoint.mranUrl", posit_snapshot_host))
{
    if(grepl("^https?://", mran_url))
    {
        lines <- try(suppressWarnings(readLines(snapshot_url(mran_url), warn=FALSE)), silent=TRUE)
        if(inherits(lines, "try-error"))
            stop("Unable to contact snapshot host", call.=FALSE)
    }
    else if(grepl("^file://", mran_url))
    {
        directory <- utils::URLdecode(sub("^file://", "", snapshot_url(mran_url)))
        if(.Platform$OS.type == "windows")
            directory <- sub("^/([[:alpha:]]:)", "\\1", directory)
        lines <- dir(directory)
    }
    else stop("Invalid URL scheme", call.=FALSE)

    date_pat <- "^[[:space:]]*(?:<a[^>]*>)?([0-9]{4}-[0-9]{2}-[0-9]{2})/?(?:</a>.*)?[[:space:]]*$"
    unique(sub(date_pat, "\\1", grep(date_pat, lines, value=TRUE, perl=TRUE), perl=TRUE))
}

posit_snapshot_host <- "https://packagemanager.posit.co"

snapshot_url <- function(mran_url, snapshot_date=NULL)
{
    if(length(snapshot_date) == 0)
        file.path(sub("/$", "", mran_url), "snapshot")
    else file.path(sub("/$", "", mran_url), "snapshot", snapshot_date)
}

verify_date <- function(date)
{
    if(inherits(date, "Date"))
        date <- format(date, "%Y-%m-%d")
    invalid <- "Invalid date, must be in the format YYYY-MM-DD"
    if(!is.character(date) || length(date) != 1L || is.na(date) ||
       !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", date))
        stop(invalid, call.=FALSE)
    realdate <- as.Date(date, format="%Y-%m-%d")
    if(is.na(realdate) || format(realdate, "%Y-%m-%d") != date)
        stop(invalid, call.=FALSE)
    if(realdate < as.Date("2014-09-17"))
        stop("Snapshots are only available after 2014-09-17", call.=FALSE)
    if(realdate > Sys.Date())
        stop("Snapshot date later than current date", call.=FALSE)
    date
}

verify_snapshot_coverage <- function(snapshot_date, mran_url)
{
    if(tolower(sub("/+$", "", mran_url)) == posit_snapshot_host &&
       as.Date(snapshot_date) < as.Date("2017-10-10"))
        stop("Posit snapshot dates start on 2017-10-10. For earlier dates, supply an MRAN-compatible mirror via mran_url or checkpoint.mranUrl.",
             call.=FALSE)
}


