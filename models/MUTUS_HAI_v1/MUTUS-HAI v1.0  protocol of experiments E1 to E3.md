# MUTUS-HAI v1.0: protocol of experiments E1 to E3

Model: MUTUS-HAI v1.0 (code build 1.3) with the calibrated presets `requests: trait` and `requests: switch`. Platform: NetLogo 7 (tested in 7.0.3). Analysis: `MUTUS_HAI_analysis.R` (base R only). The protocol complements section 9 of the ODD protocol and gives the exact settings needed to reproduce every table.

Because the random seed of a run equals its run number (BehaviorSpace), the same settings give the same tables in the same NetLogo version. Section 4 lists reference values for a check.

## 1. E1: calibration of the effort rules (in R)

The rules are fitted in R with an exact replica of the effort generator (`gen_effort()` in the script), which mirrors the NetLogo formulas and was checked against BehaviorSpace output. The 16 calibration statistics are the distribution of first-request effort (five levels), the shares of four profiles, the share of sequential profiles, and the shares of three profiles conditional on low or high first-request effort. Four statistics of the students who began with a task-help request (n = 7) are held out. The targets and the classification of profiles are in Block 0 of the script.

Tuning: Nelder-Mead (`calibrate()`) with several random starts, 300 cohorts of 61 students per evaluation, squared standardised distance on the calibration statistics. Validation: 500 cohorts with new seeds. Decision criterion, fixed before E2: a rule is **sufficient** if at most 2 of the 16 calibration statistics and at most 1 of the 4 hold-out statistics lie outside the 95% interval across the simulated cohorts.

Table 1. Result of E1 (validation with 500 cohorts).

| Rule | Free parameters | Values | Outside the interval (calibration / hold-out) | Partial correlation of e2 and e3 given e1 | Verdict |
|---|---|---|---|---|---|
| Trait (preset) | 4 | `trait-strength` 0.75, `effort-noise` 1.47, `effort-mu2` 1.89, `effort-mu3` 2.33 | 5 / 0 | 0.17 (SD 0.14) | not sufficient |
| Switch (preset) | 5 | `carry-requests` -0.30, `carry-revision` 0.71, `effort-noise` 1.62, `effort-mu2` 2.17, `effort-mu3` 2.43 | 2 / 0 | 0.00 (SD 0.14) | sufficient |
| Null | 3 | `effort-noise` 1.74, `effort-mu2` 2.12, `effort-mu3` 2.29 | 6 / 1 | 0.02 | not sufficient |
| Combined (exploratory) | 6 | `trait-strength` 0.73, `carry-requests` -0.48, `carry-revision` 0.30, `effort-noise` 1.39, `effort-mu2` 2.03, `effort-mu3` 2.21 | 2 / 0 | 0.16 | sufficient |

How to read Table 1:

- The signs of the fitted carry-over are substantively meaningful. After a weak first request a student makes more additional requests (negative `carry-requests`) and revises the text manually less often (positive `carry-revision`). This agrees with the descriptions of compensators and of light revision in the empirical study.
- All four rules miss the observed peak of first-request effort at level 2 (statistic `e1_2` is outside the interval for every rule). This is a property of the generator of the first request, not of the mechanism under test.
- For the switch rule the statistic `hyb_high` (share of hybrid profiles among students with high first-request effort) is also outside the interval. For the trait rule `e1_1`, `noreq_low`, `noreq_high` and `hyb_high` are outside as well. The rules differ in the conditional shares.
- The verdict depends on the threshold. With a threshold of one calibration statistic no rule passes.
- The calibration used the same tables as the evaluation, so "sufficient" means "can be reconciled with the data", not "predicted the data".
- The partial correlation has a standard deviation of about 0.14 across cohorts of 54 students, so 0.17 and 0.00 are separated only weakly. It can be decisive only with student-level records.

## 2. E2: confirmation in BehaviorSpace

Four experiments. Common settings:

```
Setup commands:                  setup
Go commands:                     go
Time limit:                      1
Repetitions:                     500
Measure runs at every step:      off
Metrics:                         student-table
```

Variables, in the BehaviorSpace format.

E2a trait:
```
["scenario" "requests: trait"]
["num-students" 61]
["num-ai" 0]
["help-first-share" 0.115]
```

E2b switch:
```
["scenario" "requests: switch"]
["num-students" 61]
["num-ai" 0]
["help-first-share" 0.115]
```

E2c null (scenario `custom`; parameters that are not listed keep their defaults, so list all of them):
```
["scenario" "custom"]
["num-students" 61]
["num-ai" 0]
["help-first-share" 0.115]
["student-requests?" true]
["trait-strength" 0]
["carry-requests" 0]
["carry-revision" 0]
["help-trait-link" 0]
["help-carry" 0]
["help-shift" 0.5]
["effort-mu1" 2.83]
["effort-mu2" 2.12]
["effort-mu3" 2.29]
["effort-noise" 1.74]
```

E2d combined (exploratory):
```
["scenario" "custom"]
["num-students" 61]
["num-ai" 0]
["help-first-share" 0.115]
["student-requests?" true]
["trait-strength" 0.73]
["carry-requests" -0.48]
["carry-revision" 0.3]
["help-trait-link" 1]
["help-carry" 0.4]
["help-shift" 0.8]
["effort-mu1" 2.83]
["effort-mu2" 2.03]
["effort-mu3" 2.21]
["effort-noise" 1.39]
```

Caveat for `custom`: a listed parameter set to exactly 0 receives its default value if that default is not 0. Among the parameters above this concerns only `effort-noise`, `effort-mu2` and `effort-mu3`, which are never set to 0 here. The mechanism parameters (`trait-strength`, `carry-requests`, `carry-revision`, `help-trait-link`, `help-shift`, `help-carry`) default to 0, so setting them to 0 is safe.

Analysis, once per table:

```r
source("MUTUS_HAI_analysis.R")
raw <- read_bs("E2a_trait.csv")                 # the table of your experiment
S   <- run_stats(parse_students(raw))           # one row per simulated cohort
tab <- ppc(S, targets); print(tab)              # 20 statistics with 95% intervals
sufficient(tab)
c(mean = mean(S$pcor, na.rm = TRUE), sd = sd(S$pcor, na.rm = TRUE))
```

Each cohort has 61 students. The 16 calibration statistics are computed for the students whose first request was task completion (about 54 per cohort), the 4 hold-out statistics for the students whose first request was task help (about 7). The 95% interval of a statistic is the 2.5% and 97.5% quantiles over the 500 cohorts.

## 3. E3: dynamics over a semester

Question: do the rules differ in their consequences for skill and for the composition of visits by source of success? Control: the scenario without requests.

E3a control:
```
Time limit: 150
Repetitions: 30
["scenario" "no AI"]
["num-students" 61]
["num-ai" 0]
["help-first-share" 0.115]
```

E3b requests:
```
Time limit: 150
Repetitions: 30
["scenario" "requests: trait" "requests: switch"]
["num-students" 61]
["num-ai" 0]
["help-first-share" 0 0.115 0.5]
```

Common settings and metrics (one metric per line; "Measure runs at every step" off):

```
mean-student-skill
student-skill-gain
share-of "IND"
share-of "ZPD-H"
share-of "ZPD-AI"
share-of "EASY-AI"
interiorized-pairs
independent-reach
assisted-reach
zpd-width
mean-quality-ai
student-table
```

Size: 30 runs of the control and 180 runs of E3b (2 scenarios by 3 shares of task-help first requests by 30 repetitions), 210 runs in total.

Analysis:

```r
source("MUTUS_HAI_analysis.R")
files <- c("E3a.csv", "E3b.csv")
raw <- do.call(rbind, lapply(files, read_bs))
raw$`help-first-share`[raw$scenario == "no AI"] <- NA
mets <- c("mean-student-skill", "student-skill-gain", 'share-of "IND"', 'share-of "ZPD-H"',
          'share-of "ZPD-AI"', 'share-of "EASY-AI"', "interiorized-pairs",
          "independent-reach", "assisted-reach", "zpd-width", "mean-quality-ai")
dyn_summary(raw, c("scenario", "help-first-share"), mets)
# student level, one scenario at a time:
b <- read_bs("E3b.csv")
effort_skill(parse_students(b[b$scenario == "requests: switch", ]))
```

## 4. Reference values

### E2 (500 cohorts per rule)

| Experiment | Calibration statistics outside the interval (of 16) | Hold-out statistics outside (of 4) | Partial correlation, mean (SD) | `sufficient()` |
|---|---|---|---|---|
| E2a trait | 5: `e1_1`, `e1_2`, `noreq_low`, `noreq_high`, `hyb_high` | 0 | 0.169 (0.141) | FALSE |
| E2b switch | 2: `e1_2`, `hyb_high` | 0 | 0.004 (0.139) | TRUE |
| E2c null | 6: `e1_1`, `e1_2`, `noreq_low`, `noreq_high`, `hyb_low`, `hyb_high` | 1: `help_hyb` | 0.018 (0.139) | FALSE |
| E2d combined | 2: `e1_2`, `hyb_high` | 0 | 0.155 (0.140) | TRUE |

If the numbers differ, first check that all parameters of `custom` are listed under "Vary variables" and that the presets of build 1.3 are in the code. A table that is identical to the table of another rule, to the last digit, indicates that the wrong file was read or that the parameters of the other rule were left in the experiment. The list "Vary variables" for globals without widgets was not verified in the graphical dialog; in headless runs these globals are set correctly.

### E3 (30 runs per setting; mean with standard error in parentheses)

| Setting | Skill gain | IND share | ZPD-H share | ZPD-AI share | EASY-AI share | Interiorized pairs |
|---|---|---|---|---|---|---|
| no AI | 0.080 (0.002) | 0.543 (0.008) | 0.086 (0.003) | 0 | 0 | 29.0 (1.2) |
| switch, h = 0 | 0.077 (0.002) | 0.511 (0.007) | 0.107 (0.003) | 0.018 (0.001) | 0.034 (0.001) | 31.2 (1.4) |
| switch, h = 0.115 | 0.082 (0.002) | 0.500 (0.008) | 0.110 (0.003) | 0.019 (0.001) | 0.033 (0.001) | 33.4 (1.2) |
| switch, h = 0.5 | 0.082 (0.002) | 0.513 (0.009) | 0.107 (0.003) | 0.014 (0.001) | 0.023 (0.001) | 33.1 (1.7) |
| trait, h = 0 | 0.081 (0.002) | 0.509 (0.007) | 0.108 (0.003) | 0.017 (0.001) | 0.033 (0.001) | 31.9 (1.5) |
| trait, h = 0.115 | 0.083 (0.002) | 0.511 (0.005) | 0.114 (0.003) | 0.017 (0.001) | 0.028 (0.001) | 33.3 (1.9) |
| trait, h = 0.5 | 0.083 (0.002) | 0.502 (0.006) | 0.114 (0.004) | 0.012 (0.001) | 0.018 (0.001) | 33.4 (1.3) |

Here h denotes `help-first-share`. Mean quality of AI-written text is 0.074, 0.067 and 0.037 for the switch rule at h = 0, 0.115 and 0.5 (standard errors about 0.001).

Student-level regression of skill gain on e1, e2, e3 and h (switch scenario, `effort_skill()`): the coefficients of e1, e2 and e3 are -0.0003, -0.0008 and 0.0014 (p-values 0.78, 0.33 and 0.09); the coefficient of h is 0.006 (p = 0.045).

## 5. How to interpret E3

- Skill gain is **equifinal**: it does not differ across the two rules or across the share of task-help first requests, and the effort levels do not predict it at the student level. This must be reported as equifinality in skill, not as the absence of any effect of effort: in the model effort acts through a single writing session per student.
- The rules and the share of help change the composition of work more than the outcome. Compared with the control, the share of unassisted visits falls from 0.54 to about 0.50 to 0.51 and the share of human-assisted visits within the ZPD rises from 0.086 to about 0.107 to 0.114. AI-assisted visits within the ZPD are rare (0.012 to 0.019) and decline as more students ask for help.
- The difference in interiorized pairs between the control and the request scenarios is 2 to 5 pairs at standard errors of 1 to 2, which is at the border of noise. If a conclusion is to rely on it, increase the number of repetitions to about 100.
- The coefficient of h in the student-level regression is borderline and is one of four tested; do not read it as an established effect.

## 6. Notes on reproduction

- Run time: the four E2 experiments of 500 one-tick runs each take about one minute in parallel; the 210 runs of E3 take a few minutes of processor time.
- The raw tables are not part of the deposit. They can be regenerated from the settings above.
- Version: the code header should read 1.0 in the release. The numbers above were obtained with build 1.3, which is the same code.
