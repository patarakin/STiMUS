# MUTUS-HAI v1.0

**MUTUS-HAI** (Mutualism in Texts and Understanding of Students, with Human-AI participants) is a NetLogo 7 agent-based model of a student group working with a course wiki. Help from human-written texts, AI-written texts and an AI tutor lowers the effective difficulty of articles; every student visit is classified by the source of its success. In the request scenarios, students hold a writing session with an AI assistant, and the model tests which rule of learner effort, a stable propensity or a dependence on the first request, can reproduce the effort profiles observed in a study of 61 students.

MUTUS-HAI is a version of [MUTUS v1.0](https://doi.org/10.25937/0k5b-0p21). Model description: `MUTUS_HAI_ODD_v1.0.md`. Deposit materials: `COMSES_deposit.md`.

## Quick start

1. Install NetLogo 7.0 or later. No extensions are needed.
2. Open `MUTUS_HAI_v1.nlogox`.
3. Choose a `scenario`, press `setup`, then `go`. A run stops after 150 ticks (one semester).

| Control | Meaning | Default |
|---|---|---|
| `scenario` | `no AI`, `AI performer`, `AI tutor`, `requests: trait`, `requests: switch`, `custom` | |
| `num-students` | number of students | 61 |
| `num-ai` | number of AI agents (AI scenarios only) | 4 |
| `ai-withdraw-tick` | tick at which AI agents stop acting; 0 means never | 0 |
| `help-first-share` | probability scale of a task-help first request (request scenarios) | 0.115 |

All other parameters are globals set in the code (`load-defaults`, `apply-scenario`). Every scenario except `custom` starts from the defaults. Under `custom` the parameter values are used as they are; list a parameter under "Vary variables" in BehaviorSpace to sweep it, and note that a listed parameter set to exactly 0 receives its default value if that default is not 0.

In the view, articles are squares coloured by topic cluster (grey when faded); students are persons shaded blue by skill; AI agents are circles (orange performers, cyan tutors). The three plots show the two levels of development (independent and assisted reach), the shares of visits by source of success, and skill and help.

## Files

| File | Contents |
|---|---|
| `MUTUS_HAI_v1.0.nlogox` | the model with interface, Info tab and BehaviorSpace experiments |
| `MUTUS_HAI_v1.0.html` | browser version, if exported |
| `MUTUS_HAI-code-v1.0.nls` | the code as plain text |
| `MUTUS_HAI-info.md` | the Info tab as plain text |
| `MUTUS_HAI_ODD_v1.0.md`, `.pdf` | ODD protocol |
| `MUTUS_HAI_v1.0_experiments.xml` | BehaviorSpace experiments E2a to E2d, E3a, E3b |
| `MUTUS_HAI_E2_E3_protocol.md` | experiment protocol |
| `MUTUS_HAI_analysis.R` | analysis in base R |
| `COMSES_deposit.md` | deposit text and metadata for CoMSES |
| `results/` | summary tables of E2 and E3 |

## Experiments

The seed of each run equals its run number, so the tables are reproducible. All experiments use `setup` as setup commands and `go` as go commands, with "Measure runs at every step" switched off.

### E2: sufficiency of the effort rules

Time limit 1, 500 repetitions, one metric: `student-table`. Common settings: `["num-students" 61] ["num-ai" 0] ["help-first-share" 0.115]`.

| Experiment | Settings besides the common ones |
|---|---|
| E2a trait | `["scenario" "requests: trait"]` |
| E2b switch | `["scenario" "requests: switch"]` |
| E2c null | `["scenario" "custom"] ["student-requests?" true] ["trait-strength" 0] ["carry-requests" 0] ["carry-revision" 0] ["help-trait-link" 0] ["help-carry" 0] ["help-shift" 0.5] ["effort-mu1" 2.83] ["effort-mu2" 2.12] ["effort-mu3" 2.29] ["effort-noise" 1.74]` |
| E2d combined | `["scenario" "custom"] ["student-requests?" true] ["trait-strength" 0.73] ["carry-requests" -0.48] ["carry-revision" 0.3] ["help-trait-link" 1] ["help-carry" 0.4] ["help-shift" 0.8] ["effort-mu1" 2.83] ["effort-mu2" 2.03] ["effort-mu3" 2.21] ["effort-noise" 1.39]` |

Analysis, once per table:

```r
source("MUTUS_HAI_analysis.R")
raw <- read_bs("E2b_switch.csv")
S   <- run_stats(parse_students(raw))          # one row per simulated cohort
tab <- ppc(S, targets); print(tab)             # 20 statistics with 95% intervals
sufficient(tab)                                # at most 2 of 16 calibration and 1 of 4 hold-out outside
c(mean = mean(S$pcor, na.rm = TRUE), sd = sd(S$pcor, na.rm = TRUE))
```

Reference values for a reproduction (NetLogo 7.0.3):

| Experiment | Calibration statistics outside the 95% interval (of 16) | Hold-out statistics outside (of 4) | Partial correlation of e2, e3 given e1 (mean) | `sufficient()` |
|---|---|---|---|---|
| E2a trait | 5: `e1_1`, `e1_2`, `noreq_low`, `noreq_high`, `hyb_high` | 0 | 0.169 | FALSE |
| E2b switch | 2: `e1_2`, `hyb_high` | 0 | 0.004 | TRUE |
| E2c null | 6: `e1_1`, `e1_2`, `noreq_low`, `noreq_high`, `hyb_low`, `hyb_high` | 1: `help_hyb` | 0.018 | FALSE |
| E2d combined | 2: `e1_2`, `hyb_high` | 0 | 0.155 | TRUE |

### E3: dynamics over a semester

Time limit 150, 30 repetitions per setting. Common settings: `["num-students" 61] ["num-ai" 0]`.

| Experiment | Settings |
|---|---|
| E3a control | `["scenario" "no AI"] ["help-first-share" 0.115]` |
| E3b requests | `["scenario" "requests: trait" "requests: switch"] ["help-first-share" 0 0.115 0.5]` |

Metrics (one per line): `mean-student-skill`, `student-skill-gain`, `share-of "IND"`, `share-of "ZPD-H"`, `share-of "ZPD-AI"`, `share-of "EASY-AI"`, `interiorized-pairs`, `independent-reach`, `assisted-reach`, `zpd-width`, `mean-quality-ai`, `student-table`.

```r
files <- c("E3a.csv", "E3b.csv")
raw <- do.call(rbind, lapply(files, read_bs))
raw$`help-first-share`[raw$scenario == "no AI"] <- NA
mets <- c("mean-student-skill", "student-skill-gain", 'share-of "IND"', 'share-of "ZPD-H"',
          'share-of "ZPD-AI"', 'share-of "EASY-AI"', "interiorized-pairs",
          "independent-reach", "assisted-reach", "zpd-width", "mean-quality-ai")
dyn_summary(raw, c("scenario", "help-first-share"), mets)
effort_skill(parse_students(raw[raw$scenario == "requests: switch", ]))   # effort and skill gain
```

Reference values (mean of 30 runs; standard error in parentheses):

| Setting | Skill gain | IND share | ZPD-H share | ZPD-AI share | Interiorized pairs |
|---|---|---|---|---|---|
| no AI | 0.080 (0.002) | 0.543 (0.008) | 0.086 (0.003) | 0 | 29.0 (1.2) |
| switch, help share 0.115 | 0.082 (0.002) | 0.500 (0.008) | 0.110 (0.003) | 0.019 (0.001) | 33.4 (1.2) |
| trait, help share 0.115 | 0.083 (0.002) | 0.511 (0.005) | 0.114 (0.003) | 0.017 (0.001) | 33.3 (1.9) |

The full table (all seven settings) is in section 9.3 of the ODD protocol.

### Calibration (E1)

The R script contains a replica of the effort generator that mirrors the NetLogo formulas (checked against BehaviorSpace output). The presets of `requests: trait` and `requests: switch` and the parameters of the null and combined rules were obtained with `calibrate()` (Nelder-Mead with several random starts, 300 cohorts of 61 students per evaluation) on the 16 calibration statistics. The targets and the classification of profiles are in Block 0 of the script.

## Output tables

`student-table` reports one record per student, records separated by `;` and fields by `:`:

`id:activity:active:skill0:skill:gainIND:gainZPDH:gainZPDAI:interiorized:nFAIL:nIND:nZPDH:nZPDAI:nEASYOWN:nEASYAI:theta:h:e1:e2:e3:session-tick`

`parse_students()` in the R script splits it into a data frame with one row per student and run. The other table reporters are `article-table`, `web-edgelist`, `visit-sequence` and `renewal-list`.

## Known limitations

See section 10 of the ODD protocol. In short: effort enters the model through one session per student; the generator of first-request effort does not reproduce the observed peak at level 2; calibration and evaluation use the same tables and the hold-out group has seven students; the verdict "sufficient" means that a rule can be reconciled with the data, not that the data were predicted.

## Citation

Patarakin, Y. (2026). MUTUS-HAI: An Agent-Based Model of Human and AI Help, Learner Effort and the Zone of Proximal Development in a Course Wiki (Version 1.0.0). CoMSES Computational Model Library. DOI: [to be assigned]

Parent model: Patarakin, Y. (2026). MUTUS (Mutualism in Texts and Understanding of Students), Version 1.0.0. https://doi.org/10.25937/0k5b-0p21

## License

GPL-2.0, as for MUTUS v1.0 and STiMUS-HAI.

## Contact

Yevgeny Patarakin, Institute of Education, HSE University; Institute of Digital Education, Moscow City University.
