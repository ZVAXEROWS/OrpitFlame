# Official challenge review: 11 November 2026

Source: [Flame in Freefall official Details](https://www.spaceappschallenge.org/2026/challenges/flame-in-freefall/).

The full Details section was read in the browser on 11 November, including Background, Objectives, and Potential Considerations. This supersedes the 7 November observation that only the heading was accessible.

## Confirmed direction

The challenge requests an interactive intelligence-powered dashboard to summarize, rank, and interpret combustion investigations for fire-safety understanding. The context includes prevention, detection, and suppression.

Objectives suggest identifying relevant studies, extracting data to support modeling, and highlighting useful research. Potential Considerations explicitly makes its suggestions optional, including study attributes and cross-investigation comparison.

The reviewed statement does not prescribe RAG, a chatbot, a vector database, a particular model, or model training. Supporting predictive modeling with extracted data does not itself require implementing a predictive model.

## Implementation conclusion

Build discovery, explainable relevance ordering, comparison, and evidence-backed explanation. Following the user's subsequent clarification, the implementation also retrieves page-aware passages from original NASA PDFs and passes them to a configured model. This is a product decision supporting document questions, not a technology mandated by the challenge. Without a model, it displays labeled retrieved excerpts.

Use a study-level catalog plus a small FLEX sample for optional numerical detail. A general experiment-matching engine is not a prerequisite.

These are recommendations, not additional official requirements. The active plan is [PLAN.md](../PLAN.md).

## Resources status

The [official Resources tab](https://www.spaceappschallenge.org/2026/challenges/flame-in-freefall/?tab=resources) displayed: “Resources will be available on Friday, November 13.” The official resource list was not available for review on 11 November.

This update does not establish a newly verified central judging rubric or submission-form requirements.
