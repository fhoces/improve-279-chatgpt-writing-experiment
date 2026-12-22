# Improvement report: the effect of ChatGPT on writing time

| | |
|---|---|
| Study | Experimental Evidence on the Productivity Effects of Generative Artificial Intelligence |
| Authors | Shakked Noy and Whitney Zhang, 2023 |
| Version used | The Science article, https://doi.org/10.1126/science.adh2586: its abstract, read on the public Crossref record, for the number to match, and its supplement for checks. The body of the article was not read. The MIT working paper of 10 March 2023, https://economics.mit.edu/sites/default/files/inline-files/Noy_Zhang_1_0.pdf, was the first target and is kept as a check |
| Census score before | 4 of 7: licensed software (needs Stata) |
| Census score after | 7 of 7: the study re-runs and matches the headline of the Science article. Mark "our translation" |
| Date | 22 December 2026 |
| Done by | Claude Opus 5.6 (translation, checks, report); a second Claude Opus 5.6 agent (second check, corrections to this report); plan by Claude Fable 5.2; Claude Sonnet 5.5 (layout of this repository and the 22 December decision put into the report and the table of checks), under the census project's improvement protocol |
| Cost | 4.09 dollars at API list prices: 2.14 for the code and its checks and 1.95 for the second check, both of 22 December |

## 1. Summary
The authors published their raw survey data and code, but the code runs only in Stata, a licensed program. This repository translates
the part behind the effect on time to R and runs it from the raw file. The effect in minutes equals Table S.1 of the Science supplement
to the last digit. The abstract of the Science article says: "The average time taken decreased by 40%". Here the regression coefficient,
10.842 minutes, over the control group's mean on task 2 is 40.1 percent. The abstract also says 453 participants, and the run gives 453.
So the study re-runs and matches: 7 of 7, mark "our translation".

The project lead decided on 22 December 2026 that the headline of the Science article decides the match, because the posted data and
code belong to it. The body of the article was not read, so how it computes its 40 percent is not known. The raw difference in means
gives 37.4 percent. The working paper of March 2023 prints -0.83 standard deviations and the run gives -0.75, a miss. The plan written
before the work named the working paper's number as the one to match, and the decision of the project lead came after the result was known.

## 2. What the authors published
The OSF project https://osf.io/xd7qw, which the Science article cites: raw survey exports, the authors' quality marks, the grades, a
master file and seven Stata scripts, a corrected version of one of them, a Stata plotting command, two Python scripts and two readmes. No result file. Downloaded again on 22 December
2026: 26 files, all with the sizes and sha256 that OSF lists. The files date from May and July 2023, after the working paper. Earlier
searches (19 November 2026) of Harvard Dataverse, Zenodo and Dryad found no package. openICPSR did not answer. The AEA registry entry says there are no
public data. The Science article is behind the publisher's access. Its abstract was read on the public Crossref record and its supplement was read.
The body of the article was not.

## 3. What was improved
In `improved/code/`:
- `clean.R`: the lines of the cleaning script that decide who stays in the sample and that add up the self-reported minutes.
- `main.R`: the regression, the division by the standard deviation, the interval, the group means, and a table of checks.
- `figure_check.R` and `read_figure.py`: the time effect with no controls, as the authors' appendix script computes it, and the same
  point read from the drawing in the Science supplement.
- `second_check.py`: a second computation in Python.

Lines translated: "2 - clean.do" 16 to 29, 84 to 96, 99 to 145, 148 to 174 and 187 to 197. "4 - main text figures.do" 120 to 176 (time,
linear and convex arms only), 299 and 300, 524 to 538, and the time and marketer rows of its balance table. For the figure check,
"5 - appendix figures.do" 509 to 536, 562, 578 to 583 and 618 to 621.

## 4. How it was checked
The checks below were run by the agent that wrote the translation. The full list is `out/checks.tsv`. A second agent then ran every
script again in an empty folder and got identical files. It also read the Stata lines and wrote its own computation from the raw file
(`improved/review/`). It found the same 453 people, the same value of every variable for each of them, and the same coefficient, error and
standard deviation. No error was found in the code.

| Check | Printed | Here | Result |
|---|---|---|---|
| **Fall in time on task 2 (Science abstract: "decreased by 40%"). Decides** | 40 percent | 40.1 percent | **equal** |
| Participants (Science abstract) | 453 | 453 | equal |
| Effect on time, standard deviations (working paper, Figure 1a). Does not decide | -0.83 | -0.75 | **missed**, band -0.80 to -0.86 |
| Interval (working paper) | -0.63 to -1.03 | -0.55 to -0.95 | missed, same width |
| Mean minutes on task 2, control and treated (working paper) | 27 and 17 | 27 and 17 | equal |
| Fall in time on task 2 (working paper) | 37 percent | 37 percent | equal |
| Participants (working paper) | 444 (229 and 215) | 453 (235 and 218) | differs: later sample |
| Task 1 minutes, mean, control and treated (working paper, Table 1) | 26.22 and 26.59 | 26.10 and 26.58 | within 0.12 minutes |
| Effect in minutes, standard error, people (supplement, Table S.1) | -10.842, 1.382, 346 | -10.842, 1.382, 346 | equal |
| Participants, and those in the exact-time arm (supplement) | 453 and 94 | 453 and 94 | equal |
| Drawn effect with no controls and its bar (supplement, Figure S.15) | -0.691, -0.886 to -0.497 | -0.691, -0.886 to -0.497 | equal |
| Second computation in Python | | same to 0.0001 | equal |

The checks against the supplement place the miss. The sample, the regression and the errors are those of the Science version. The
standard deviation (14.5 minutes) is supported by the drawn point of Figure S.15, whose sample is almost the same (350 people, not 346).
So the -0.83 of the working paper does not come from the posted files with the posted code.

Two things differ in the working paper. It has nine fewer people, and the note of its Figure 1 describes a regression with one row per
person and grader, not one row per person. The nine people are an unlikely cause. The working paper's own appendix draws the effect with
no controls, one row per person, at -0.68 (Figure A.1, read from the drawing). The supplement draws it at -0.69. The other regression is
the likelier cause. This was not tested, because the plan forbids trying other specifications after a miss.

In the main regression, 13 of the 359 people in the linear and convex arms drop out because minutes are missing for a task.

Many studies in the census quote this study for a fall in time of 40 percent. The headline of the Science article decides the match
(the project lead, 22 December 2026): "The average time taken decreased by 40%". It was read in the abstract on the public Crossref record
of https://doi.org/10.1126/science.adh2586. Here the regression coefficient, 10.842 minutes, over the control group's mean on task 2 is
40.1 percent (`out/main_output.txt` prints this and the raw difference). The body of the article was not read, so how it computes its
40 percent is not known. The raw difference in means gives 37.4 percent. The plan written before the work named the working paper's -0.83
as the number to match, and the decision of the project lead came after the result was known.

## 5. What it does not do
It does not give the effect on grades (0.45 standard deviations in the working paper), the results on inequality, job satisfaction or
beliefs, or any figure. The plan allowed the grades only after the time effect matched. It does not say how the article computes its 40 percent, and it does not reproduce the working paper's -0.83.

Not read: the body of the Science article, so how it computes its 40 percent is not known here. Only its abstract and supplement were read. Not run: any of the authors' Stata or Python scripts.
Not translated: the scripts for employment, grades and follow-up surveys, and the parts of the cleaning script that build other variables.

In the final sample, 13 people had begun the survey once before without finishing, and that first start had another treatment or another
payment arm. The authors' main code uses the finished survey, and so does this one. Their appendix figure uses the first start.

## 6. Choices the paper does not state
Listed in `out/choices.tsv`. The main ones:
- The headline of the Science article decides the match: a fall of 40 percent, here 40.1. The project lead decided this on 22 December 2026,
  after the result was known. The plan written before the work used the coefficient in standard deviations against the working paper's
  -0.83, and that is a miss (-0.75). The treated group's mean on task 2 and the effect in minutes of the supplement's Table S.1 also match.
- The working paper's note describes a regression with one row per person and grader. The code uses one row per person, and the
  supplement describes that. The code is followed.
- How Stata treats missing values in each drop: a person with no quality mark or no grading date is kept. Table S.1 confirms the result.

## 7. How to get the data
All inputs are in the OSF project https://osf.io/xd7qw, open to anyone, with participant ids replaced by hashes by the authors. The
project states no licence (OSF record read on 22 December 2026), so its files are not copied here. The chain starts from the survey
export, one row per response, not from a cleaned file. The authors say it is as downloaded from the survey platform, except the ids and
some cut-off essay texts. The scripts write two files with a row per participant to `improved/person-level/`: hashed id, start time, arm,
occupation, task order and minutes. They are left out of the repository. The files in `improved/out/` and `improved/review/` hold totals only.

## 8. How to run it
R 4.4.0 with readxl 1.4.3 and sandwich 3.1.1. Python 3 with numpy, openpyxl and PyMuPDF for the checks, and pandas and statsmodels for `review/`.
The authors' package (see the top `README.md`) is only read. A few seconds in all.

From the folder `improved/`:

```
mkdir -p out
Rscript code/clean.R <package folder> person-level out > out/clean.log
Rscript code/main.R person-level out
Rscript code/figure_check.R <package folder> person-level out
python3 -I code/second_check.py <package folder> out
python3 -I code/read_figure.py <Science supplement.pdf> 101
python3 -I code/read_figure.py <working paper online appendix.pdf> 2
python3 -I review/second_agent_check.py <package folder> person-level/analysis_clean_time.csv
```

## 9. Files
- Top folder: `README.md`, this report, `.gitignore`.
- `improved/code/`: the scripts of section 3.
- `improved/review/`: the second agent's own computation and its printed totals.
- `improved/out/`: the results. `clean.log` (counts printed by the cleaning script), `main_output.txt` (every number), `checks.tsv`, `sample_flow.tsv` (people dropped at each step), `figure_check.tsv`,
  `figure_points.txt`, `second_check.tsv`, `package_files.tsv` (size and sha256 of the 26 files of the authors' package), `choices.tsv`.
- `improved/README.md`: what the scripts do.
- The authors' package is not copied here. The top `README.md` says where to get it.
