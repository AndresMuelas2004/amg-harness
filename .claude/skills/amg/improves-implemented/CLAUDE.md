# `improves-implemented/` — the harness's own record

One file per **structural change to AMG itself**, written when the change is finished and
verified. This is the reasoning behind the harness's current shape: why the judge is blind,
why the optimizer cannot see the dataset, why the provider order exists, why the change log
is indexed. Read the most recent one before changing the harness — much of what looks
arbitrary here was decided against a named alternative, and the record says which.

Its counterpart is `../possible-future-improves/`: studies of gaps **not yet closed**. When
a record closes one, it says so in a `Closes:` line.

## What belongs here, and what does not

This is a different ledger from `test/amg/results/change_log.md`, and the line between them
is *what changed*:

| Changed | Goes to |
|---|---|
| The agent — `base.md`, a tool description, a presenter, a theory doc | `change_log.md`, one row per keep/revert, measured by a run |
| The harness — runner, rake, subagent specs, the skill, the answer key, an artifact's format, a contract | **a record here** |

A record is for changes **no diagnostic measures**. If a run graded it, it is a change log
row instead — and a change can produce both only when it genuinely did both things.

**Routine dataset curation is not a record.** Adding scenarios is the harness working, not
the harness changing. A change to the dataset's *conventions* — a new `reference` shape, a
new tagging rule — is a record.

If a change is too small to justify the sections below, it is probably too small to be
structural. Say so in the record of the change it belongs to, or leave it out.

## File name

```
YYYY-MM-DD_HHMM-kebab-case-slug.md
```

Local time, and the slug names the *thing built*, not the ticket
(`provider-routing-and-served-by-stamp`, not `fix-amg-3`).

## Structure

Every record carries this header, then these sections **in this order**. Existing files are
the reference implementation; match them.

```markdown
# Improvement — <short phrase, lowercase>

**Date:** YYYY-MM-DD, HH:MM CEST
**Scope:** every file touched, annotated — `(new, 194 lines)`, `(rewritten)`, `(+78 lines,
0 deletions)`
**Status:** implemented, CI green (N tests / N assertions, rubocop N files clean,
brakeman 0 warnings)
**Branch:** `<branch>` and its commit state
**Closes:** <a gap in possible-future-improves/, when it closes one>      ← optional
**Comes from:** <the study or session that produced it>                   ← optional
```

- **`## Where this comes from`** — optional, when the origin is not obvious from the
  problem. Put here what was verified, what was withdrawn, what it cost.
- **`## The problem`** — the defect, with **measured evidence**: the scenario that failed,
  how many times, the verbatim, the table of attempts. Not "the log was hard to search" but
  "four consecutive cycles attacked one axis with the log in front of them".
- **`## What was implemented`** — numbered, one item per piece, each stating what it does
  and why that piece exists.
- **`## Decisions taken, and what was rejected`** — numbered. **The rejections carry as
  much weight as the choices**, in the form *"**N. What was chosen.** Reason. *Rejected: the
  alternative* — why it loses."* This section is why the directory is worth reading: it
  stops the next session relitigating a settled trade-off, and it is the only place a
  reversal of an earlier verdict can be argued honestly.
- **`## What it does not do`** — bullets. Not modesty: it is what stops someone trusting the
  change further than it earned. Residual risks, things left unverified, what the change
  cannot fix by construction, and whether it has been exercised at all.
- **`## Verification`** — real commands and real output, pasted. CI counts, the checks run,
  what was measured on the wire. If verification was cold (reading, not running), say so
  plainly.
- **`## Follow-up, <date> — <summary>`** — optional, appended later.

## Conventions

- **English**, like the rest of the harness's documentation.
- **Never rewrite a past record.** Header lines record the state *at the moment of writing*;
  a `Branch:` that says "nothing committed" stays that way after the commit lands. If
  something changes, append a `## Follow-up` section with its own date. Editing history
  here destroys exactly what the directory is for.
- **Write it after CI is green**, not before. `Status:` is a claim about a verified state.
- **Cite files by path** and quote the text that matters verbatim. These records outlive
  the raw output, the verdicts and the proposals, all of which are gitignored.
- **Under ~250 lines.** The existing ones range from 150 to 240; past that, the material
  probably belongs in `test/amg/architecture.md` or in a document of its own.
