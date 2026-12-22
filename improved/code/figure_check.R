# The time effect with no controls as "5 - appendix figures.do" computes it for the figure "Robustness of Main Results to
# Selective Attrition" (lines 509 to 536, 562, 578 to 583, 618 to 621), against the point drawn in the supplement of the
# Science article (Figure S.15), read by read_figure.py. It tests the standard deviation behind the main number.
# In this script treatment and arm come from each person's first survey row in the full file, finished or not; the
# minutes come from the cleaned sample.
# Usage: Rscript figure_check.R <package folder> <person-level folder> <output folder>
suppressPackageStartupMessages(library(sandwich))
arg <- commandArgs(trailingOnly = TRUE); stopifnot(length(arg) == 3)
a <- read.csv(file.path(arg[1], "raw", "fullsurvey.csv"), colClasses = "character", na.strings = character(0),
              fileEncoding = "latin1", check.names = FALSE)[c("prolific_pid", "startdate", "treatment", "incentive_arm")]
a <- a[order(a$prolific_pid, a$startdate, method = "radix"), ]; a <- a[!duplicated(a$prolific_pid), ]
d <- read.csv(file.path(arg[2], "analysis_clean_time.csv"), colClasses = c(prolific_pid = "character"))
m <- match(d$prolific_pid, a$prolific_pid)
d$treatment_first <- suppressWarnings(as.numeric(a$treatment[m])); d$arm_first <- a$incentive_arm[m]
one <- function(d, label) {
  f <- lm(I(time2 - time1) ~ treatment, d); se <- sqrt(vcovHC(f, type = "HC1")["treatment", "treatment"])
  s <- sd(d$time1, na.rm = TRUE); b <- coef(f)[["treatment"]]
  data.frame(sample = label, N = nobs(f), minutes = b, se = se, sd_task1 = s, effect_sd = b / s,
             bar_low = (b - 1.96 * se) / s, bar_high = (b + 1.96 * se) / s)
}
fig <- d; fig$treatment <- d$treatment_first; fig <- fig[fig$arm_first != "exact", ]
r <- rbind(one(fig, "as the figure's script builds it"), one(d[d$incentive_arm != "exact", ], "sample of the main regression"))
r$treatment_or_arm_differs <- c(sum(!mapply(identical, as.numeric(d$treatment), d$treatment_first) | d$arm_first != d$incentive_arm), 0)
r[-1] <- lapply(r[-1], round, 4); print(r)
write.table(r, file.path(arg[3], "figure_check.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
