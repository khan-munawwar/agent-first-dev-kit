---
status: active
purpose: Things learned from outside sources, kept to analyze problems and requirements and to find ideas.
---

# Learnings

Knowledge from outside the project: talks, webinars, articles, threads, books,
calls, competitor products, things a customer said. Agents use it to analyze a
problem or a requirement and to suggest ideas.

## When to read

Tier: **On demand**. Do not read this folder every session.

Read it only when:
- analyzing a problem or a requirement where outside knowledge could help;
- brainstorming or comparing ideas;
- the human asks what we know about a topic.

Then read the index below first, and open only the notes whose topic matches.
Never open `sources/` unless a note's summary is not enough.

## Rules

- A learning is an input, not a decision. When the project adopts one, the
  decision goes to an ADR, a spec or `STATUS.md`, and the note links to it in
  `absorbed_into`.
- Every point carries its source and a confidence: **evidence** (data or a
  study), **practice** (someone did it and reports the result), **opinion**
  (a claim or a prediction).
- Quote a learning by its file and point number when it shapes a suggestion,
  for example `learnings/2026-11-20-ai-search.md` #3.
- No secrets, patient data or private contact details. Name people by role.
- One note per source. When two sources disagree, say so in both notes.

## Layout

```
learnings/
  README.md                       this file, with the index
  _template.md                    copy for each new note
  YYYY-MM-DD-topic.md             one note per source (date = when it was heard or read)
  sources/YYYY-MM-DD-topic.txt    raw text when kept (transcript, copy), never edited
```

## Index

One line per note. Keep the topics short so an agent can pick notes from this
list alone.

| Note | Topics | Source | One-line takeaway |
|---|---|---|---|
