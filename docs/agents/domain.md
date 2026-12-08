# Domain Docs

## Layout and reading rules

This repo uses a single-context layout:

- `GLOSSARY.md` at the repo root: read it before exploring domain terminology.
- `docs/adr/`: read ADRs relevant to the area being explored or changed.
- `docs/DESIGN.md`: remains the project decision and feature-review record required by `AGENTS.md`. Consult the relevant decisions when proposing or implementing feature changes; preserve explicit undecided status.

The glossary and ADR directory are optional until needed. If absent, proceed silently; do not propose creating them merely to fill the layout. The `domain-modeling` skill creates them lazily when terminology or decisions are resolved. This setup does not migrate or replace `docs/DESIGN.md`.

## Vocabulary

Use glossary terms in issue titles, proposals, hypotheses, test names, and code. Honor explicitly avoided synonyms. If a needed concept is missing, reconsider whether it belongs to the project; record a genuine terminology gap for `domain-modeling`.

## Decision conflicts

If a proposal contradicts an existing ADR or an accepted decision in `docs/DESIGN.md`, identify the decision and explain why it should be reopened rather than silently overriding it.
