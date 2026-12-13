# STiMUS / STiMUS-HAI / MUTUS / MUTUS-HAI

Data, extraction/analysis scripts, and NetLogo agent-based models supporting:

> Patarakin ED (2026) Building objects-to-think-with in mixed human-AI teams:
> a stigmergic–mutualistic framework for collaboration on shared digital artifacts.
> Front. Educ. 11:1904146. doi: [10.3389/feduc.2026.1904146](https://doi.org/10.3389/feduc.2026.1904146)

This repository accompanies the paper's Data and Code Availability statement and
is intended to make the empirical extraction pipeline, the resulting datasets,
the analysis script, and both agent-based models (human-only and human-AI)
independently reproducible. It is also the deposit basis for the corresponding
[CoMSES Network](https://www.comses.net/) model library entries.

The repository also hosts two related theoretical models that are not calibrated
against the Scratch wiki datasets and are not part of the paper above:

- **MUTUS**, a model of mutualistic networks in two worlds: a meadow and a course wiki.
- **MUTUS-HAI**, a version of MUTUS restricted to the course wiki, with AI participants
  and student requests to an AI assistant, used to test which rule of learner effort
  can reproduce effort profiles observed in a study of 61 students.

## Repository structure

```
STiMUS/
├── data/                     Anonymized MediaWiki-API revision-history datasets,
│                             one CSV per Scratch wiki language community
│                             (en, fr, de, ru, ja, id). Identical schema across
│                             all six files -- see data/README.md.
│
├── scripts/
│   ├── collect_wiki_data.R   Collects revision-history data from a Scratch wiki's
│   │                         MediaWiki Action API (action=query&list=allrevisions)
│   │                         and writes it to the common wiki_df_events_<lang>.csv
│   │                         schema used throughout this repository.
│   └── analyze_esr.R         Reads any number of wiki_df_events_<lang>.csv files
│                             and computes, per language community: Edit Succession
│                             Ratio (ESR-all and human-only ESR-HH), the bot-driven
│                             ESR inflation, and basic descriptives. Base R only,
│                             no external package dependencies. Produces
│                             scratch_wikis_esr_summary.csv, which is the source
│                             table for the paper's Table 1.
│
├── models/
│   ├── STiMUS_v2.1/          Human-only stigmergic-mutualistic ABM (NetLogo).
│   │                         ODD protocol + CoMSES deposit notes + STiMUS_v2.1.nlogox
│   ├── STiMUS-HAI_v3.1/      Human-AI extension: STiMUS-HAI_v3.1.nlogox
│   │                         (ai-agents), ai-share / judgment-share sliders,
│   │                         ai-trust mechanic. CoMSES deposit notes.
│   ├── MUTUS_v1/             Mutualistic-network ABM: meadow and course wiki.
│   │   ├── MUTUS_v1.0.nlogox
│   │   ├── MUTUS_v1.0.html
│   │   ├── MUTUS_analysis.R
│   │   ├── COMSES_deposit.md
│   │   └── Mutus_ODD_v1.pdf
│   └── MUTUS_HAI_v1/         Course-wiki ABM with AI participants and student
│       │                     requests to an AI assistant (MUTUS-HAI v1.0).
│       ├── MUTUS_HAI_v1.0.nlogox
│       ├── MUTUS_HAI_v1.0.html
│       ├── MUTUS_HAI_ODD_v1.0.pdf
│       ├── MUTUS_HAI_E2_E3_protocol.md
│       ├── MUTUS_HAI_analysis.R
│       ├── COMSES_deposit.md
│       └── README.md
│
└── README.md                 This file.
```

The listing of `MUTUS_v1/` and `MUTUS_HAI_v1/` follows the intended content of each
folder; each folder's own `README.md` or `COMSES_deposit.md` is authoritative.

## Reproducing the paper's empirical results 

1. Collect (or re-collect) revision-history data for each Scratch wiki language
   community with `scripts/collect_wiki_data.R`, or use the datasets already
   provided in `data/`.
2. Run the analysis script:

   ```bash
   Rscript scripts/analyze_esr.R --input_dir data --out_dir output
   ```

3. The resulting `output/scratch_wikis_esr_summary.csv` reproduces the per-language
   ESR-all / ESR-HH values reported in Table 1 of the paper.

No packages beyond base R are required for `analyze_esr.R`. `collect_wiki_data.R`
requires `httr`/`jsonlite` (or equivalent) to query the MediaWiki API — see the
header comment in that script for exact dependencies.

## Data provenance and ethics

All datasets in `data/` are public-facing MediaWiki edit histories of publicly
editable, publicly documented Scratch wiki communities, collected through each
site's public MediaWiki Action API under its published terms of use. Contributor
identifiers are the pseudonymous usernames MediaWiki itself displays in public
revision histories; no additional identifying information was collected, and no
attempt was made to link usernames to real-world identities. See the ethics
statement of the paper for details.

An earlier version of the underlying project also drew on a Semantic MediaWiki
installation containing identifiable student/instructor course logs
(`digida.mgpu.ru`) and on Scratch project/studio metadata via the Scratch API.
Both sources have been intentionally excluded from this repository and from the
paper's empirical base; this repository contains **only** MediaWiki-API-collected
Scratch wiki revision histories.

MUTUS and MUTUS-HAI are simulation models. They contain no personal data: the
effort profiles used as calibration targets in MUTUS-HAI are aggregate frequencies
(counts of students by category), which are coded into the analysis script.

## Models

### STiMUS and STiMUS-HAI

Both `STiMUS_v2.1` (human-only) and `STiMUS-HAI_v3.1` (human-AI extension) are
implemented in NetLogo and documented following the Grimm et al. ODD protocol.
See each model's `COMSES_deposit.md` for parameters, experiments, and version
history. `STiMUS-HAI_v3.1` is backward-compatible with `STiMUS_v2.1`: setting
`ai-share = 0` reproduces the human-only model's behavior.

### MUTUS

`MUTUS_v1` contains MUTUS v1.0, a NetLogo 7 model with six embedded BehaviorSpace
experiments. Its mechanism ladder (M0–M5a) comprises neutral activity, trait
matching, mutualistic feedback, adaptive foraging, learning, and resource renewal.
Open `models/MUTUS_v1/MUTUS_v1.0.nlogox` in NetLogo, choose the world and switches,
then press `setup` and `go`. The ODD protocol and CoMSES deposit notes accompany
the model, together with an R script for the analysis of its experiments.
CoMSES: https://doi.org/10.25937/0k5b-0p21

### MUTUS-HAI

`MUTUS_HAI_v1` contains MUTUS-HAI v1.0, a NetLogo 7 model of a student group working
with a course wiki. Help from human-written texts, AI-written texts and an AI tutor
lowers the effective difficulty of articles, and every visit is classified by the
source of its success (independent, human-assisted, AI-assisted). In the request
scenarios each student holds one writing session with an AI assistant. The model
is a version of MUTUS v1.0: the wiki world and its ZPD mechanism are kept, the meadow
world is removed, and AI participants and student requests are added.

Open `models/MUTUS_HAI_v1/MUTUS_HAI_v1.0.nlogox` in NetLogo 7.0 or later (no
extensions are required), choose a `scenario`, then press `setup` and `go`. The
interface has one chooser (`scenario`) and four sliders (`num-students`, `num-ai`,
`ai-withdraw-tick`, `help-first-share`); all other parameters are set in the code.
No external files are read, so the model can also be run as a NetLogo Web version.

The folder also contains the experiments reported in the accompanying manuscript
on learners' effort in the construction of a self-made zone of proximal development
with generative AI:

- E2 tests which rule of learner effort, a stable propensity (trait) or a dependence
  on the first request (switch), can reproduce the observed effort profiles. A rule
  is called sufficient when it can be reconciled with the data under calibration;
  this is a statement about sufficiency, not a confirmation of the mechanism.
- E3 follows the rules over one semester (150 ticks) and compares skill gain and the
  composition of visits with a no-AI control.

The BehaviorSpace settings, the R analysis (`MUTUS_HAI_analysis.R`, base R only) and
reference values for checking a reproduction are given in
`MUTUS_HAI_E2_E3_protocol.md`; the model description follows the ODD protocol
(`MUTUS_HAI_ODD_v1.0.md`), and `README.md` and `COMSES_deposit.md` in the folder give
the quick start and the deposit metadata.

## Citation

Paper:

Patarakin ED (2026) Building objects-to-think-with in mixed human-AI teams: a
stigmergic–mutualistic framework for collaboration on shared digital artifacts.
Front. Educ. 11:1904146. doi: [10.3389/feduc.2026.1904146](https://doi.org/10.3389/feduc.2026.1904146)

STiMUS-HAI:

Yevgeny Patarakin (2026, August 20). “STiMUS-HAI: A Stigmergic–Mutualistic Agent-Based Model of Human-AI Collaboration on Shared Digital Artefacts” (Version 1.1.0). CoMSES Computational Model Library. Retrieved from: https://doi.org/10.25937/6jh3-8x66

MUTUS:

Yevgeny Patarakin (2026). MUTUS (Version 1.0). CoMSES Computational Model Library. https://doi.org/10.25937/0k5b-0p21

MUTUS-HAI:

Cite the corresponding CoMSES deposit when available: [DOI to be assigned].
The paper above should not be treated as a publication reporting MUTUS or MUTUS-HAI results.

## License

Data: [CC-BY-4.0]
Code: [MIT]

For model-specific licensing, consult the corresponding `COMSES_deposit.md`;
the repository-level labels above do not replace an explicitly stated model license.
