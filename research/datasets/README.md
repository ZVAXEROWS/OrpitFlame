# Local PSI datasets — 13 November 2026

**Update:** SAME and SAME-R have been added. See [SAME_README.md](SAME_README.md) for both experimental tables and the original analyzed-data downloads. `manifest.json` now covers six studies; `same_file_catalog.csv` covers the additional asset files. The four-study counts and sizes below describe the original starter subset. The updated Colab notebook downloads all six small tables.

These are lossless UTF-8 analysis exports of NASA files already downloaded in this repository, not newly measured or scientifically cleaned data. Raw files remain in `../sources/`. No new network download was successful from the terminal on this date (DNS restrictions followed by certificate-chain errors); the official resource page and PSI were successfully reviewed in the browser.

| File | Source | Rows | Raw size | Use |
|---|---|---:|---:|---|
| flex.csv / flex.json | PSI-69 | 274 | 24,776 B | Droplet conditions and selected measured outcomes |
| bass.csv / bass.json | PSI-26 | 122 | 4,726 B | Test/sample index |
| bass_ii.csv / bass_ii.json | PSI-25 | 129 | 16,590 B | Conditions, instrument displays and gas readings |
| spice.csv / spice.json | PSI-107 | 469 | 31,205 B | Operating conditions; 34 duplicate-excess rows flagged |

Raw tables total **77,297 bytes**. Five existing source PDFs total **49,480,209 bytes**, so the starter data and supporting documents fit locally.

## Loading

```python
import pandas as pd
df = pd.read_csv('research/datasets/flex.csv', dtype=str, keep_default_na=False)
# Convert only reviewed fields; preserve source strings and approximate/censored values.
```

`record_id` is a source-row identifier, not an independent-experiment ID. `source_row` counts the CSV header as row 1. `duplicate_of_source_row` flags exact repeated source payloads, without deleting them. Column headers use normalized names; `manifest.json` maps every header back to its original and records hashes, bytes, DOI, missingness and duplicate counts. JSON measurement values remain strings by design.

Regenerate offline with `python research/tools/prepare_local_datasets.py`. The builder checks every exported cell against the original.

## Interpretation rules

- FLEX `burning_rate_mm` retains the source's misleading header: the report establishes **mm²/s**, not mm. Apply that unit in analyses. PSI test numbers do not always match report test numbers; use the existing crosswalk in `../evidence/`.
- Blank, dash, approximate (`~`), censored (`OR`, `>500`) and multi-value strings remain intact; never turn these into zero. BASS-II `OR` for CO means **>1000 ppm**. Fan display is voltage ×10, not velocity. Negative baseline CO readings remain unchanged.
- BASS is an index, not a spread-rate dataset. BASS-II and SPICE tables do not contain measured flame spread or smoke-point outcomes. Row counts are not independent experiment counts.
- Review `../DATA_AUDIT.md` before numeric comparisons. Only the existing 12-row FLEX sample has the cited visual numeric review; exporting 994 rows does not validate 994 experiments.

## Official resource review

The [official Resources tab](https://www.spaceappschallenge.org/2026/challenges/flame-in-freefall/?tab=resources) was read in the browser on 13 November. It links the [PSI combustion search](https://psi.nasa.gov/physci/repo/search?q=combustion), NASA Combustion Science, a ScienceCasts video, the Researcher's Guide, Apollo 1/13 and Mir fire histories, and three NASA Spinoff articles. PSI is explicitly identified as the data source; the other links provide context. The list does not identify a single ready-made combined dataset.

The search displayed 26 keyword matches, including some outside Combustion Science. This package covers four studies, not the entire repository.

## Large assets / Colab

[FLEX-2, PSI-68](https://psi.nasa.gov/physci/repo/data/investigations/PSI-68), DOI `10.60555/byp8-h018`, displayed **1.11 TB**, version 6, in the live browser. Its visible experimental table summarizes ranges and fuel types; those rows must not be presented as individual measured experiments. The full archive has not been downloaded.

Use `psi_starter_colab.ipynb` in Colab to fetch the four small tables independently of this checkout. It also provides a bounded downloader for individually selected large assets. Colab is prepared, not deployed or executed in a Google account. Select specific files in PSI first; a full terabyte archive is unsuitable for a normal Colab runtime. Keep original units, calibrations and test-to-file linkage with each selected asset.
