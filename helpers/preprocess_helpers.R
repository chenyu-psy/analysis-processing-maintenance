#' Preprocessing helpers for processing experiment analyses.
#'
#' Data-cleaning helpers shared across experiments: phase recoding,
#' participant exclusions, retrieval scoring, and RT cleaning.

# ---- source protocol recoding ----

#' Recode raw screen identifiers as canonical phase codes.
#'
#' @param screen_id A vector of raw `screenID` values.
#' @return A character vector using `"ST"` for Single-task trials and `"CS"`
#'   for Complex-span trials. Other values become `NA`.
#' @examples
#' recode_phase(c("processing", "memory-resp", "retrieval"))
recode_phase <- function(screen_id) {
  dplyr::recode_values(
    as.character(screen_id),
    "processing" ~ "ST",
    "memory-resp" ~ "CS",
    default = NA_character_
  )
}

# ---- participant exclusions ----

#' Filter groups with low response rate or low accuracy.
#'
#' @param data A data frame that has already been filtered to the trials used
#'   for the performance check, with columns `response` and `acc`. A response
#'   of `"NULL"` means no response was given; accuracy is computed over the
#'   trials with a response, counting `TRUE` as correct.
#' @param min_resp Minimum acceptable response rate.
#' @param min_acc Minimum acceptable accuracy.
#' @param .by Column name, or names, used to compute performance summaries.
#' @return A data frame containing the `.by` column(s), `pResp`, and `pAcc` for
#'   groups where `pResp < min_resp` or `pAcc < min_acc`.
#' @details Keep experiment-specific trial filters outside this helper. For
#'   example, filter to the relevant `screenID` and `condition` in the script,
#'   then call this function to calculate the low-performance groups.
#' @examples
#' trial_perf <- data.frame(
#'   participant = c(1, 1, 2, 2),
#'   response = c("left", "NULL", "left", "right"),
#'   acc = c(TRUE, FALSE, TRUE, FALSE)
#' )
#' filter_low_perf(trial_perf, min_resp = 0.75, min_acc = 0.75, .by = "participant")
filter_low_perf <- function(data, min_resp, min_acc, .by) {
  data |>
    dplyr::mutate(responded = !is.na(response) & response != "NULL") |>
    dplyr::summarise(
      pResp = mean(responded),
      pAcc = mean(as.logical(acc)[responded] %in% TRUE),
      .by = dplyr::all_of(.by)
    ) |>
    dplyr::filter(pResp < min_resp | pAcc < min_acc)
}

# ---- trial and response cleaning ----

#' Score retrieval responses by response type.
#'
#' @param data A data frame with one row per retrieval response option and
#'   columns `target`, `distractor`, and `response`. Each `distractor` is the
#'   one shown in the same processing pair as its `target`; a response of
#'   `"NULL"` means no response was given.
#' @param .by Column name, or names, that define one retrieval trial. Other
#'   targets and distractors are searched within each `.by` group.
#' @return The original data frame with six added response-scoring columns:
#'   `Correct`, `NoRes`, `Dist`, `OtherDist`, `Other`, and `NPL`.
#' @details `Dist` is the distractor paired with the tested item, and
#'   `OtherDist` is any other distractor from the same trial. `NPL` counts
#'   not-presented lures, so the five response types and `NoRes` sum to 1.
#'   This helper only scores response type. Keep retrieval filtering,
#'   joins with processing-task data, trial ordering, and file output visible in
#'   the analysis scripts.
#' @examples
#' trial_resp <- data.frame(
#'   participant = c(1, 1),
#'   trialID = c(1, 1),
#'   target = c("image1", "image2"),
#'   distractor = c("image3", "image4"),
#'   response = c("image1", "image1")
#' )
#' score_retrieval_response(trial_resp, .by = c("participant", "trialID"))
score_retrieval_response <- function(data, .by) {
  data |>
    dplyr::mutate(
      Correct = as.numeric(response == target),
      NoRes = as.numeric(response == "NULL")
    ) |>
    dplyr::mutate(
      Dist = as.numeric(!is.na(distractor) & response == distractor),
      OtherDist = as.numeric(Dist == 0 & response %in% distractor),
      Other = as.numeric(Correct == 0 & response %in% target),
      .by = dplyr::all_of(.by)
    ) |>
    dplyr::mutate(NPL = 1 - Correct - Other - Dist - OtherDist - NoRes)
}

#' Remove implausible and outlying reaction times.
#'
#' @param rt A numeric vector of reaction times, usually measured in seconds.
#' @param min_cutoff The smallest plausible reaction time. Values below this are
#'   replaced with `NA`.
#' @param sd_cutoff The number of standard deviations used for the upper and
#'   lower outlier bounds.
#' @return A numeric vector with the same length as `rt`. Values below
#'   `min_cutoff` or outside `mean(rt) +/- sd_cutoff * sd(rt)` are replaced with
#'   `NA`. Missing values are ignored when computing the mean and SD.
#' @details When RT should be cleaned separately by participant, phase, or
#'   condition, call this function inside `dplyr::mutate()` with `.by`. This
#'   keeps the grouping rule visible in the preprocessing pipeline.
#' @examples
#' clean_rt(c(0.1, 0.5, 0.6, 4.0), min_cutoff = 0.2, sd_cutoff = 3)
#' dplyr::mutate(df, RT = clean_rt(RT, min_cutoff = 0.2, sd_cutoff = 3), .by = phase)
clean_rt <- function(rt, min_cutoff, sd_cutoff) {
  outlier <- abs(rt - mean(rt, na.rm = TRUE)) > sd_cutoff * stats::sd(rt, na.rm = TRUE)
  replace(rt, which(rt < min_cutoff | outlier), NA_real_)
}
