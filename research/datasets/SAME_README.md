# SAME and SAME-R local data

Sources retrieved from NASA PSI on 13 November 2026:

- [SAME / PSI-102](https://psi.nasa.gov/physci/repo/data/investigations/PSI-102), DOI **10.60555/gd4k-8h62**.
- [SAME-R / PSI-101](https://psi.nasa.gov/physci/repo/data/investigations/PSI-101), DOI **10.60555/2np7-jv14**.

Both address smoke/aerosol behavior and spacecraft fire detection. They complement the combustion and suppression studies already in the project.

**Completed local download:** 158 files, **735,466,725 bytes** (about 735 MB / 701 MiB): SAME 66 files / 234,136,155 bytes; SAME-R 92 files / 501,330,570 bytes. All selected non-empty assets downloaded successfully, including all 144 Excel workbooks. File sizes, hashes and supported file signatures/archive integrity passed verification. Four zero-byte historical XML entries remain unavailable as documented below. The full raw-data archives were not downloaded.

## Files and scope

- `same.csv`, `same.json`, `same_r.csv`, `same_r.json`: normalized UTF-8 exports of the experimental tables. Headers are mapped in `manifest.json`; values are preserved as source strings, with source-row identifiers.
- Original measurement workbooks, final science reports, operations manuals, concept descriptions and reference files: `../sources/same/PSI-102/` and `../sources/same/PSI-101/`.
- `same_file_catalog.csv`: local paths, categories, file versions, sizes, checksums and stable NASA download links. XLSX sheet names are listed when inspected.
- `same_download_verification.json`: actual downloaded counts, bytes and any remaining errors.
- `../sources/same/asset_inventory.json`: candidate files from NASA metadata's experimentalTable and added lists. The added list is version history, not an independently verified exhaustive current file listing. Successfully resolved files are recorded separately in download_manifest.json.

The selection requests **162 files / 735,466,725 bytes**, including **149 analyzed-data assets** (125 XLS, 19 XLSX, one DOCX and four XML candidates). This is not a full archive download. NASA metadata lists total investigation sizes of 657,608,178 bytes (SAME) and 6,308,124,750 bytes (SAME-R). Raw data, engineering videos and presentations were left unselected. See actual results in the verification file rather than assuming every request succeeded.

The SAME experimental table has **8 summary rows**, including grouped material/condition descriptions. SAME-R has **109 rows**, with sample type, test identifier, description, source date, inlet velocity, Rt/R0, duration and aging/mixing times. Source dates such as `21-Jul` do not supply a year; no year has been invented. Neither small table is the full aerosol measurement time series.

Four XML candidates in SAME's historical added list have a reported size of **zero bytes** and fail to resolve via PSI. These are explicitly recorded as errors, not silently treated as successful downloads. They do not contribute any bytes to the expected selected total.

## How to use

1. Use the two small CSV tables for study discovery, conditions and links. SAME contains a small conditions/material summary with grouped statements such as 'same conditions as 1-4'; do not expand those into invented measured observations.
2. Consult the final report and operations manual before interpreting workbook channels or converting units.
3. Use analyzed Excel workbooks for the next extraction stage. Preserve workbook name, sheet, row, test/run identifier, calibration and timebase with each extracted value. They have not yet been merged into a scientifically validated time-series dataset.
4. Index reviewed report text in RAG for questions about smoke detection and measurement methods. The download does not automatically add the studies to the app catalog or RAG index.

Example for the experimental index:

```python
import pandas as pd
same_r = pd.read_csv('research/datasets/same_r.csv', dtype=str, keep_default_na=False)
```

Original `.xls` workbooks require an XLS reader such as `xlrd`; `.xlsx` can be read with `openpyxl`. Do not treat spreadsheet formulas, summaries, instrument channels and individual experiments as interchangeable rows. File checks validate integrity, not scientific accuracy or sensor calibration.

## Reproduce and extend

```text
python research/tools/fetch_same.py
python research/tools/prepare_local_datasets.py
python research/tools/summarize_same.py
```

The downloader uses curl's normal HTTPS redirect because PSI returned empty responses with `redirect=false`. It checks expected byte counts, saves SHA-256 hashes and retries missing files on subsequent runs. It does not retain temporary signed URLs. Bulk original workbooks are excluded from Git, but remain locally available.

The updated `psi_starter_colab.ipynb` includes both small tables and bounded selected-file downloads. Colab execution has not been performed. To fetch an individual unselected raw file there, copy accession, filename and version from `asset_inventory.json` into SELECTED and review the notebook's per-file/total limits first.
