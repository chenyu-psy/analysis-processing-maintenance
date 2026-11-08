#' Plot helpers for processing experiment analyses.
#'
#' Source this file before creating plots. The shared theme keeps typography
#' and facet styling consistent across experiments.

# ---- shared themes ----

#' Shared theme for analysis figures.
#'
#' Centralizes the font size and facet-strip styling used across experiments.
theme_analysis <- function() {
  font_size <- 10.5

  ggplot2::theme_bw() +
    ggplot2::theme(
      axis.text = ggplot2::element_text(size = font_size),
      axis.title = ggplot2::element_text(size = font_size),
      strip.text = ggplot2::element_text(size = font_size),
      strip.background = ggplot2::element_rect(fill = "#bababa")
    )
}

# ---- figure layout ----

#' Header for a group of panels in a combined figure.
#'
#' Draws a bold, left-aligned label that can be stacked above a row of panels
#' with patchwork (`plot_header(label) / (p1 + p2)`), so related panels read as
#' one group. The label is wrapped so patchwork does not align it with the
#' panels; it starts at the left edge of the group, level with the panel tags.
#'
#' @param label Text shown in the header, such as `"Reaction Time"`.
#' @return A wrapped patchwork element containing only the header text.
plot_header <- function(label) {
  header <- ggplot2::ggplot() +
    ggplot2::annotate(
      "text",
      x = 0,
      y = 0.5,
      label = label,
      size = 4.6,
      fontface = "bold",
      hjust = 0
    ) +
    ggplot2::coord_cartesian(xlim = c(0, 1), ylim = c(0, 1), expand = FALSE) +
    ggplot2::theme_void() +
    # Match the default plot margin so the label is level with the panel tags
    ggplot2::theme(plot.margin = ggplot2::margin(l = 5.5))

  patchwork::wrap_elements(full = header)
}
