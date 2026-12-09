# DB migration ----------------------------------------------------------
# DB migration ----------------------------------------------------------
#' Run Database Migration Scripts
#'
#' @description This function runs all SQL migration files found in the specified directory
#'  (defaulting to \code{sql/migrate/up} or \code{sql/migrate/down}).
#'  It uses the \code{rs_read_query} and \code{rs_execute} pipeline and will
#'  \strong{stop immediately} upon encountering the first error.
#'
#' @param sql_conn A database connection object or a custom database wrapper object
#'  (compatible with \code{rs_execute}).
#' @param up A boolean value. If \code{TRUE} (default), files are run from the \code{up} directory.
#'  If \code{FALSE}, files are run from the \code{down} directory.
#' @param file_names An optional character vector of \strong{full file paths} to \code{.sql} files
#'   to execute in order. When supplied, auto-discovery from the folder path is skipped entirely.
#'   If \code{NULL} (default), files are discovered from \code{sql/migrate/up} or \code{sql/migrate/down}.
#' @param default_method The full function string used to execute the SQL.
#'  This must be a function
#'  that accepts the connection and SQL statement
#' (e.g., \code{"DBI::dbExecute"} or \code{"adbc::execute_adbc"}).
#'  Defaults to \code{"DBI::dbExecute"}.
#'
#' @details The base migration folder can be changed by
#'  setting the environment variable
#' \code{rs_migrate_folder}. The function sorts discovered files alphabetically
#'  to enforce a consistent migration order.
#'
#' @return A data frame with two columns: \code{file_names}
#' (the executed script names)
#'  and \code{execute} (the result of the execution,
#'  typically the number of rows affected).
#'
#' @examples
#' \donttest{
#' # setup: temp migration folders
#' up_dir   <- file.path(tempdir(), "sql", "migrate", "up")
#' down_dir <- file.path(tempdir(), "sql", "migrate", "down")
#' dir.create(up_dir,   recursive = TRUE, showWarnings = FALSE)
#' dir.create(down_dir, recursive = TRUE, showWarnings = FALSE)
#'
#' writeLines("CREATE TABLE t (id INTEGER);",  file.path(up_dir,   "001_create.sql"))
#' writeLines("CREATE TABLE t2 (id INTEGER);", file.path(up_dir,   "002_create.sql"))
#' writeLines("DROP TABLE t;",                 file.path(down_dir, "001_drop.sql"))
#'
#' withr::with_envvar(
#'   list(rs_migrate_folder = file.path(tempdir(), "sql", "migrate")),
#'   {
#'     conn <- DBI::dbConnect(RSQLite::SQLite(), ":memory:")
#'
#'     # 1. run UP migrations — creates tables
#'     rs_migrate(conn, up = TRUE)
#'
#'     # 2. run DOWN migrations — rolls back
#'     rs_migrate(conn, up = FALSE)
#'
#'     # 3. pass explicit file list — skips auto-discovery
#'     rs_migrate(
#'       conn,
#'       file_names = file.path(up_dir, "001_create.sql")
#'     )
#'
#'     DBI::dbDisconnect(conn)
#'   }
#' )
#' }
#'
#' @importFrom DBI dbWithTransaction
#'
#' @export
rs_migrate <- function(
  sql_conn,
  up = TRUE,
  file_names = NULL,
  default_method = "DBI::dbExecute"
) {
  # Determine files if file_names is empty (Logic remains the same)
  if (length(file_names) == 0) {
    folder_path <- Sys.getenv("rs_migrate_folder")

    if (folder_path == "") {
      folder_path <- "sql/migrate/"
    }

    folder_dir <- if (up) {
      "up"
    } else {
      "down"
    }
    folder_path <- file.path(folder_path, folder_dir)

    if (!dir.exists(folder_path)) {
      stop("Migration folder not found: ", folder_path)
    }

    file_names <- sort(
      list.files(
        path = folder_path,
        pattern = "\\.sql$",
        full.names = TRUE
      )
    )
  }

  if (length(file_names) == 0) {
    message("Migration file list is empty: ", folder_path)
    return(
      data.frame(
        file_names = character(0),
        execute = character(0)
      )
    )
  }

  # Initialize return values
  value <- character(length(file_names))

  # 1. WRAP THE ENTIRE MIGRATION IN A TRANSACTION
  final_result <- DBI::dbWithTransaction(
    sql_conn,
    {
      message(
        "Starting migration of ",
        length(file_names),
        " file(s) inside a transaction..."
      )

      # Loop and Execute (Stopping on Error)
      for (i in seq_along(file_names)) {
        file_name <- file_names[[i]]

        sql_query <- rs_read_query(
          filepath = file_name,
          method = default_method
        )

        message("Executing: ", file_name)

        # 2. SIMPLIFIED ERROR HANDLING: dbWithTransaction handles the rollback
        value[[i]] <- tryCatch(
          expr = {
            rs_execute(
              sql_query = sql_query,
              sql_conn = sql_conn
            )
          },
          error = function(e) {
            # If an error occurs, this 'stop()' triggers the automatic rollback
            # by dbWithTransaction, which is the desired behavior.
            stop(
              sprintf(
                "Migration failed in %s. Transaction rolled back. Error: %s",
                file_name,
                e$message
              ),
              call. = FALSE
            )
          }
        )
      }

      # 3. Automatic Commit: dbWithTransaction automatically commits if no error occurs.
      message("Transaction successfully committed.")

      # Return the results data frame from the block
      data.frame(
        file_names = file_names,
        execute = value
      )
    }
  )

  # Return the result data frame
  return(final_result)
}
