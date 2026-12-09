## R CMD check results

0 errors | 0 warnings | 0 notes

## Notes on previous submission

The previous submission (0.4.1) received the following feedback, all of which
has been addressed:

1. **`\dontrun{}` replaced**: All `\dontrun{}` blocks have been replaced with
   `\donttest{}` (for examples requiring a database connection) or removed
   entirely (for examples that run in < 5 seconds with no external dependencies).

2. **Executable examples added**: All exported functions now have `@examples`
   blocks. Functions with no external dependencies run as bare examples.
   Functions requiring a database connection use `\donttest{}` with an
   in-memory SQLite database.

3. **Vignette added**: A getting-started vignette covering the full workflow
   has been added (`vignettes/getting-started.Rmd`).

## Test environments

* Windows Server 2022 x64, R 4.6.1 (win-builder)
* Ubuntu (GitHub Actions CI)
* Rocky Linux 8.10, R 4.6.0 (local)
