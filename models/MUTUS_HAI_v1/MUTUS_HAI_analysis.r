## MUTUS-HAI RQ6: analysis of BehaviorSpace output (base R only)
## Usage: source this file, then run the blocks you need (Block 1 = parsing,
## Block 2 = effort profiles, Block 3 = sufficiency test, Block 4 = screening
## in R, Block 5 = dynamic scalars). Each block is self-contained.

## ---- Block 0. Fixed before any run: classification and targets -------------
# Profile thresholds (pre-registered)
#   no extra requests: e2 == 0;  no revision: e3 == 0
#   no effort: e2 == 0 & e3 == 0;  sequential: exactly one of e2, e3 is 0
#   hybrid high: e2 >= 3 & e3 >= 3;  moderate dual: all other students
# Low first request effort: e1 <= 2; high: e1 >= 3
# Observed targets (Effort-ZPD, Tables 3-10, completers n = 54)
targets <- c(
  e1_1 = 6/54, e1_2 = 19/54, e1_3 = 12/54, e1_4 = 12/54, e1_5 = 5/54,
  no_req = 11/54, no_man = 10/54, none = 2/54, hybrid = 12/54, seq = 17/54,
  noreq_low = 1/25, noreq_high = 10/29,
  noman_low = 6/25, noman_high = 4/29,
  hyb_low   = 1/25, hyb_high   = 11/29,
  # help group (Table 4 and its profiles), n = 7: hold-out
  help_hyb = 4/7, help_extra = 5/7, help_rev = 6/7, help_e1hi = 5/7)
calib   <- c("e1_1","e1_2","e1_3","e1_4","e1_5","no_req","no_man","none","hybrid","seq",
             "noreq_low","noreq_high","noman_low","noman_high","hyb_low","hyb_high")
holdout <- c("help_hyb","help_extra","help_rev","help_e1hi")
# Why the conditional statistics are in the calibration set: the pilot showed that the
# marginals do not identify the signs of the carry-over coefficients. Hold-out: the help
# group and, outside this script, the partial correlation from the student-level coding.

## ---- Block 1. Parse BehaviorSpace table output ------------------------------
read_bs <- function(file, table_col = "student-table") {
  raw <- read.csv(file, skip = 6, check.names = FALSE, stringsAsFactors = FALSE)
  names(raw)[names(raw) == "[run number]"] <- "run"
  raw
}
st_names <- c("id","activity","active","skill0","skill","gainIND","gainZPDH","gainZPDAI",
              "interiorized","nFAIL","nIND","nZPDH","nZPDAI","nEASYOWN","nEASYAI",
              "theta","h","e1","e2","e3","session")
parse_students <- function(raw, col = "student-table") {
  out <- lapply(seq_len(nrow(raw)), function(i) {
    recs <- strsplit(raw[[col]][i], ";", fixed = TRUE)[[1]]
    m <- do.call(rbind, lapply(strsplit(recs, ":", fixed = TRUE), as.numeric))
    d <- as.data.frame(m); names(d) <- st_names; d$run <- raw$run[i]; d
  })
  do.call(rbind, out)
}

## ---- Block 2. Profiles and cohort statistics --------------------------------
pcor_e23 <- function(d) {                      # partial correlation of e2, e3 given e1
  if (sd(d$e2) == 0 || sd(d$e3) == 0) return(NA_real_)
  cor(resid(lm(e2 ~ e1, d)), resid(lm(e3 ~ e1, d)))
}
cohort_stats <- function(all, pc = TRUE) {     # all: students of ONE run
  d <- all[all$h == 0, ]; hp <- all[all$h == 1, ]
  low <- d$e1 <= 2; hi <- !low
  hyb <- d$e2 >= 3 & d$e3 >= 3
  none <- d$e2 == 0 & d$e3 == 0
  seqp <- (d$e2 == 0) != (d$e3 == 0)
  c(setNames(sapply(1:5, function(l) mean(d$e1 == l)), paste0("e1_", 1:5)),
    no_req = mean(d$e2 == 0), no_man = mean(d$e3 == 0), none = mean(none),
    hybrid = mean(hyb), seq = mean(seqp),
    noreq_low = mean(d$e2[low] == 0), noreq_high = mean(d$e2[hi] == 0),
    noman_low = mean(d$e3[low] == 0), noman_high = mean(d$e3[hi] == 0),
    hyb_low = mean(hyb[low]), hyb_high = mean(hyb[hi]),
    help_hyb = mean(hp$e2 >= 3 & hp$e3 >= 3), help_extra = mean(hp$e2 > 0),
    help_rev = mean(hp$e3 > 0), help_e1hi = mean(hp$e1 >= 4),
    pcor = if (pc) pcor_e23(d) else NA_real_, n = nrow(d), n_help = nrow(hp))
}
run_stats <- function(students, by = "run") {
  r <- split(students, students[[by]])
  as.data.frame(do.call(rbind, lapply(r, cohort_stats)))
}

## ---- Block 3. Sufficiency test (posterior predictive check) ----------------
# S: data.frame of cohort statistics, one row per simulated cohort (one setting).
ppc <- function(S, targets, level = 0.95) {
  a <- (1 - level) / 2
  lo <- sapply(names(targets), function(k) quantile(S[[k]], a,     na.rm = TRUE))
  hi <- sapply(names(targets), function(k) quantile(S[[k]], 1 - a, na.rm = TRUE))
  data.frame(stat = names(targets), observed = round(targets, 3),
             sim_mean = round(sapply(names(targets), function(k) mean(S[[k]], na.rm = TRUE)), 3),
             lo = round(lo, 3), hi = round(hi, 3),
             inside = targets >= lo & targets <= hi,
             set = ifelse(names(targets) %in% calib, "calibration", "holdout"),
             row.names = NULL)
}
# Criterion (fixed before E2): sufficient if at most 2 of the 16 calibration statistics
# and at most 1 of the 4 hold-out statistics fall outside the 95% interval.
sufficient <- function(tab) {
  with(tab, sum(!inside[set == "calibration"]) <= 2 & sum(!inside[set == "holdout"]) <= 1)
}
# Distance used for ranking settings in the screening (squared standardised error)
dist_to_targets <- function(S, keys = calib, targets. = targets) {
  sum(sapply(keys, function(k) {
    z <- (mean(S[[k]], na.rm = TRUE) - targets.[k]) / max(sd(S[[k]], na.rm = TRUE), 0.02)
    z^2 }))
}

## ---- Block 4. Screening in R: replica of setup-requests ---------------------
# Mirrors the NetLogo formulas (checked against BehaviorSpace output).
gen_effort <- function(n = 20000, lambda = 0, gamma2 = 0, gamma3 = 0, sigma = 1,
                       mu1 = 2.83, mu2 = 2, mu3 = 2, help_shift = 0, help_carry = 0,
                       help_share = 0.115, help_link = 1, seed = 1) {
  set.seed(seed)
  theta <- rnorm(n)
  h  <- rbinom(n, 1, plogis(qlogis(help_share) + help_link * theta))
  d1 <- lambda * theta + help_shift * h + sigma * rnorm(n)
  rnd <- function(x) floor(x + 0.5)                   # NetLogo round
  e1 <- pmin(pmax(rnd(mu1 + d1), 1), 5)
  e2 <- pmin(pmax(rnd(mu2 + lambda * theta + gamma2 * d1 + help_carry * h + sigma * rnorm(n)), 0), 5)
  e3 <- pmin(pmax(rnd(mu3 + lambda * theta + gamma3 * d1 + help_carry * h + sigma * rnorm(n)), 0), 5)
  data.frame(h = h, e1 = e1, e2 = e2, e3 = e3)
}
# Example of a screening grid (switch with separate carry-over):
# grid <- expand.grid(gamma2 = seq(-1, 1, 0.5), gamma3 = seq(-0.5, 1.5, 0.5),
#                     sigma = c(0.85, 1.1, 1.4), mu2 = c(2, 2.4), mu3 = c(2, 3))
# Each row: draw 200 cohorts of 61 students (gen_effort with n = 61 * 200, split into
# cohorts), compute cohort_stats on completers, rank by dist_to_targets on `calib`.

# Cohorts from the replica: K cohorts of 61 students, statistics of completers (h = 0)
sim_cohorts <- function(par, K = 200, seed = 1, pc = FALSE, n_students = 61) {
  g <- do.call(gen_effort, c(list(n = n_students * K, seed = seed), par))
  g$run <- rep(seq_len(K), each = n_students)
  as.data.frame(do.call(rbind, lapply(split(g, g$run), cohort_stats, pc = pc)))
}
# Calibration loss: squared standardised distance on the calibration targets only
calib_loss <- function(x, free, fixed, K = 200, seed = 1) {
  par <- fixed; par[free] <- as.list(x)
  if (any(unlist(par[c("sigma")]) < 0.2)) return(1e6)
  S <- sim_cohorts(par, K, seed)
  dist_to_targets(S, calib)
}
# Nelder-Mead with several random starts inside `lower`/`upper`
calibrate <- function(free, fixed, lower, upper, n_start = 8, K = 200, seed = 1) {
  set.seed(100)
  best <- NULL
  for (i in seq_len(n_start)) {
    x0 <- runif(length(free), lower, upper)
    r <- optim(x0, calib_loss, free = free, fixed = fixed, K = K, seed = seed,
               method = "Nelder-Mead", control = list(maxit = 300, reltol = 1e-6))
    if (is.null(best) || r$value < best$value) best <- r
  }
  par <- fixed; par[free] <- as.list(round(best$par, 2))
  list(par = par, loss = best$value)
}
# Fixed parts (presets): help-group parameters are left at the values of the scenarios.
# trait : calibrate(c("lambda","sigma","mu2","mu3"), list(gamma2=0,gamma3=0,help_shift=0.5,help_carry=0,help_link=1), ...)
# switch: calibrate(c("gamma2","gamma3","sigma","mu2","mu3"), list(lambda=0,help_shift=1.1,help_carry=0.8,help_link=0), ...)
# null  : calibrate(c("sigma","mu2","mu3"), list(lambda=0,gamma2=0,gamma3=0,help_shift=0.5,help_carry=0,help_link=0), ...)

## ---- Block 5. Dynamic experiment (TL = 150): scalar outcomes ----------------
dyn_summary <- function(raw, by, metrics) {
  key <- do.call(paste, c(lapply(raw[by], as.character), sep = " | "))
  rows <- lapply(split(raw, key), function(d) {
    r <- d[1, by, drop = FALSE]
    for (m in metrics) {
      x <- as.numeric(d[[m]])
      r[[m]] <- mean(x); r[[paste0(m, "_se")]] <- sd(x) / sqrt(length(x))
    }
    r$n_runs <- nrow(d); r
  })
  do.call(rbind, rows)
}
# Student-level effect of effort on skill gain (completers and help group together):
effort_skill <- function(students) {
  students$gain <- students$skill - students$skill0
  summary(lm(gain ~ e1 + e2 + e3 + h, data = students))$coefficients
}

## ---- Example (uncomment) ------------------------------------------------------
# raw <- read_bs("rq6_E2_confirm.csv")
# stu <- parse_students(raw)
# S   <- run_stats(stu)                         # one row per run
# tab <- ppc(S, targets); print(tab); sufficient(tab)
# summary(S$pcor)                               # discriminating statistic
