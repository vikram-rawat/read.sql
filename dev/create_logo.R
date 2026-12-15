library(hexSticker)
library(fontawesome)

fa_to_png <- function(icon, color = "#e0aaff", size = 300) {
  svg_raw <- fontawesome::fa(icon, fill = color, height = "300px", width = "300px")
  tmp_svg <- tempfile(fileext = ".svg")
  tmp_png <- tempfile(fileext = ".png")
  writeLines(as.character(svg_raw), tmp_svg)
  system2(
    "convert",
    args = c("-background", "none", "-resize", paste0(size, "x", size), tmp_svg, tmp_png),
    stdout = FALSE, stderr = FALSE
  )
  tmp_png
}

hexSticker::sticker(
  subplot  = fa_to_png("database"),
  package  = "read.sql",
  p_size   = 22,
  p_color  = "#e0aaff",
  p_y      = 1.52,
  p_x      = 1,
  s_x      = 1,
  s_y      = 0.82,
  s_width  = 0.35,
  s_height = 0.35,
  h_fill   = "#240046",
  h_color  = "#e0aaff",
  h_size   = 2,
  filename = "man/figures/logo_read_sql.png",
  dpi      = 300
)
