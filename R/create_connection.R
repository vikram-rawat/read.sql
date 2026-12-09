# open a DB conn ----------------------------------------------------------
#' Create a Database Connection
#'
#' @description Creates a database connection or connection pool from a named parameter list.
#'   Designed to work directly with config lists from the \code{config} package, so you can
#'   drive connections from a \code{config.yml} file without modifying R code.
#'
#' @param driver A DBI-compatible driver object (e.g., \code{RSQLite::SQLite()},
#'   \code{RPostgres::Postgres()}). Required unless \code{param_list} already contains
#'   a valid \code{drv} element that is not a character string.
#' @param param_list A named list of connection parameters passed to \code{DBI::dbConnect}
#'   or \code{pool::dbPool}. Typically the output of \code{config::get("db")}.
#'   Do not include a \code{drv} key — pass the driver via the \code{driver} argument instead.
#' @param pool Logical. If \code{FALSE} (default), returns a standard \code{DBI} connection
#'   via \code{DBI::dbConnect}. If \code{TRUE}, returns a connection pool via
#'   \code{pool::dbPool} — recommended for concurrent use in Shiny apps or plumber APIs.
#'   Requires the \code{pool} package.
#'
#' @return A \code{DBI} connection object when \code{pool = FALSE}, or a
#'   \code{pool} object when \code{pool = TRUE}.
#'
#' @examples
#' \donttest{
#' # 1. standard DBI connection
#' conn <- rs_create_conn(
#'   driver = RSQLite::SQLite(),
#'   param_list = list(dbname = ":memory:")
#' )
#' DBI::dbDisconnect(conn)
#'
#' # 2. pool connection — useful in Shiny / plumber APIs
#' if (requireNamespace("pool", quietly = TRUE)) {
#'   pool_conn <- rs_create_conn(
#'     driver = RSQLite::SQLite(),
#'     param_list = list(dbname = ":memory:"),
#'     pool = TRUE
#'   )
#'   pool::poolClose(pool_conn)
#' }
#' }
#'
#' @importFrom DBI dbConnect
#'
#' @export
rs_create_conn <- function(
  driver = NULL,
  param_list,
  pool = FALSE
) {
  if (is.null(param_list$drv)) {
    if (missing(driver)) {
      stop("Please provide a valid Driver")
    } else {
      param_list <- append(param_list, c(drv = driver))
    }
  } else if (is.character(param_list$drv)) {
    if (missing(driver)) {
      stop("Please provide a valid Driver")
    } else {
      param_list$drv <- NULL
      param_list <- append(param_list, c(drv = driver))
    }
  }

  if (pool) {
    if (!requireNamespace("pool", quietly = TRUE)) {
      stop(
        "Package 'pool' is required for pool connections. Install it with: install.packages('pool')"
      )
    }
    conn <- do.call(pool::dbPool, param_list)
  } else {
    conn <- do.call(DBI::dbConnect, param_list)
  }

  return(conn)
}
