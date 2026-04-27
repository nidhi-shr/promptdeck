# Agents — AI-assisted development notes

This project was scaffolded with Claude Code as a paired assistant. This file captures how the workflow was set up, so anyone reading the repo can see how AI tooling was used in practice.

## Workflow

1. **Scope first.** Before writing any code, agreed on a one-paragraph product description and a v1 cut list (teams, versioning, Claude API integration deliberately deferred to v2). Scope creep is the #1 risk on AI-assisted greenfield work.
2. **Architecture decisions made by hand**, not delegated. Service-object boundaries, ActionCable channel design, and the indexer-job pattern were chosen before any code was generated, so the AI didn't smuggle in patterns I couldn't justify in interview.
3. **Generate in layers** — boilerplate first, then models, then services, then views — so each layer can be reviewed independently.
4. **Read every line.** No file in this repo was committed without me reading it. If a future contributor (or interviewer) asks "why is this written this way?", I should be able to answer.

## Slash commands defined under `.claude/commands/`

- `/spec <file>` — generate an RSpec spec scaffold for the given file (used in v2 work).
- `/run-checks` — boots the app, runs pending migrations, and prints the result.

## What I didn't use AI for

- The schema design for `prompts` and `comments` — chose `tags` as a denormalised string because v1 doesn't need a separate join table, and v2 can migrate later.
- The `pg_search_scope` weighting (`A` for title, `B` for body) — picked deliberately so title matches outrank body matches.
- The decision to use Hotwire over a separate React SPA for v1 — fewer moving parts, faster to ship, easier to reason about.

## Honest provenance note

This is a portfolio learning project. The patterns here are mine; the AI tooling sped up the typing, not the thinking.
