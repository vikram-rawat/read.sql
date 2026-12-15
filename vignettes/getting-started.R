## ----setup, include = FALSE--------------------------------------------------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment  = "#>"
)
library(read.sql)

## ----conn--------------------------------------------------------------------------------------------------------------
conn <- DBI::dbConnect(RSQLite::SQLite(), ":memory:")
DBI::dbWriteTable(conn, "iris", iris)

## ----rs_read_query-----------------------------------------------------------------------------------------------------
# from a raw string (useful for quick tests)
q <- rs_read_query(
  sql_query_str = "SELECT * FROM iris LIMIT 3",
  method        = "DBI::dbGetQuery"
)

print(q)

## ----rs_get_sql_query--------------------------------------------------------------------------------------------------
cat(rs_get_sql_query(q))

## ----rs_execute_read---------------------------------------------------------------------------------------------------
# read \u2014 returns a data frame
rs_execute(q, conn)

## ----rs_execute_write--------------------------------------------------------------------------------------------------
q_write <- rs_read_query(
  sql_query_str = "CREATE TABLE IF NOT EXISTS log (msg TEXT)",
  method        = "DBI::dbExecute"
)
rs_execute(q_write, conn)

## ----rs_execute_override-----------------------------------------------------------------------------------------------
q_sel <- rs_read_query(
  sql_query_str = "SELECT * FROM iris LIMIT 1",
  method        = "DBI::dbGetQuery"
)

# run as dbExecute instead
rs_execute(q_sel, conn, replace_exec_method = "DBI::dbExecute")

## ----query_params------------------------------------------------------------------------------------------------------
q <- rs_read_query(
  sql_query_str = "SELECT * FROM iris WHERE Species = ?sp",
  method        = "DBI::dbGetQuery"
)

q <- rs_interpolate(q, conn, query_params = list(sp = "setosa"))

cat(rs_get_sql_query(q))

rs_execute(q, conn) |> head(3)

## ----meta_query_params-------------------------------------------------------------------------------------------------
q <- rs_read_query(
  sql_query_str = "SELECT * FROM {tbl} WHERE {col} = ?val",
  method        = "DBI::dbGetQuery"
)

q <- rs_interpolate(
  q, conn,
  meta_query_params = list(tbl = "iris", col = "Species"),
  query_params      = list(val = "virginica")
)

cat(rs_get_sql_query(q))

rs_execute(q, conn) |> head(3)

## ----meta_vector-------------------------------------------------------------------------------------------------------
q <- rs_read_query(
  sql_query_str = "SELECT * FROM iris WHERE Species IN ({species})",
  method        = "DBI::dbGetQuery"
)

q <- rs_interpolate(
  q, conn,
  meta_query_params = list(species = c("setosa", "virginica"))
)

cat(rs_get_sql_query(q))

## ----query_builder-----------------------------------------------------------------------------------------------------
q <- rs_read_query(
  sql_query_str = "SELECT * FROM iris",
  method        = "DBI::dbGetQuery"
)

q <- rs_interpolate(
  q, conn,
  query_builder_params = list(
    list(
      col_name = "Species",
      operator = "=",
      value = "setosa",
      wrap = FALSE
    ),
    list(
      col_name = "`Sepal.Length`",
      operator = ">",
      value = 5,
      wrap = FALSE
    )
  )
)

cat(rs_get_sql_query(q))

rs_execute(q, conn) |> head(3)

## ----generate_sql_statement--------------------------------------------------------------------------------------------
base_sql <- "SELECT * FROM iris"

params <- list(
  list(
    col_name = "Species",
    operator = "=",
    value = "setosa",
    wrap = FALSE
  ),
  list(
    col_name = "Sepal.Length",
    operator = ">",
    value = 5,
    wrap = FALSE
  ),
  list(
    col_name = "Species",
    operator = "IN",
    value = c("setosa", "versicolor"),
    wrap = TRUE
  )
)

cat(generate_sql_statement(base_sql, params))

## ----rs_create_conn----------------------------------------------------------------------------------------------------
conn2 <- rs_create_conn(
  driver     = RSQLite::SQLite(),
  param_list = list(dbname = ":memory:")
)
DBI::dbDisconnect(conn2)

## ----rs_migrate--------------------------------------------------------------------------------------------------------
up_dir   <- file.path(tempdir(), "sql", "migrate", "up")
down_dir <- file.path(tempdir(), "sql", "migrate", "down")
dir.create(up_dir,   recursive = TRUE, showWarnings = FALSE)
dir.create(down_dir, recursive = TRUE, showWarnings = FALSE)

writeLines("CREATE TABLE users (id INTEGER, name TEXT);",  file.path(up_dir,   "001_users.sql"))
writeLines("CREATE TABLE orders (id INTEGER, amt REAL);",  file.path(up_dir,   "002_orders.sql"))
writeLines("DROP TABLE users;",                            file.path(down_dir, "001_users.sql"))

conn3 <- DBI::dbConnect(RSQLite::SQLite(), ":memory:")

withr::with_envvar(
  list(rs_migrate_folder = file.path(tempdir(), "sql", "migrate")),
  {
    result_up <- rs_migrate(conn3, up = TRUE)
    print(result_up)

    # roll back with DOWN migrations
    result_down <- rs_migrate(conn3, up = FALSE)
    print(result_down)
  }
)

invisible(DBI::dbDisconnect(conn3))

## ----full_pipeline-----------------------------------------------------------------------------------------------------
conn4 <- DBI::dbConnect(RSQLite::SQLite(), ":memory:")
DBI::dbWriteTable(conn4, "iris", iris)

result <- rs_read_query(
    sql_query_str = "SELECT * FROM {tbl} WHERE Species = ?sp AND `Sepal.Length` > ?min_len",
    method        = "DBI::dbGetQuery"
  ) |>
  rs_interpolate(
    sql_conn          = conn4,
    meta_query_params = list(tbl = "iris"),
    query_params      = list(sp = "virginica", min_len = 6.5)
  ) |>
  rs_execute(sql_conn = conn4)

head(result, 5)

DBI::dbDisconnect(conn4)

## ----cleanup, include = FALSE------------------------------------------------------------------------------------------
DBI::dbDisconnect(conn)

