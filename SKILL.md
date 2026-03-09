---
sname: codebase-learn
description: "learn skill for large repositories. Use only when the user explicitly asks you to learn."
---
# Codebase Learn

## Overview

This skill is for turning one completed task or one targeted module into reusable project knowledge.

It gives the user two concrete outputs: a concise knowledge card (`.codebase-experience/knowledge/*.md`) and/or a reusable method playbook (`.codebase-experience/methods/*.md`), both in strict templates so they stay easy to search and reuse later.

## HARD-GATE

1. Trigger only when user explicitly asks for `learn`.
2. Handle exactly one learn objective per run.
3. Before starting the learn task, ensure `.codebase-experience/` exists.

   - If missing, create:
     - `.codebase-experience/knowledge/`
     - `.codebase-experience/methods/`
4. Persist only to:

   - `.codebase-experience/knowledge/*.md`
   - `.codebase-experience/methods/*.md`
5. Every persisted file must use frontmatter:

   - `id` (must be `K-<slug>` or `M-<slug>`)
   - `type` (must use allowed enum for knowledge/method)
   - `state` (`active` | `needs-review` | `deprecated`)
   - `superseded_by` (optional `K-*` or `M-*` when deprecated/replaced)
   - `review_reason` (required when `state=needs-review`)
   - `updated_at` (ISO8601 UTC, e.g. `2026-03-07T23:40:00Z`)
   - `keywords` (3-8 domain keywords)
   - Knowledge `type` enum:
     - `concept` | `example` | `pitfall` | `decision` | `constraint` | `signal`
   - Method `type` enum:
     - `procedure` | `diagnosis` | `optimization` | `migration` | `verification`
6. Must strictly follow templates:

   - `.codebase-experience/knowledge/_template.md`
   - `.codebase-experience/methods/_template.md`
   - No custom section names or missing required sections.
7. No auto-trigger, no multi-intent routing, no side outputs beyond this skill scope.
8. Must create a task checklist first and execute it strictly in order.
9. If a perfect existing match is found, must ask user whether this is an update and whether to continue relearning before step 4.
10. If an existing fact is outdated, must check one-hop linked items via `K <-> M` refs and update impacted items or mark them `needs-review`.

## Mandatory Task Checklist (Strict Order)

You MUST create and complete this checklist in order:

1. Clarify learn target:
   - Mark done only after objective and scope are explicit.
2. Extract keywords:
   - Mark done only after the active K/M keyword pool is extracted and 3-8 retrieval keywords are selected from it if match enought, if not fallback to extract from context.
3. Retrieve existing knowledge:
   - Mark done only after retrieval result and perfect-match decision are handled.
4. Learn and summarize:
   - Mark done only after K/M candidate content is drafted.
5. Update or create:
   - Mark done only after files are written, linked items are handled, and user reminder is sent when needed.

## Execution Flow

1. Clarify learn target:
   - Confirm exactly what the user wants to learn from task context or target module/doc path.
2. Extract keywords:
   - Run `<codebase-learn dir>/scripts/extract-keyword-pool.ps1` to scan only `.codebase-experience/knowledge/K-*.md` and `.codebase-experience/methods/M-*.md`.
   - Select 3-8 retrieval keywords from that pool. Do not invent new keywords when match enought keywords.
   - if match keywords < 3, state that explicitly and fall back to extract 3-8 concrete keywords from context .
3. Retrieve existing knowledge:
   - Use `rg` with the selected keywords to check whether related files already exist in `.codebase-experience/knowledge/K-*.md` and `.codebase-experience/methods/M-*.md`.
   - Treat as perfect match when learn target exactly matches existing `active` card/method, title, or exact keyword phrase.
   - If perfect match exists:
     - Tell user the knowledge/method already exists.
     - Provide the matched file path(s).
     - Ask whether this is a knowledge update and whether to continue relearning.
     - Do not continue to step 4 until user confirms.
4. Learn and summarize:
   - Read the most relevant sources and summarize new learnings as:
   - one knowledge card candidate (`K-*`) and/or one method candidate (`M-*`).
5. Update or create:
   - If related file exists, update it.
   - If not, create a new file from template.
   - Keep `K <-> M` references when relevant.
   - If evidence conflict is detected, follow `K <-> M` links for one hop and:
     - update linked items that are clearly impacted.
     - mark uncertain linked items as `needs-review` instead of forcing edits.
   - If an item is replaced by a newer item, set old item to `deprecated` and fill `superseded_by`.
   - If you marked any file `needs-review` or `deprecated`, remind the user they can use the `codebase-update` skill to refresh and consolidate knowledge states.

## Standard Keyword Pool Command

Resolve `scripts/extract-keyword-pool.ps1` relative to this skill directory first, not the agent's current working directory.

`powershell -ExecutionPolicy Bypass -File <codebase-learn dir>/scripts/extract-keyword-pool.ps1 -RepositoryRoot <target-repo-root>`

## Standard Retrieval Command

`rg -l -i --hidden -g ".codebase-experience/knowledge/K-*.md" -g ".codebase-experience/methods/M-*.md" "kw1|kw2|kw3" .`

## Summarize Contract

For each learn run, report:

1. Learn target
2. Keywords
3. Output types (K and/or M)
4. Matched paths
5. Updated/created files
6. What new knowledge was added
7. Linked items reviewed/updated (`K <-> M`) and any `needs-review`/`deprecated` changes

## Key Principles

1. Learn is explicit, never implicit.
2. Keep one objective per run.
3. Prefer existing active K/M keywords over newly invented search terms.
4. Reuse existing cards/methods before creating new ones.
5. Keep outputs template-compliant and minimal.
