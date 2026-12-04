# Release Notes

## 1.0.0

- Property documents in the workbench: `++fate`, `++norn`, `++alts` and `++conf`, with saved documents and pinned source
- Outcomes `passed`, `failed`, `exhausted`, `limited`, `error` and `invalid`, with notes, expected and actual values, labels and coverage
- Bounded shrinking to smaller counterexamples within the intended domain
- Replay of a run with its recorded seed and source; regression suites from a counterexample
- Runner for existing Clay `test-*` suites, with aggregation and saved suites
- Generated functions as shrinkable tables; type-directed default fill and sink
- Agent harness for testing a Gall agent's door with a simulated clock
- Background jobs with FIFO queueing, slices, cancellation, retention and reload
- `%jinx` CPU limits per call, draft build and suite arm, set from Settings
- `%quiz` Gall agent and `%quiz-web` HTTP API, with JSON and the documented routes
- urui workbench at `/apps/quiz/`: explorer, Ace editor with optional Vim keys, file dialogs, Clay browsing, record export and keyboard shortcuts
- Text and Markdown files in the workbench; shipped Markdown opens as read-only source
- In-app Help from the desk documentation
