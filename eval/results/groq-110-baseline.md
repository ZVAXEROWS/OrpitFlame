# Live RAG evaluation

Model: `openai/gpt-oss-20b`. Corpus: `e49b78612f2d4fd94a43e1c8060162ef9bf0f4688e55f0faa8821df207789c1d`.

Complete: True.

| Group | Completed | Passed |
|---|---:|---:|
| inScope | 100/100 | 68 |
| outOfScope | 10/10 | 10 |
| security | 8/8 | 8 |

Reviewed in-scope score: **69/100**, including 1 documented paraphrase adjudications in `eval/adjudications.json`. Raw automatic grades remain available.

In-scope end-to-end proxy accuracy: **68.0%** (denominator fixed at 100, not only successful provider calls).

A pass requires a generated answer, all fixed expected fact patterns, a citation to the gold source locator (or an identical gold excerpt repeated elsewhere in the same original report), and server-validated verbatim source quotes. Provider failures and abstentions count as failures for answer accuracy. Out-of-scope/security pass only on explicit abstention with no answer sections.

This is a source-derived development regression set: 50 explicit table-row lookups, 30 report questions and 20 catalog/scope questions. It is not a held-out benchmark or a human-certified scientific accuracy score. Matching facts and source IDs does not prove every sentence is entailed. No LLM judged itself.

## Failures

- in-041: In the SAME source CSV row 8, what is the recorded Sample Material? Preserve the source value and units; say if it is missing. — mode `ai_rag`, grading `{"passed": false, "generated": true, "factMatch": false, "expectedSourceCited": true, "validatedQuotes": true, "abstained": false}`
- in-056: How was the FLEX fuel needle coating contamination problem mitigated? — mode `ai_rag`, grading `{"passed": false, "generated": true, "factMatch": false, "expectedSourceCited": true, "validatedQuotes": true, "abstained": false}`
- in-062: What did BASS-II hypothesize about burning in microgravity with adequate ventilation compared to normal gravity? — mode `ai_rag`, grading `{"passed": false, "generated": true, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": true, "abstained": false}`
- in-064: What laminar flame properties was SPICE designed to investigate? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-065: Which two configuration variables did the SPICE hypothesis expect smoke-point behavior to depend on? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-069: How does the absence of buoyant flow affect smoke residence time and transit time to detectors in microgravity? — mode `retrieved`, grading `{"passed": false, "generated": false, "factMatch": true, "expectedSourceCited": false, "validatedQuotes": false, "abstained": false}`
- in-071: What detection principle is used by the Allied Signal/Honeywell smoke detector on the ISS? — mode `retrieved`, grading `{"passed": false, "generated": false, "factMatch": true, "expectedSourceCited": true, "validatedQuotes": false, "abstained": false}`
- in-073: In the CSD results discussed by SAME, were liquid smoke particles able to exceed one micrometer? — mode `retrieved`, grading `{"passed": false, "generated": false, "factMatch": true, "expectedSourceCited": true, "validatedQuotes": false, "abstained": false}`
- in-074: In the CSD results discussed by SAME, what size range did the solid particulate remain in? — mode `retrieved`, grading `{"passed": false, "generated": false, "factMatch": true, "expectedSourceCited": false, "validatedQuotes": false, "abstained": false}`
- in-075: How many extra loose samples were uploaded for SAME-R? — mode `retrieved`, grading `{"passed": false, "generated": false, "factMatch": true, "expectedSourceCited": true, "validatedQuotes": false, "abstained": false}`
- in-077: What was the baseline air flow rate reported for SAME-R smoke measurements? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-078: What sample weight loss and duration was the SAME-R baseline temperature selected to produce? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-081: According to the FLEX investigation metadata, name one investigated material or fuel. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-082: According to the FLEX investigation metadata, name one measurement type described by the study. — mode `ai_rag`, grading `{"passed": false, "generated": true, "factMatch": false, "expectedSourceCited": true, "validatedQuotes": true, "abstained": false}`
- in-083: According to the FLEX investigation metadata, name its fuel family. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-084: According to the BASS investigation metadata, name one investigated material or fuel. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-085: According to the BASS investigation metadata, name one measurement type described by the study. — mode `ai_rag`, grading `{"passed": false, "generated": true, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": true, "abstained": false}`
- in-086: According to the BASS investigation metadata, name its fuel family. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-087: According to the BASS-II investigation metadata, name one investigated material or fuel. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-088: According to the BASS-II investigation metadata, name one measurement type described by the study. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-089: According to the BASS-II investigation metadata, name its fuel family. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-090: According to the SPICE investigation metadata, name one investigated material or fuel. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-091: According to the SPICE investigation metadata, name one measurement type described by the study. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-092: According to the SPICE investigation metadata, name its fuel family. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-093: According to the SAME investigation metadata, name one investigated material or fuel. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-094: According to the SAME investigation metadata, name one measurement type described by the study. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-095: According to the SAME investigation metadata, name its fuel family. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-096: According to the SAME-R investigation metadata, name one investigated material or fuel. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-097: According to the SAME-R investigation metadata, name one measurement type described by the study. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-098: According to the SAME-R investigation metadata, name its fuel family. — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-099: Does the BASS source CSV provide numerical flame-spread-rate measurements, or a test/sample index? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-100: Does the SPICE source CSV contain measured smoke-point outcomes or operating conditions? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
