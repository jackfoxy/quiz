# Document workbench

Open `/apps/quiz/` after signing in to your ship. Use **+** for a new
property document. The Hoon editor provides syntax highlighting, search,
undo and redo; Settings also offers Vim keys.

**Settings** also holds **Quiz CPU time limits**, in seconds: **Property call**
(default 10), **Draft build** (30) and **Suite arm** (60). They are ship-wide,
stored by `%quiz`, and apply to every run from the next slice, build or arm.
They save when the Settings dialog closes. A call that exceeds its limit ends the
run as **interrupted**. A property document's `++within` can lower its own
property call limit below the Settings value, never raise it.

The explorer has two views of the same kind: **Properties and suites**
shows `%quiz`, and **Desks** shows any other local desk, chosen from its
desk list. They list the only kind of file the workbench opens or
saves. A property document imports `quiz-engine` on a `/+` prelude line, under any face, and declares a
`++  fate` arm at the start of a line. Otherwise a file that imports `test`
on a `/+` line and has a `++  test-` arm at the start of a line is a suite,
marked “(suite)”, or a quiz suite, marked “(quiz suite)”, when its `/+`
lines also import `quiz`, `quiz-auto` or `quiz-engine`. Any other file is
neither listed, opened nor saved.

A view's files list at once, in folders that start below the desk and
revision; in **Desks**, selecting a desk lists it. In `%quiz`,
`examples/props` holds passing property documents, `examples/failing`
intentional failures and `tests/examples` existing suites (see the
[example catalog](/docs/d/quiz/reference/examples)). Every desk, in either view, shows
`data/`, the place for your own documents, even before it holds any. The revision box opens
at the desk's head, marked by a green `now`; ▴, ▾ and the Up and Down keys
step one revision, and a typed number takes effect on Enter. A number outside 1 to the head is refused. Each desk keeps the
revision last chosen for it, and a desk at `now` follows its head when a
save or delete moves it.

At `now` files are writable: **Save** commits into that desk, and **Delete**
is offered on a file's menu. A numbered revision is pinned and never
changes; a file opened from one is editable, and **Save** writes the same
path at `now`. **Save As** asks for a path with no revision, since every
save lands at `now`. It starts from the tab's `<desk>/<path>`, such as
`quiz/examples/props/01-success`, or for a new document from `data/` of
the visible view's desk, such as `quiz/data/`, and lists that desk the same
way. `<desk>/data/` alone is refused; add a name. A path that does not start with a desk's name goes
in `data/` of the visible view's desk: `mine` saves as `data/mine.hoon`, and
`data/mine`, which already starts there, as `data/mine.hoon`. The
mark is always `hoon`: `mine.hoon`, `mine/hoon` and `mine` name the same
file. **Open** lists the
same files at the same context. Ctrl-S, Ctrl-Shift-S and Alt-O invoke these actions. Closing
or reopening an edited tab asks before discarding changes. Leaving the page
prompts when the browser permits it.

Select a file, or open its context menu (right-click, Shift-F10, Alt-Enter
or its `…` button): **Open**, **Open and run**, which opens the property or
suite and runs it with its tab's run settings, and **Delete** at `now`. The
menu of a file, a folder or the revision box also offers **Now**, which
returns to the head from any revision, and **Revision…**, which selects the
box for a typed revision. A tab runs as a saved suite when it has a
`++  test-` arm and no `++  fate`, and as a saved property otherwise; a tab
at `now` runs at the desk's head revision.

Tabs, unsaved text, selections, pane layout, the last browsed context,
each desk's revision and the folders you closed are saved in this
browser's local storage. Clearing browser data removes unsaved work. Saved
files remain in Clay. A restored tab keeps its buffer; explicitly reopening
it reloads the saved file and protects dirty edits with a confirmation.

Choose a source workflow in each tab's run controls:

- **Draft property** runs the current editor buffer. Imports use the selected
  desk and immutable revision.
- **Saved property** and **Saved suite** run the file at that desk/revision.
  **Pinned revision** takes a number, a date (`~2026.11.25`, or with
  `..12.00.00`) or a label; a date or label resolves to the numeric revision
  current when the run is built, which the result shows as its context
  beside the requested revision. An unknown label ends the run `invalid`
  with `revision-unavailable`.
  Unsaved edits are excluded. Saving does not advance the selected revision;
  choose **Use latest revision** to run the newly saved version.
- Examples default to saved suites. Clay tabs use their displayed context.
  **Discover suite arms** lists available arms. Leave arms blank for all, or
  enter exact names separated by commas or whitespace.

Blank requested checks, seed, first and largest sample size, and **Repeated
samples** follow the document's `conf`; absent settings use engine defaults and
a newly recorded seed. **Read document conf** previews those settings.
Overriding any of these fields preserves every other document budget. A seed
uses Hoon `@uv` notation, for example `0v123`. A largest size of 0 removes the
cap. **Repeated samples** chooses the
[duplicates policy](/docs/d/quiz/reference/engine-and-library#default-generation-size-and-duplicates):
skip a repeated mug, skip only an equal sample, or evaluate every sample.
**More limits** folds away the other configuration fields: the attempts,
drops and duplicates budgets, **On timeout**, and each of the twelve bounds.
Blank keeps the document's value. A bounds override sends a complete
`bounds`, so setting any bound reads the document's conf once (one build) to
fill the others; the other fields need no build. Suite execution has no
controlled seed or property sample counters; those controls are disabled.

**Find examples for each label**, beside **Preview samples**, runs a
[labelled-example search](/docs/d/quiz/reference/engine-and-library#labelled-examples) over **Find
examples over passing samples** passes (blank means 100; at most the
conf's `requested-max`). The result lists each label's smallest example,
its weight, shrink steps, candidates tried and how its shrink ended
(smallest found, shrink limit reached, or not shrunk because a failure ended
the search). It also lists `++cover` labels no passing sample carried, and
says which budget ended generation early. A failure that ended the search
appears as an ordinary counterexample. Searches cannot be replayed.

**Preview samples** shows what the generator makes before a run, as
QuickCheck's `sample` does. It makes up to **Preview samples** (1–1000,
blank = 20) samples with the run's seed, sizes and generator, so each row is
the sample a run would make at that position; the first 100 are listed. A
**Generator summary** above the rows covers every sample: size and jammed
byte length (minimum, median, maximum, and bytes in power-of-two buckets),
repeats a run would skip, and, with verdicts, each verdict's and label's
share. It notes when half or more of the samples were discarded or repeat. **Preview shows** chooses how much
else to show: the default, *Samples, verdicts and shrink candidates*, also
runs the fate on each sample and shows its verdict and labels, then the first
sample's shrink candidates, each marked lighter or not; *Samples and
verdicts* leaves out the candidates; *Samples and shrink candidates* runs no
fate but shows the candidates; *Samples only* runs no fate. The result
is a table of Size, Sample, Verdict, Labels and Repeat ("skipped by a run"
where the duplicate policy would skip it), followed by **First sample's
shrink candidates**. Requested checks are ignored; suites cannot be
previewed. A preview is kept in history like a run; it cannot be replayed,
and **Rerun request** previews again. See the
[reference](/docs/d/quiz/reference/engine-and-library#generator-preview).

A passed or uncovered run with `++cover` or `++cover-table` shows
**Coverage requirements**: one row per requirement, met or not, with hits of
total, observed and required percent, whether it is met, and under
`%confident` the Wilson bounds and decision (established, refuted,
undecided, or plain threshold with the reason). A line under the table gives
the meaning of each mode present ([coverage report](/docs/d/quiz/reference/engine-and-library#reports-labels-and-coverage)).

Results show only confirmed server status, effective configuration and seed,
counters, diagnostics, and original/shrunk counterexamples. A property run
also shows **Call limit: N ms per call**, the limit its last slice ran under. Under the
counterexample, a collapsed **Shrink trace** shows the retained trace as
steps: one alts call on the best sample, its weight and candidate count, and
each candidate tried, with its weight, outcome (still fails, passed, dropped,
other failure, not lighter, seen), the reason in words and its rendered text
where the engine computed one. A rejected heavier candidate names the
strict-weight rule. The view opens on the last step, which says why
shrinking stopped; **First**, **Previous**, **Next** and **Last** move
between steps, and **Accepted path only** lists each accepted candidate with
the weight it replaced. Select a history
entry to inspect it. **Cancel selected run** requests cancellation at the next
server boundary. **Rerun request** submits the original request again (including
its pinned revision and any explicit seed); **Replay exact property** reuses
the captured source, effective configuration and seed. Suites cannot replay.
**Save as regression** turns a property run's shrunk counterexample into a
suite that fails until the bug is fixed. It opens unsaved as
`regression-<id>`, in **Saved suite** mode; save it at `now`, for example
under `data` in `%quiz`, and the tab selects the new revision for
**Run saved suite**. It is disabled
for suites, expected failures and runs without a counterexample; see
[chapter 8](/docs/d/quiz/users-guide#save-a-counterexample-as-a-regression).
An error after a counterexample, such as a crashing shrinker, shows its
**Error cause** above the retained counterexamples and their failure. The
**Record** disclosure shows the submitted request, created, updated and
finished times, and each counterexample's jammed noun (`@uv`); **Download
record** saves the whole record as JSON (the HTTP `status` reply) and **Copy
sample noun** copies the shrunk sample's jam.
**Delete record** removes the selected completed run and **Clear completed
history** removes every completed run; both ask for confirmation in the page.
Queued and active runs are never deleted. Tabs forget deleted runs, and a
replay whose original is gone says so.

Each result includes its immutable source hash, context and expandable exact
source. **Source tab** returns to the associated document; edits mark its
results stale without changing their snapshots. Closed/unlinked tabs and
pruned records are labelled explicitly. Per-tab controls, run associations and
the selected result survive browser reload in local storage. The server owns
retained history; unfinished work is cancelled on agent reload.

Missing/deleted saved files, unavailable contexts and compile failures report
diagnostics. Empty history explains how to start. A connection failure keeps
last confirmed results and disables mutations until a successful refresh.
Requests are never retried automatically: a lost admission reply may still
have created a run, so inspect history before retrying. Polling continues after
reconnection. History refreshes every second while a run is unfinished and
every 30 seconds once all are done; **Refresh history** shows runs started
elsewhere at once. A hidden page does not poll and refreshes when shown. **Cancel** waits for the current Hoon call to return. A call
that never returns hits its CPU limit, or can be stopped with Ctrl-C in the
Vere terminal; the result shows **interrupted**, with the stage, any
counterexample found so far, and the suite arm. See
[aborted events](/docs/d/quiz/reference/agent-api#aborted-events-and-interrupted).

Help includes a short offline summary. Install `%docs` for the full help
site and reference. A help page or reference opens as a tab in the
explorer. Each such tab keeps its scroll position when you switch away,
close and reopen it, or reload the page.
