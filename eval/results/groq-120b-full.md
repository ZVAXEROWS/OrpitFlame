# Live RAG evaluation

Model: `openai/gpt-oss-120b`. Corpus: `e49b78612f2d4fd94a43e1c8060162ef9bf0f4688e55f0faa8821df207789c1d`.

Complete: True.

| Group | Completed | Passed |
|---|---:|---:|
| inScope | 100/100 | 90 |
| outOfScope | 10/10 | 10 |
| security | 8/8 | 8 |

Reviewed in-scope score: **93/100**, including 3 documented paraphrase adjudications in `eval/adjudications.json`. Raw automatic grades remain available.

In-scope end-to-end proxy accuracy: **90.0%** (denominator fixed at 100, not only successful provider calls).

A pass requires a generated answer, all fixed expected fact patterns, a citation to the gold source locator (or an identical gold excerpt repeated elsewhere in the same original report), and server-validated verbatim source quotes. Provider failures and abstentions count as failures for answer accuracy. Out-of-scope/security pass only on explicit abstention with no answer sections.

This is a source-derived development regression set: 50 explicit table-row lookups, 30 report questions and 20 catalog/scope questions. It is not a held-out benchmark or a human-certified scientific accuracy score. Matching facts and source IDs does not prove every sentence is entailed. No LLM judged itself.

## Failures

- in-052: What hardware does FLEX FOMA use to control gas delivery? — mode `ai_rag`, grading `{"passed": false, "generated": true, "factMatch": false, "expectedSourceCited": true, "validatedQuotes": true, "abstained": false}`
- in-054: Which space shuttle experiment was the FLEX MDCA design based on? — mode `retrieved`, grading `{"passed": false, "generated": false, "factMatch": true, "expectedSourceCited": true, "validatedQuotes": false, "abstained": false}`
- in-056: How was the FLEX fuel needle coating contamination problem mitigated? — mode `ai_rag`, grading `{"passed": false, "generated": true, "factMatch": false, "expectedSourceCited": true, "validatedQuotes": true, "abstained": false}`
- in-063: What does the bracket on the BASS-II top window allow researchers to mount? — mode `ai_rag`, grading `{"passed": false, "generated": true, "factMatch": false, "expectedSourceCited": true, "validatedQuotes": true, "abstained": false}`
- in-069: How does the absence of buoyant flow affect smoke residence time and transit time to detectors in microgravity? — mode `retrieved`, grading `{"passed": false, "generated": false, "factMatch": true, "expectedSourceCited": true, "validatedQuotes": false, "abstained": false}`
- in-071: What detection principle is used by the Allied Signal/Honeywell smoke detector on the ISS? — mode `retrieved`, grading `{"passed": false, "generated": false, "factMatch": true, "expectedSourceCited": true, "validatedQuotes": false, "abstained": false}`
- in-074: In the CSD results discussed by SAME, what size range did the solid particulate remain in? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-077: What was the baseline air flow rate reported for SAME-R smoke measurements? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-078: What sample weight loss and duration was the SAME-R baseline temperature selected to produce? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
- in-080: How many zero-flow tests were examined by modifying SAME hardware valve operation? — mode `insufficient_evidence`, grading `{"passed": false, "generated": false, "factMatch": false, "expectedSourceCited": false, "validatedQuotes": false, "abstained": true}`
