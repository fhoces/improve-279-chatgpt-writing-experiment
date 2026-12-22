# The time effect of Noy and Zhang (2023), in R: what the scripts do

The report is [../IMPROVEMENT-REPORT.md](../IMPROVEMENT-REPORT.md). The commands, the software and where to get the authors' package are in
the top [README.md](../README.md). Run the commands from this folder.

- `code/clean.R`: the lines of the authors' cleaning script `2 - clean.do` that decide who stays in the sample and that add up the
  self-reported minutes. Writes `out/clean.log`, `out/sample_flow.tsv` and two files with one row per participant to `person-level/`.
- `code/main.R`: the regression, the division by the standard deviation, the interval, the group means and the table of checks
  (`out/main_output.txt`, `out/checks.tsv`). The row that decides is the fall in time of 40 percent in the abstract of the Science article.
  The working paper's -0.83 is in the table, marked missed.
- `code/figure_check.R` and `code/read_figure.py`: the time effect with no controls, as the authors' appendix script computes it, and the
  same point read from the drawing in the supplement and in the working paper's online appendix.
- `code/second_check.py`: a second computation in Python (`out/second_check.tsv`).
- `review/`: the second agent's own computation and its printed totals.
- `out/`: the results, totals only. `choices.tsv` lists every choice the paper does not state.
- `person-level/`: made by `code/clean.R`, not in the repository.
