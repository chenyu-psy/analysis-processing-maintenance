# Is There a Trade-Off Between Processing and Maintenance of Information in Working Memory?

This repository contains the data and R/Quarto analyses for the manuscript "Is there a trade-off between processing and maintenance of information in working memory?" It reproduces the model fits, result figures, and Bayes-factor tables reported in the manuscript.

Three complex-span experiments combined a size-judgment processing task with a memory task for object images. The conditions varied the components of the processing task: a constant response, a size judgment, a more demanding size judgment (Experiments 2 and 3), and the encoding of a distractor object. Each condition with a processing task had a single-task phase and a complex-span phase.

## Getting started

### Requirements

- R
- RStudio, Positron, VS Code, or any editor that can run R chunks in Quarto (`.qmd`) files
- `cmdstanr` with CmdStan, installed once with `cmdstanr::install_cmdstan()`
- Internet access on the first run. The scripts load all packages with `pacman`, which installs missing ones: CRAN packages with `p_load()`, and `chenyu-psy/smartr@v0.3.2` and `chenyu-psy/taskr@v0.3.1` from GitHub with `p_load_gh()`.

### Data

The data are stored in two stages. The experiment scripts (`01`–`03`) write the second stage from the first:

| Folder | Contents | Participants |
|---|---|---|
| `data/source/` | De-identified trials (`Data_Exp*.csv`) and post-experiment surveys (`Survey_Exp*.csv`), one pair per experiment | All recruited |
| `data/processed/` | Processing-task trials (`*_Processing.rds`), scored memory responses (`*_Ret.rds`), and cognitive-load summaries (`*_load.rds`) | Final sample |

For additional analyses of the reported sample, use `data/processed/`. To select participants differently, start from `data/source/`, where the experiment scripts apply the exclusions.

### Scripts

Run the scripts from the project root, for example by opening `processing-analysis.Rproj` in RStudio. The experiment scripts are independent of each other. Scripts 04 and 05 use only the processed data, which are included, so they can be run without rerunning the experiment scripts.

| Script | Description |
|---|---|
| `scripts/01_analysis_Exp1.qmd` | Applies the exclusions, prepares the data, plots processing and memory performance, and fits the processing and memory models of Experiment 1. |
| `scripts/02_analysis_Exp2.qmd` | Does the same for Experiment 2. |
| `scripts/03_analysis_Exp3.qmd` | Does the same for Experiment 3, with its No-Distractor and Distractor Groups. |
| `scripts/04_analysis_CL.qmd` | Plots memory accuracy in all three experiments and fits the cognitive-load model (Barrouillet et al., 2004). |
| `scripts/05_analysis_M3.qmd` | Fits the memory measurement model (M3; Oberauer & Lewandowsky, 2019) to each experiment with bmm (Frischkorn & Li, 2026; Frischkorn & Popov, 2025), and plots its parameters and posterior predictions. |

### Results

The results are saved in `results/`:

| Folder | Contents |
|---|---|
| `results/models/` | Fitted models, one `.rds` per model, in one folder per script |
| `results/figures/` | Result figures (PNG), in one folder per script |
| `results/stats/` | Bayes-factor tables of the processing and memory models of each experiment |

The figures and Bayes-factor tables are included, so the reported results can be inspected without fitting any model. The fitted models are not included; they are created when the models are fitted. Depending on computing power, a fit takes from a few hours to several days, and the reaction-time models take longest.

### Fitting the models

Scripts 01–03 and 05 submit each fit through `taskr`, which runs it in the background. Run the prior-model and Bayes-factor chunks of a script only after its fit has finished, as marked in each script. Script 04 fits its model directly.

Adjust only `cores` and `threads` to the available machine; the other settings in the fit calls reproduce the reported results. `cores` sets how many of the eight chains run in parallel, and `threads = brms::threading(t)` sets the number of threads within each chain. Keep `cores × t` within the number of physical cores. Threading mainly speeds up the reaction-time models, which are fitted to many trials; the other models are small and gain little from it.

## Coding conventions

In the data and scripts, the `condition` values code the processing components of each condition.

**Experiment 1**

| Code | Condition |
|---|---|
| `A` | None |
| `B` | Response (R) |
| `C` | Judgment + Response (J + R) |
| `D` | Encoding + Judgment + Response (E + J + R) |

**Experiment 2**

| Code | Condition |
|---|---|
| `B` | Response (R) |
| `C2` | Double-Judgment + Response (D-J + R) |
| `D` | Encoding + Judgment + Response (E + J + R) |

**Experiment 3**

| Code | Condition | Group |
|---|---|---|
| `B` | Response (R) | Both |
| `C1` | Judgment + Response (J + R) | No-Distractor (`noDist`) |
| `C2` | Double-Judgment + Response (D-J + R) | No-Distractor (`noDist`) |
| `D1` | Encoding + Judgment + Response (E + J + R) | Distractor (`Dist`) |
| `D2` | Encoding + Double-Judgment + Response (E + D-J + R) | Distractor (`Dist`) |

The `phase` values are `ST` for the single-task phase and `CS` for the complex-span phase.

The scored memory responses (`*_Ret.rds`) code each response as follows:

| Code | Response |
|---|---|
| `Correct` | The tested memory item |
| `Other` | Another memory item of the same trial |
| `Dist` | The distractor shown with the tested item |
| `OtherDist` | Another distractor of the same trial |
| `NPL` | A not-presented lure |
| `NoRes` | No response |

## Other contents

- `helpers/`: shared preprocessing, labeling, modeling, and plotting functions, each documented with roxygen comments.

## References

- Barrouillet, P., Bernardin, S., & Camos, V. (2004). Time constraints and resource sharing in adults' working memory spans. *Journal of Experimental Psychology: General*, *133*(1), 83–100. https://doi.org/10.1037/0096-3445.133.1.83
- Frischkorn, G. T., & Li, C. (2026). *Applying the memory measurement model (M3): A tutorial using the bmm R package* [Preprint]. OSF. https://osf.io/tcuzx_v1
- Frischkorn, G. T., & Popov, V. (2025). A tutorial for estimating Bayesian hierarchical mixture models for visual working memory tasks: Introducing the Bayesian Measurement Modeling (bmm) package for R. *Behavior Research Methods*, *57*(5), 144. https://doi.org/10.3758/s13428-025-02643-0
- Oberauer, K., & Lewandowsky, S. (2019). Simple measurement models for complex working-memory tasks. *Psychological Review*, *126*(6), 880–932. https://doi.org/10.1037/rev0000159
