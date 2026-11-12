# NASA combustion data audit and field dictionary

> Source audit retained from 7 November. For the active hackathon scope, use [PLAN.md](../PLAN.md), updated 11 November. Detailed experimental matching is deferred; the initial product uses a study-level catalog.

Audit date: **7 November 2026**. This is an inspection of downloaded files, not a claim that all records have passed scientific review.

## Evidence labels

- **Verified:** bytes were downloaded and parsed, or a stated item was inspected in the cited original document. Numerical transcription verification is limited to the selected sample.
- **Partially verified:** metadata, selected pages, or an incomplete mapping supports the finding; another prerequisite remains unresolved.
- **Unverified:** not accessed, not tested, or not established by the inspected sources.
- **Recommendation:** a proposed product or engineering decision, not a NASA requirement or finding.

The machine-readable [audit](evidence/source_audit.json), [download log](evidence/psi_table_downloads.json), and [checksums](evidence/source_checksums.json) are authoritative for what was actually inspected. No source file was repaired in place.

## 1. Actual downloads

| Investigation | Metadata version | File version | Bytes | Data rows | Columns | Status |
|---|---:|---:|---:|---:|---:|---|
| [FLEX, PSI-69](https://psi.nasa.gov/physci/repo/data/investigations/PSI-69) | 5 | 1 | 24,776 | 274 | 15 | Verified download and parsing |
| [BASS, PSI-26](https://psi.nasa.gov/physci/repo/data/investigations/PSI-26) | 4 | 1 | 4,726 | 122 | 6 | Verified download and parsing |
| [BASS-II, PSI-25](https://psi.nasa.gov/physci/repo/data/investigations/PSI-25) | 4 | 1 | 16,590 | 129 | 17 | Verified download and parsing |
| [SPICE, PSI-107](https://psi.nasa.gov/physci/repo/data/investigations/PSI-107) | 4 | 1 | 31,205 | 469 | 9 | Verified download and parsing |

Data rows exclude the header. The PSI web display seen through search reported one extra row for FLEX and BASS-II. The downloaded CSV counts above take precedence. The frontend JavaScript splits on newlines without dropping a trailing empty record, which is a plausible explanation for this display difference; this explanation has not been confirmed in a live browser session.

Stable public resolver links used successfully:

- [FLEX CSV resolver](https://psi.nasa.gov/geode-py/ws/studies/PSI-69/download?file=PSI-69_Experimental%20table_FLEX.csv&version=1&redirect=false)
- [BASS CSV resolver](https://psi.nasa.gov/geode-py/ws/studies/PSI-26/download?file=PSI-26_Experimental%20table_BASS.csv&version=1&redirect=false)
- [BASS-II CSV resolver](https://psi.nasa.gov/geode-py/ws/studies/PSI-25/download?file=PSI-25_Experimental%20table_BASS-II.csv&version=1&redirect=false)
- [SPICE CSV resolver](https://psi.nasa.gov/geode-py/ws/studies/PSI-107/download?file=PSI-107_Experimental%20table_Spice.csv&version=1&redirect=false)

These endpoints return a temporary file URL as text; they are not themselves CSV bodies when `redirect=false`. The fetching script follows the returned HTTPS URL. Signed URLs are intentionally not retained as durable citations. No login or credentials were needed for these four files. This does not establish that every PSI asset is unrestricted. The downloaded metadata marks these investigations public, unrestricted, and CC0-1.0. Cite investigation DOIs regardless of the permissive license.

The FLEX and SPICE files were delivered with `application/vnd.ms-excel` MIME types, but their contents are delimited text, not binary Excel workbooks. FLEX requires a CP1252-compatible decoding because of byte `0x96`; it is not valid UTF-8 as downloaded. BASS, BASS-II, and SPICE decode with UTF-8-SIG. Preserve raw bytes and document the decoding choice.

## 2. FLEX: file semantics and reconciliation

Primary source: [NASA/TP-2015-216046](https://ntrs.nasa.gov/citations/20150023456), [downloadable PDF](https://ntrs.nasa.gov/api/citations/20150023456/downloads/20150023456.pdf), 42,900,650 bytes, 314 PDF pages. The [NTRS text endpoint](https://ntrs.nasa.gov/api/citations/20150023456/downloads/20150023456.txt) was also downloaded. The report and PSI table were both accessible without authentication in this session, despite the report's historical reference to PSI registration.

| Source field | Meaning / unit | Import policy |
|---|---|---|
| FLEX Test # | Source-local number | Preserve PSI number and report number separately |
| FLEX Identifier | CIR engineering identifier | Non-unique index; never the sole primary key |
| Test Date / Test GMT | Calendar date / time in GMT | Accept two- or four-digit source year with explicit format; retain raw strings |
| Fuel | Methanol or Heptane in this file | Map to material dictionary; keep spelling and contamination caveats |
| Ambient pressure; mmHg | Absolute ambient pressure | Convert to Pa only in derived fields |
| O / N / CO initial ambient composition | Nominal initial mole fractions of O2 / N2 / CO2 | Source CSV loses subscripts; PDF establishes identities |
| He initial ambient composition | Nominal helium mole fraction | Preserve 0 as a true reported zero |
| Droplet initial diameter; mm | Diameter at igniter-on time zero | Not necessarily the intercept of the fitted burning interval |
| Visible flame extinction diameter; mm | Droplet diameter when visible flame extinguishes | Not flame diameter; not guaranteed to indicate cessation of all chemistry |
| Burning rate; mm | Average fitted burning-rate constant | **Incorrectly abbreviated CSV unit. Table IX explicitly establishes mm²/s.** |
| Burn time; s | Source-reported burn time | Retain approximate markers such as `~9`; do not infer from D0²/K |
| Test end | Disruption / Extinction / Completion | Retain source label independently of diameter availability |

**Verified numeric sample:** first 12 rows checked against the rendered Table IX page: printed page **20**, PDF page **26**. [Visual evidence](evidence/flex_table_ix_page20.png). [JSON sample](data/flex_verified_sample.json) retains source CSV fields, hashes, row locations, corrected units, and explicit unresolved metadata. [CSV sample](data/flex_verified_sample.csv) is an ETL intermediate. Missing numeric values are null in JSON and blank in derived CSV; no measurements are invented.

### Counts and identity conflicts

**Verified by parsing:** Table IX on printed pages 20-28 has **276 rows**, with labels up to FLEX-280. FLEX-156, FLEX-205, FLEX-213, and FLEX-228 are absent from that table. The abstract says **284 tests**. These are different claims; the reason for the full 284-versus-table discrepancy remains **unverified**.

All **274 PSI rows** match a unique full Table IX row payload after normalizing date formats, numeric notation, missing markers, and approximate numeric tokens for matching only. This is a mechanical concordance, not manual validation of 274 experiments. **119 matched payloads have different source test numbers.** Example: PSI test 156 / CIR C03H401 corresponds to report FLEX-157. PSI test 274 / CIR H19H201 corresponds to report FLEX-280. Store a crosswalk, never join these sources by test number alone. [Crosswalk evidence](evidence/flex_report_psi_crosswalk.json).

Two Table IX identifiers do not occur in the PSI table: **N03H201 (FLEX-216)** and **H01H103 (FLEX-230)**. Why they are omitted remains unverified. CIR **193F001** occurs in both FLEX-070 and FLEX-073 with the same source date/time but different diameter/rate values. Preserve both records and flag the ambiguous relationship. Do not silently deduplicate or infer that they are independent replicates.

The report title and test rows extend through December 2011, while Appendix A's introduction and part of section 5.1 say December 2010. Preserve this internal date inconsistency; use individual source row dates for filtering.

### Missingness and quality

| Quantity | Empty cells | Explicit dash cells | Total unavailable cells |
|---|---:|---:|---:|
| Initial diameter | 6 | 6 | 12 |
| Visible extinction diameter | 49 | 28 | 77 |
| Burning-rate constant | 16 | 0 | 16 |
| Burn time | 6 | 0 | 6 |

There is one empty GMT time. Outcomes are 61 Disruption, 186 Extinction, and 27 Completion. These are file counts, not population probabilities or safety rates. A missing extinction diameter cannot be converted to zero, and the test-end label alone does not establish why a measurement is absent.

**Verified report limitations:** section 5.1 discusses igniter glare especially in FLEX-001 through FLEX-009, moving droplets, field-of-view truncation, camera failure, and UV/visible flame-boundary differences. Section 5.2 discusses fuel-needle coating contamination and uncertain amounts. Authors judge some rate/diameter effects small, but attribute some methanol disruptions probably to contamination and leave heptane disruption interpretation unresolved. Retain these as author assessments, not corrections to measured values. Section 2.2 says the radiometers were not sensitive enough for reliable quantitative outputs in the reported tests. Do not promise radiometric data merely because sensors existed.

Reported author-estimated diameter uncertainties: droplet ±50 μm, LLUV flame ±200 μm, color-camera flame ±250 μm (sections 3.1-3.3, printed pages 8-9). The report does not establish these as 95% confidence intervals or provide a per-row K uncertainty. Do not assign ±50 μm indiscriminately to every early calibration row or use it as uncertainty on K.

## 3. BASS

[PSI-26](https://psi.nasa.gov/physci/repo/data/investigations/PSI-26), DOI **10.60555/58h4-dy80**.

The downloaded table is a **test/sample index**, not a measured flame-spread table. Its six fields are Date, GMT, As Run Test #, Test #, Sample #, and Fuel Sample Material. Dates range from 2012 to 2013 in the inspected file. GMT is an integer day-of-year style field, not a time-of-day timestamp. Preserve its source meaning; confirm calendar metadata before converting it.

Verified: 122 rows, 122 distinct full rows, no exact full-row duplicates. One record has blank As Run Test #, Test #, and Sample #. Materials appear as free text, including SIBAL and PMMA geometries; metadata also mentions Nomex and Ultem. Do not infer complete compositions, dimensions, pressure, oxygen, airflow, or spread rates from a material label.

Quantitative comparison readiness: **partially verified / blocked** pending protocol, calibrated conditions, and measured results. Good MVP use: catalog, material/geometry filtering after reviewed parsing, evidence search, and links to source experiments.

## 4. BASS-II

[PSI-25](https://psi.nasa.gov/physci/repo/data/investigations/PSI-25), DOI **10.60555/4qc4-de67**.

Verified: 129 rows, 17 columns, no exact full-row duplicates. Includes PI, test/sample IDs, free-text materials, flow restrictor, fan/air displays, radiometer gain, frame counts, initial/final calibrated O2 vol%, CO2 vol%, and CO ppm. It has no explicit measured flame-spread-rate column.

The downloaded **BASS-II_ReadMe.docx** resolves crucial semantics:

- GMT number is day of year. The recorded video display date is one day later than actual experiment date due to a leap-year handling issue.
- Fan display is instantaneous voltage ×10, not velocity. Flow-restrictor setting changes the calibration.
- Air display is duct velocity in cm/s but has roughly one-minute response. A value may not describe transient flow segments accurately.
- Radiometer gain is uncalibrated. It supports relative signals and dynamics, not absolute radiative heat flux.
- Initial/final oxygen readings used a constant daily correction from an ISS reference because the sensor was out of calibration.
- CO `OR` means over range, **>1000 ppm**. It is a censored observation, not a number to impute as 1000.
- Some samples were reused for multiple runs. Test rows are not automatically independent fresh specimens.

[ReadMe resolver](https://psi.nasa.gov/geode-py/ws/studies/PSI-25/download?file=PSI-25_Science%20Documents_BASS-II_ReadMe.docx&version=2&redirect=false). Local extracted text is retained with the original DOCX in `sources/`.

Verified file anomalies: 13 blank Fan display cells and four blank Air display cells; strings such as `none`, `OR`, `over`, and `>500`; multi-value flow-display strings; 13 negative initial CO values. Preserve baseline readings and flag them rather than clamping them to zero. Test B2 reports final O2 **1.6 vol%**, which warrants review; its presence is verified, its physical interpretation is unverified. Test B1 reports initial/final O2 **22.2%**, despite metadata describing tests at/below 21%. Do not overwrite measured table entries with prose metadata.

The [BASS-II report](https://ntrs.nasa.gov/citations/20160000593) was downloaded and read. It is a collection of presentation pages with objectives, hardware and results, not a rectangular measurement file. It reports different airflow ranges in different contexts, including up to 40 cm/s in its approach page and 0-55 cm/s on a hardware page. Treat calibration/configuration as experiment-specific. Obtain calibrated time segments and spread results before quantitative comparisons.

## 5. SPICE

[PSI-107](https://psi.nasa.gov/physci/repo/data/investigations/PSI-107), DOI **10.60555/9kbh-e962**.

Verified: 469 data rows, 435 distinct full rows, **34 duplicate-excess rows**. Duplicates are exact CSV duplicates, not proof of duplicate physical experiments. Keep raw rows, group suspected duplicates, and investigate IDs/video segments before counting independent observations.

Fields: GMT date (day number), ignition time, flame-off time, Fuel, nozzle diameter (mm), fuel flow (sccm), fuel mass flow (mg/s), hydrocarbon fuel mass flow (mg/s), and coflow air velocity (cm/s). These are primarily **operating conditions**. There is no luminous flame length, smoke-point status, or soot-volume-fraction column in this CSV.

Missing cells: 11 flame-off times, 12 sccm flow values, 12 fuel mass-flow values, and 25 coflow velocities. Fuel labels include both `75% Propylene` and `75 % Propylene`; normalize labels in a separate mapping. Mixture balance gas is established by the report, not by the percentage string alone. Do not convert sccm to mass flow without the instrument standard temperature/pressure and composition.

Metadata reports 526 flames studied. The 30-day report states 108 initial plus 155 additional test points. The CSV has 469 rows and 435 distinct payloads. These denominators are not interchangeable; their detailed relationship remains unverified.

Verified additional downloads:

- [30-day postflight report resolver](https://psi.nasa.gov/geode-py/ws/studies/PSI-107/download?file=PSI-107_Reports_SPICE_30-DayPostFlightReport.pdf&version=1&redirect=false), 160,909 bytes. Describes a soot-blocked outlet screen changing duct flow, cleaning on June 15, and an attached paper with 52 smoke points summarized across fuels. Methane smoke points could not be obtained before flame impingement. This is not proof that all methane cases have a null smoke point for the same reason.
- [Dotson thesis resolver](https://psi.nasa.gov/geode-py/ws/studies/PSI-107/download?file=PSI-107_Reports_SMOKE%20POINTS%20OF%20MICROGRAVITY%20AND%20%20NORMAL%20GRAVITY%20COFLOW%20DIFFUSION%20%20FLAMES_DotsonThesis.pdf&version=1&redirect=false), 2,227,738 bytes. Inspected contents, methods, summary table, calibration discussion, and appendices. Tables 6.3/6.4 include ground configurations; later image panels include microgravity flame lengths. Extracting them into an experiment-level joined dataset remains untested. Do not mix normal-gravity tables into the microgravity cohort.

SPICE offers real result-extraction opportunities beyond its CSV, but that work is a second-stage extension, not a prerequisite for the FLEX MVP.

## 6. Reproducibility and remaining work

The audit script verifies row structure, encodings, duplicates, blank counts, source hashes, Table IX row counts, and normalized row linkage. It exports 12 sample records reviewed visually. It does not infer why all omitted records are absent, determine causal compatibility, recover original image time series, validate calibration equations, or benchmark retrieval.

Next data milestone: choose 20-40 FLEX records after reviewing support fiber, imposed translation/drift, nominal versus reconstructed atmosphere, contamination context, and measurement interval. If no controlled cohort is available, retain a descriptive comparison mode with explicit differences; do not manufacture a clean trend.
