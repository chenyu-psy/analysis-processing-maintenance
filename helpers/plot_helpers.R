#' Plot helpers for processing experiment analyses.
#'
#' Source this file before creating plots. The shared theme keeps typography
#' and facet styling consistent across experiments.

# ---- condition colors ----

#' Colors for the readable condition labels from `label_condition()`.
#'
#' Grey for the reference condition (R), blue for judgment, orange for encoding
#' distractors, and a stronger shade for the difficult judgment. Manual scales
#' ignore colors for conditions that a plot does not contain.
condition_colors <- c(
  "None" = "#8FC0A9",
  "R" = "#615F63",
  "J + R" = "#6FB1E7",
  "D-J + R" = "#2166AC",
  "E + J + R" = "#FFBE7A",
  "E + D-J + R" = "#FF7F6F"
)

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

# ---- processing-task panels ----

#' Condition-and-phase panel for a processing-task outcome.
#'
#' Draws one diamond per condition and phase with its confidence interval.
#' Single-task diamonds are white; Complex-span diamonds are filled with the
#' condition color. Add facets, y limits, axis labels, the panel tag, and the
#' legend position in the analysis script.
#'
#' @param data Output of `agg_plot()` with columns `condition`, `phase`, `mean`,
#'   and `ci`. `condition` and `phase` must already carry their readable labels
#'   from `label_condition()` and `label_phase()`.
#' @param colors Named vector of condition colors, such as `condition_colors`.
#' @param dodge Position dodge shared by the error bars and points.
#' @return A ggplot object.
plot_condition_phase <- function(data, colors, dodge) {
  data %>%
    dplyr::mutate(
      point_fill = ifelse(phase == "Single-task", "Single-task", as.character(condition))
    ) %>%
    ggplot2::ggplot(ggplot2::aes(x = condition, y = mean, group = phase)) +
    ggplot2::geom_errorbar(
      ggplot2::aes(ymin = mean - ci, ymax = mean + ci),
      width = 0.1,
      position = dodge
    ) +
    ggplot2::geom_point(
      ggplot2::aes(shape = phase, color = condition, fill = point_fill),
      size = 3,
      stroke = 0.9,
      position = dodge
    ) +
    ggplot2::scale_shape_manual(values = c(23, 23)) +
    ggplot2::scale_color_manual(values = colors, guide = "none") +
    ggplot2::scale_fill_manual(
      values = c(colors, "Single-task" = "#FFFFFF"),
      guide = "none"
    ) +
    ggplot2::guides(shape = ggplot2::guide_legend(
      override.aes = list(color = "#615F63", fill = c("#FFFFFF", "#615F63"))
    )) +
    ggplot2::labs(
      x = "Condition",
      shape = "Phase",
      title = "Condition and Phase"
    ) +
    ggplot2::theme(plot.title = ggplot2::element_text(size = 11))
}

#' Memory-load panel for a processing-task phase difference.
#'
#' Draws the phase difference at each memory load (0 to 3 items) with one line
#' per condition. In Experiment 3, pass `group_label` to draw one group, so the
#' legend lists only the conditions that group completed.
#'
#' @param data Output of `agg_plot()` with columns `condition`, `memory_load`,
#'   `mean`, and `ci`, plus `group` when `group_label` is used.
#' @param colors Named vector of condition colors, such as `condition_colors`.
#' @param dodge Position dodge shared by the lines, error bars, and points.
#' @param y_limits Lower and upper limits of the y axis.
#' @param y_label Title of the y axis; use `NULL` for a panel to the right.
#' @param y_breaks Positions of the y-axis labels.
#' @param group_label Group to draw, such as `"Distractor Group"`. Use `NULL`
#'   to draw all rows without a group facet.
#' @return A ggplot object.
plot_memory_load <- function(
    data,
    colors,
    dodge,
    y_limits,
    y_label,
    y_breaks = ggplot2::waiver(),
    group_label = NULL
) {
  if (!is.null(group_label)) {
    data <- data %>% dplyr::filter(group == group_label)
  }

  plot <- data %>%
    ggplot2::ggplot(ggplot2::aes(
      x = memory_load, y = mean, group = condition, fill = condition
    )) +
    ggplot2::geom_line(ggplot2::aes(color = condition), linewidth = 0.8, position = dodge) +
    ggplot2::geom_errorbar(
      ggplot2::aes(ymin = mean - ci, ymax = mean + ci),
      width = 0.1,
      position = dodge
    ) +
    ggplot2::geom_point(shape = 23, size = 3, position = dodge) +
    ggplot2::scale_y_continuous(limits = y_limits, breaks = y_breaks) +
    ggplot2::scale_fill_manual(values = colors) +
    ggplot2::scale_color_manual(values = colors) +
    ggplot2::scale_x_continuous(breaks = 0:3) +
    ggplot2::labs(
      y = y_label,
      x = "Memory Load",
      fill = "Condition",
      color = "Condition"
    ) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(size = 11),
      legend.position = "bottom"
    )

  if (!is.null(group_label)) {
    plot <- plot + ggplot2::facet_grid(~ group)
  }

  plot
}
