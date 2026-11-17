#' Label helpers for processing experiment analyses.
#'
#' This file contains small helpers that convert compact raw experiment codes
#' into ordered factors with readable labels. Source this file once in analysis
#' scripts before making figures or tables that need reader-friendly labels.

#' Convert raw condition codes to ordered, readable factor labels.
#'
#' @param condition A vector of condition codes, such as `"A"`, `"B"`, `"C"`,
#'   `"D"`, `"C1"`, or `"D2"`. Factors are converted to their displayed values
#'   before labeling.
#' @return A factor with labels ordered according to the experiment design,
#'   after dropping labels for condition codes that are not present in
#'   `condition`. Unknown condition codes become `NA`.
#' @details The raw condition codes should still be used for filtering and
#'   modeling. This helper is intended for plot labels, where reader-friendly
#'   condition names are clearer.
#' @examples
#' label_condition(c("B", "C", "D"))
#' label_condition(c("C1", "D1", "C2", "D2"))
label_condition <- function(condition) {
  condition_labels <- c(
    "A" = "None",
    "B" = "R",
    "C" = "J + R",
    "C1" = "J + R",
    "C2" = "D-J + R",
    "D" = "E + J + R",
    "D1" = "E + J + R",
    "D2" = "E + D-J + R"
  )

  condition <- as.character(condition)
  factor(
    unname(condition_labels[condition]),
    levels = unique(condition_labels[names(condition_labels) %in% condition])
  )
}

#' Convert raw phase codes to ordered, readable factor labels.
#'
#' @param phase A vector of phase codes. Expected values are `"ST"` for trials
#'   from the Single-task phase and `"CS"` for trials from the Complex-span
#'   phase.
#' @return A factor with levels ordered as `"Single-task"` followed by
#'   `"Complex-span"`. Unknown phase codes become `NA`, matching the
#'   usual behavior of `factor()`.
#' @details Use this helper after combining Single-task phase trials and
#'   Complex-span phase trials. The raw codes are compact for data
#'   processing, while the labels are clearer in tables and plots.
#' @examples
#' label_phase(c("ST", "CS"))
label_phase <- function(phase) {
  factor(
    phase,
    levels = c("ST", "CS"),
    labels = c("Single-task", "Complex-span")
  )
}

#' Convert Exp3 raw group codes to readable distractor-group labels.
#'
#' @param group A vector of Exp3 group codes, `"noDist"` or `"Dist"`.
#' @return A factor with levels ordered as the no-distractor group followed by
#'   the distractor group. Unknown group codes become `NA`.
#' @details The raw group codes should still be used for filtering and modeling.
#'   This helper is intended for plot labels, where the distractor grouping is
#'   clearer than the internal group code.
#' @examples
#' label_exp3_group(c("noDist", "Dist"))
label_exp3_group <- function(group) {
  factor(
    group,
    levels = c("noDist", "Dist"),
    labels = c("No-Distractor Group", "Distractor Group")
  )
}

#' Convert cognitive-load model codes to readable facet labels.
#'
#' @param exp A vector of `exp` codes from the cognitive-load model in
#'   `04_analysis_CL.qmd`, such as `"Exp1"`, `"Exp2"`, `"Exp3_noDist"`, or
#'   `"Exp3_Dist"`.
#' @return A factor with the Exp3 group labels from `label_exp3_group()` for
#'   `"Exp3_noDist"` and `"Exp3_Dist"`, and `"none"` for the experiments without
#'   groups, ordered as the no-distractor group, the distractor group, `"none"`.
#' @details `"none"` matches the blank facet that Experiments 1 and 2 use, so
#'   model predictions can be joined to the observed data of every panel.
#' @examples
#' label_cl_group(c("Exp1", "Exp3_noDist", "Exp3_Dist"))
label_cl_group <- function(exp) {
  group <- label_exp3_group(sub("^Exp3_", "", exp))
  factor(ifelse(is.na(group), "none", as.character(group)), levels = c(levels(group), "none"))
}
