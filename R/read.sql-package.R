#' read.sql: Read and Execute SQL Files from R
#'
#' @description
#' Embedding SQL inside R strings is hard to maintain and impossible to hand
#' off to a database administrator. \pkg{read.sql} solves this by letting you
#' keep SQL in separate \code{.sql} files and execute them directly from R.
#'
#' The core workflow is a three-step pipeline:
#'
#' \enumerate{
#'   \item \strong{Read} \code{\link{rs_read_query}} \cr
#'     Read a \code{.sql} file (or raw string) into a \code{sql_query} object.
#'   \item \strong{Interpolate} \code{\link{rs_interpolate}} \cr
#'     Optionally transform the query: build a \code{WHERE} clause
#'     (\code{query_builder_params}), replace structural placeholders like table
#'     names (\code{meta_query_params}), and safely substitute data values
#'     (\code{query_params}).
#'   \item \strong{Execute} \code{\link{rs_execute}} \cr
#'     Run the final query against a database connection.
#' }
#'
#' Additional helpers:
#' \itemize{
#'   \item \code{\link{rs_get_sql_query}} \cr Extract the final SQL string for
#'     logging or debugging.
#'   \item \code{\link{generate_sql_statement}} \cr Build a \code{WHERE} clause
#'     programmatically from a list of conditions.
#'   \item \code{\link{rs_create_conn}} \cr Create a \code{DBI} connection or
#'     \code{pool} from a named parameter list (e.g., from \pkg{config}).
#'   \item \code{\link{rs_migrate}} \cr Run a folder of \code{.sql} migration
#'     scripts inside a single database transaction.
#' }
#'
#' @section Package options:
#' \describe{
#'   \item{\code{rs_migrate_folder}}{Environment variable. Sets the base path
#'     for migration scripts. Defaults to \code{sql/migrate/}.}
#' }
#'
#' @seealso
#' \itemize{
#'   \item GitHub: \url{https://github.com/vikram-rawat/read.sql}
#'   \item Vignette: \code{vignette("getting-started", package = "read.sql")}
#' }
#'
#' @docType package
#' @name read.sql-package
#' @aliases read.sql
"_PACKAGE"
