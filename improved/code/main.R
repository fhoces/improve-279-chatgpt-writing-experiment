# Translation to R of the authors' "4 - main text figures.do" (OSF project xd7qw), lines 120 to 176 for the outcome
# time and the linear and convex arms, lines 299 and 300 (interval), 237 to 240 (plotted means), 524 to 538 (means of
# the second task), and the time and marketer rows of the balance table (lines 733 to 738 and 787 to 798).
# Usage: Rscript main.R <person-level folder of clean.R> <output folder>
suppressPackageStartupMessages({library(sandwich)})
arg <- commandArgs(trailingOnly = TRUE); stopifnot(length(arg) == 2); out <- arg[2]
d <- read.csv(file.path(arg[1], "analysis_clean_time.csv"), na.strings = "NA", colClasses = c(prolific_pid = "character"))
con <- file(file.path(out, "main_output.txt"), "w")
say <- function(...) { x <- sprintf(...); cat(x, "\n", sep = ""); writeLines(x, con) }
rd <- function(x, u) floor(x / u + 0.5) * u                     # Stata round(x,u)

say("Sample, all three arms: %d participants, control %d, treated %d, blank treatment %d", nrow(d),
    sum(d$treatment %in% 0), sum(d$treatment %in% 1), sum(is.na(d$treatment)))
for (t in 0:1) { x <- d$time1[d$treatment %in% t]; x <- x[!is.na(x)]
  say("Table 1, time on task 1, %s: N %d, mean %.4f, SD %.4f", c("control", "treated")[t + 1], length(x), mean(x), sd(x)) }
for (t in 0:1) say("Table 1, share of marketers, %s: %.4f", c("control", "treated")[t + 1], mean(d$occupation[d$treatment %in% t] == "marketer"))
say("Arms: %s", paste(names(table(d$incentive_arm)), table(d$incentive_arm), collapse = ", "))

lc <- d[d$incentive_arm != "exact", ]                           # line 123
say("Linear and convex arms: %d participants", nrow(lc))
r <- lc; r$time_diff <- r$time2 - r$time1                       # line 148
r$occupation[r$occupation == ""] <- NA; r$incentive_arm[r$incentive_arm == ""] <- NA   # egen group(): blank is missing
r <- r[complete.cases(r[c("time_diff", "treatment", "occupation", "a_first", "incentive_arm")]), ]
f <- lm(time_diff ~ treatment + factor(occupation) * factor(a_first) + factor(incentive_arm), data = r)  # line 150
X <- model.matrix(f); stopifnot(!anyNA(coef(f)))
e <- resid(f); n <- nrow(X); k <- ncol(X); B <- solve(crossprod(X))
se <- sqrt((n / (n - k) * B %*% crossprod(X * e) %*% B)["treatment", "treatment"])     # HC1, written out
stopifnot(all.equal(se, sqrt(vcovHC(f, type = "HC1")["treatment", "treatment"])))
b <- unname(coef(f)["treatment"])
s <- sd(lc$time1, na.rm = TRUE); m1 <- mean(lc$time1, na.rm = TRUE)                    # line 166
b3 <- rd(b, .001); se3 <- rd(se, .001); bs <- rd(b3 / s, .01); ses <- rd(se3 / s, .01) # lines 155, 156, 171, 172
say("Regression: N %d, coefficients %d", n, k)
say("Treatment coefficient, minutes: %.6f (printed %.3f)", b, b3)
say("Robust standard error, minutes: %.6f (printed %.3f)", se, se3)
say("p-value (line 160): %.3g", 2 * pt(abs(b / se), n - k, lower.tail = FALSE))
say("Time on task 1, linear and convex arms: N %d, mean %.4f, SD %.6f", sum(!is.na(lc$time1)), m1, s)
say("Working paper number, missed: treatment effect in SDs: %.6f (printed %.2f)", b3 / s, bs)
say("Standard error in SDs: %.6f (printed %.2f)", se3 / s, ses)
say("95%% interval as the script prints it: [%.2f, %.2f]", rd(bs + 1.96 * ses, .01), rd(bs - 1.96 * ses, .01))
for (v in c("time1", "time2")) for (t in 0:1) { x <- lc[[v]][lc$treatment %in% t]
  say("Plotted mean, %s, %s: %.4f (N %d), rounded %d", v, c("control", "treated")[t + 1], mean(x, na.rm = TRUE), sum(!is.na(x)), as.integer(rd(mean(x, na.rm = TRUE), 1))) }
u <- function(t) mean(lc$time2[lc$treatment %in% t], na.rm = TRUE)
say("Raw difference on task 2: %.4f minutes, %.2f percent of the control mean", u(1) - u(0), 100 * (u(1) / u(0) - 1))
say("MAIN, decides (Science abstract, 40 percent): regression coefficient over the control mean of task 2: %.2f percent", 100 * b / u(0))
close(con)

# ---- each printed number against ours. WP = working paper of 10 March 2023; SM = supplement of the Science article ----
gm <- function(v, t, D) mean(D[[v]][D$treatment %in% t], na.rm = TRUE)
gn <- function(v, t, D) sum(!is.na(D[[v]][D$treatment %in% t])); gs <- function(v, t, D) sd(D[[v]][D$treatment %in% t], na.rm = TRUE)
tab <- list(); add <- function(item, source, printed, got, digits, decides = "no") {
  g <- rd(got, 10^-digits); tab[[length(tab) + 1]] <<- data.frame(item, source, printed, got = sprintf("%.4f", got),
    rounded = formatC(g, format = "f", digits = digits), result = if (abs(g - printed) < 1e-9) "equal" else "differs", decides) }
add("fall in time on task 2, percent (coefficient over the control mean)", "Science abstract, 'decreased by 40%', Crossref record of doi 10.1126/science.adh2586", 40, -100 * b / u(0), 0, "yes")
add("participants", "Science abstract", 453, nrow(d), 0)
add("treatment effect on time, SDs", "WP Figure 1(a), page 5", -0.83, b3 / s, 2, "no, missed; band -0.80 to -0.86 (the rule written before the work)")
add("interval, first number", "WP Figure 1(a), page 5", -0.63, bs + 1.96 * ses, 2)
add("interval, second number", "WP Figure 1(a), page 5", -1.03, bs - 1.96 * ses, 2)
add("mean of task 2, control, minutes", "WP Figure 1(c), page 5", 27, gm("time2", 0, lc), 0)
add("mean of task 2, treated, minutes", "WP Figure 1(c), page 5", 17, gm("time2", 1, lc), 0)
add("drop in task 2 time, percent of control", "WP page 4", 37, -100 * (u(1) / u(0) - 1), 0)
add("participants", "WP abstract", 444, nrow(d), 0)
add("participants, control", "WP Table 1", 229, sum(d$treatment %in% 0), 0)
add("participants, treated", "WP Table 1", 215, sum(d$treatment %in% 1), 0)
for (t in 0:1) { g <- c("control", "treated")[t + 1]
  add(paste("task 1 time, N,", g), "WP Table 1", c(221, 209)[t + 1], gn("time1", t, d), 0)
  add(paste("task 1 time, mean,", g), "WP Table 1", c(26.22, 26.59)[t + 1], gm("time1", t, d), 2)
  add(paste("task 1 time, SD,", g), "WP Table 1", c(13.20, 15.43)[t + 1], gs("time1", t, d), 2) }
add("treatment effect on time, minutes", "SM Table S.1, column 1, page 107", -10.842, b, 3)
add("robust standard error, minutes", "SM Table S.1, column 1, page 107", 1.382, se, 3)
add("observations in the regression", "SM Table S.1, column 1, page 107", 346, n, 0)
add("participants", "SM page 83, the counts 363 + 83 + 6 + 1", 453, nrow(d), 0)
add("participants, exact-time arm", "SM note of Figure S.12, page 98", 94, sum(d$incentive_arm == "exact"), 0)
add("mean of task 1, linear and convex arms, minutes", "SM Figure S.7, page 93", 29, m1, 0)
tab <- do.call(rbind, tab); write.table(tab, file.path(out, "checks.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
print(tab, right = FALSE)
