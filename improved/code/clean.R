# Translation to R of the authors' "2 - clean.do" (OSF project xd7qw), only the lines that decide which
# participants stay and what the two time variables are: lines 16 to 29, 84 to 96, 99 to 145, 148 to 174, 187 to 197.
# Usage: Rscript clean.R <package folder> <person-level folder> <output folder>
# The package folder is only read. The two files with one row per person go to the person-level folder, which is
# never published. The output folder gets counts only.

suppressPackageStartupMessages(library(readxl))
arg <- commandArgs(trailingOnly = TRUE)
stopifnot(length(arg) == 3)
raw <- file.path(arg[1], "raw"); do_file <- file.path(arg[1], "code", "2 - clean.do"); priv <- arg[2]; out <- arg[3]
for (f in c(priv, out)) dir.create(f, showWarnings = FALSE, recursive = TRUE)

flow <- data.frame(step = character(), rows = integer(), dropped = integer())
note <- function(step, d) {
  before <- if (nrow(flow)) tail(flow$rows, 1) else nrow(d)
  flow[nrow(flow) + 1, ] <<- list(step, nrow(d), before - nrow(d))
  cat(sprintf("%-68s %5d (dropped %d)\n", step, nrow(d), before - nrow(d)))
}
check <- function(what, got, want) {
  ok <- isTRUE(all.equal(got, want)); cat(sprintf("CHECK %-60s got %s, expected %s: %s\n", what,
    paste(got, collapse = "/"), paste(want, collapse = "/"), if (ok) "ok" else "DIFFERS"))
}
# Stata: the day of date(s, "YMD###") for text of the form YYYY-MM-DD HH:MM:SS; missing for any other form
day <- function(s) {
  good <- grepl("^\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}(:\\d{2})?$", s)
  as.Date(ifelse(good, substr(s, 1, 10), NA))
}

# ---- lines 16 and 18: read, every column as text, then the numbers -------------------------------------------
d <- read.csv(file.path(raw, "fullsurvey.csv"), colClasses = "character", na.strings = character(0),
              fileEncoding = "latin1", check.names = FALSE)
names(d) <- tolower(names(d))                                   # insheet makes names lower case
stopifnot(nrow(d) == 786, ncol(d) == 668)
time_cols <- paste0("time", rep(1:2, each = 4), "_", 4:7)
num <- c("finished", "consent", "consent_exact", "treatment", "a_first", time_cols)
d <- d[c("prolific_pid", "startdate", "incentive_arm", "occupation", num)]
for (v in num) { blank <- d[[v]] == ""; x <- suppressWarnings(as.numeric(d[[v]])); stopifnot(!anyNA(x[!blank])); d[[v]] <- x }
note("rows in the raw survey file", d)
check("finished 1 / 0", as.vector(table(d$finished)[c("1", "0")]), c(539L, 247L))
check("consent 2 / consent_exact 2", c(sum(d$consent %in% 2), sum(d$consent_exact %in% 2)), c(16L, 3L))

# ---- lines 28 and 29: a missing consent is not 2, so it stays -------------------------------------------------
d <- d[!(d$finished %in% 0), ];                              note("line 28: finished == 0 dropped", d)
d <- d[!(d$consent %in% 2 | d$consent_exact %in% 2), ];      note("line 29: no consent dropped", d)
write.csv(data.frame(grader_id = d$prolific_pid, task_date = d$startdate, datetasked = day(d$startdate)),
          file.path(priv, "datetasked.csv"), row.names = FALSE)  # lines 36 to 43

# ---- lines 84 to 89: the ids typed in the authors' script, read from the script itself ------------------------
s <- readLines(textConnection(gsub("\r\n|\r", "\n", rawToChar(readBin(do_file, "raw", file.size(do_file))))), warn = FALSE)
typed <- grep("plagiarism = prolific_pid|gen empty = prolific_pid|gen gradedfirst = prolific_pid|replace multiplesurveys = 1", s, value = TRUE)
ids <- unlist(regmatches(typed, gregexpr("[0-9a-f]{64}", typed)))
stopifnot(length(typed) == 4, length(ids) == 6)

# ---- lines 92 to 96: first survey of each person, then the six ids --------------------------------------------
stopifnot(!anyDuplicated(d[c("prolific_pid", "startdate")]))   # so the order below is unique
d <- d[order(d$prolific_pid, d$startdate, method = "radix"), ]
d <- d[!duplicated(d$prolific_pid), ];                       note("line 94: later surveys of the same person dropped", d)
d <- d[!(d$prolific_pid %in% ids), ];                        note("line 96: six ids typed by the authors dropped", d)

# ---- lines 99 to 145: the authors' quality marks --------------------------------------------------------------
marks <- function(file, want) {
  g <- as.data.frame(suppressMessages(read_excel(file.path(raw, file), sheet = "Sheet1", col_types = "text")))
  q <- as.numeric(g$qcheck)
  tab <- table(q); check(paste(file, "marks", paste(names(want), collapse = "/")), as.integer(tab[names(want)]), unname(want))
  q[q %in% 3] <- 1
  id <- ifelse(is.na(g$prolific_pid), "", g$prolific_pid)
  f <- function(fun) tapply(q, id, function(x) if (all(is.na(x))) NA else fun(x, na.rm = TRUE))
  lo <- f(min); hi <- f(max)
  r <- data.frame(prolific_pid = names(lo), minq = as.numeric(lo), maxq = as.numeric(hi))
  cat("  distinct ids in", file, ":", nrow(r), "\n")
  r[!(r$prolific_pid %in% c("", "1", "2", "3", "4")), ]
}
q1 <- marks("grading.xlsx", c("1" = 614L, "0" = 56L, "2" = 18L))
q2 <- marks("grading_retry.xlsx", c("1" = 306L, "3" = 42L, "2" = 17L, "0" = 11L))
both <- merge(q1, q2, by = "prolific_pid")
cat("  ids in both files:", nrow(both), "; marks agree:", all(both$minq.x == both$minq.y & both$maxq.x == both$maxq.y), "\n")
q <- rbind(q1, q2); q <- q[!duplicated(q$prolific_pid), ]
m <- match(d$prolific_pid, q$prolific_pid); lo <- q$minq[m]; hi <- q$maxq[m]
# Stata: "maxqcheck>1 & maxqcheck!=." needs a value; "minqcheck<1" is false for a missing value (missing is large)
bad <- (!is.na(hi) & hi > 1) | (!is.na(lo) & lo < 1)
cat("  survey rows with no quality mark (kept):", sum(is.na(m)), "\n")
d <- d[!bad, ];                                              note("line 145: failed the quality check dropped", d)

# ---- lines 148 to 174: people who graded before they did the tasks --------------------------------------------
g <- read.csv(file.path(raw, "grading_long_complete.csv"), colClasses = "character", na.strings = character(0),
              fileEncoding = "latin1", check.names = FALSE)
names(g) <- tolower(names(g))
check("rows in grading_long_complete.csv", nrow(g), 4092L)
gd <- day(g$startdate); cat("  grading dates not read:", sum(is.na(gd)), "; survey dates not read:", sum(is.na(day(d$startdate))), "\n")
o <- order(g$grader_id, gd, method = "radix"); first <- !duplicated(g$grader_id[o])
graded <- gd[o][first][match(d$prolific_pid, g$grader_id[o][first])]; tasked <- day(d$startdate)
d <- d[!(!is.na(graded) & !is.na(tasked) & tasked > graded), ]; note("line 174: graded on an earlier day dropped", d)

# ---- lines 187 to 197: self-reported minutes, missing when any part is missing --------------------------------
for (n in 1:2) d[[paste0("time", n)]] <- rowSums(d[paste0("time", n, "_", 4:7)])

write.csv(d[c("prolific_pid", "treatment", "incentive_arm", "occupation", "a_first", "time1", "time2")],
          file.path(priv, "analysis_clean_time.csv"), row.names = FALSE)
write.table(flow, file.path(out, "sample_flow.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
cat("final sample by treatment (blank last):", table(factor(d$treatment, c(0, 1)), useNA = "always"), "\n")
