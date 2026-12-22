# Improvement of "Experimental Evidence on the Productivity Effects of Generative Artificial Intelligence" (Noy and Zhang, 2023)

Science 381, 187, 2023 (MIT working paper of 10 March 2023).

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy. The authors' code runs only in
Stata, a licensed program. This is a translation to R of the part behind the effect on time (Figure 1, panel a), run from the authors' raw
survey file, with checks. It is not the authors' code. Everything is in `improved/`. It holds none of the authors' materials and no
person-level file.

**Result.** The headline of the Science article is "The average time taken decreased by 40%". Here the regression coefficient, 10.842
minutes (standard error 1.382, 346 people, equal to Table S.1 of the supplement), over the control group's mean on task 2 is 40.1 percent. The
abstract's 453 participants are 453 here. The project lead decided on 22 December 2026 that this headline decides the match. In standard
deviations the result is -0.75, and the working paper prints -0.83, a miss. The body of the article was not read.

## Where to get the original materials

- **The Science article**: https://doi.org/10.1126/science.adh2586, behind the publisher's access. Its abstract is on the public Crossref
  record. Its supplement ("Supplementary Materials", Table S.1 on page 107, Figure S.15 on page 101) is on the article's page.
- **The working paper** (10 March 2023): https://economics.mit.edu/sites/default/files/inline-files/Noy_Zhang_1_0.pdf. Its online appendix
  is a separate PDF from the authors (Figure A.1 on page 2); the address was not recorded.
- **The authors' package** (raw survey exports, the grades, seven Stata scripts, two Python scripts, two readmes; 26 files): the public OSF
  project https://osf.io/xd7qw, which the article cites. One zip: https://files.osf.io/v1/resources/xd7qw/providers/osfstorage/?zip= . The
  project states no licence, so nothing of it is copied here. `improved/out/package_files.tsv` lists every file with its size and sha256 as
  OSF publishes them. The files used are in `raw/` (`fullsurvey.csv`, `grading.xlsx`, `grading_retry.xlsx`, `grading_long_complete.csv`)
  and `code/` (`2 - clean.do`, which `second_check.py` also reads, and the do-files that the scripts' headers name). The participant ids in the package are hashes made
  by the authors.

## Running

R 4.4.0 with readxl 1.4.3 and sandwich 3.1.1. Python 3 with numpy, openpyxl and PyMuPDF for the checks, and pandas and statsmodels for
`improved/review/`. Unzip the authors' package. The package folder is the one that holds `code/` and `raw/`. It is only read. From the
folder `improved/`:

    mkdir -p out
    Rscript code/clean.R <package folder> person-level out > out/clean.log
    Rscript code/main.R person-level out
    Rscript code/figure_check.R <package folder> person-level out
    python3 -I code/second_check.py <package folder> out
    python3 -I code/read_figure.py <Science supplement.pdf> 101
    python3 -I code/read_figure.py <working paper online appendix.pdf> 2

The commands take a few seconds. `person-level/` gets one row per participant with hashed ids. It is in `.gitignore` and never published.
The two `read_figure.py` runs print what `out/figure_points.txt` holds. The second agent's check:
`python3 -I review/second_agent_check.py <package folder> person-level/analysis_clean_time.csv`.
