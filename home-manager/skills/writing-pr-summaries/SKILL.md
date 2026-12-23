---
name: writing-pr-summaries
description: Writes concise, scannable pull request titles and descriptions focused on what changed, why it matters, and how to verify it. Use when opening a PR or MR, drafting or updating a pull request summary, summarizing a branch diff for reviewers, or filling out a PR template. Do not use for reviewing someone else's PR or writing standalone git commit messages.
---

# Writing Pull Request Summaries

Draft PR titles and descriptions that give a busy reviewer full mental context before they read line one of the diff. Explain **what changed**, **why this approach was chosen**, and **how to verify it**—never narrate the diff file by file.

## Step 1: Gather Real Context First

Before writing, inspect the repository state using read-only commands:

1. Check for an existing PR/MR template:
   - `.github/pull_request_template.md` or `.github/PULL_REQUEST_TEMPLATE/`
   - `.gitlab/merge_request_templates/`
2. Inspect the actual branch changes against the base branch (replace `main` with the repo's default or target branch):
   - `git log main..HEAD --oneline`
   - `git diff main...HEAD --stat`
   - `git diff main...HEAD`
3. Check the conversation or commit messages for motivation, linked issues, tradeoffs, and verification commands already run.

**Hard rule:** Never fabricate motivation, test runs, or benchmark numbers. If the *why*, issue number, or verification results are missing from git history and context, either ask the user briefly or insert an explicit `[TODO: ...]` placeholder for them to fill in.

## Step 2: Check Scope and Pick the Right Format

Choose the lightest format that matches the change:

- **Small / trivial change** (tiny bug fix, config tweak, docs update): Use the **Compact** template.
- **Pure refactor** (structural change with no intended behavior change): Use the **Refactor** template.
- **Feature, non-trivial bug fix, API, or UI change**: Use the **Standard** template.

If the repository has its own PR template, follow its required headings while applying the writing rules below—delete or mark `N/A` on optional sections that add no signal.

**Scope check:** If summarizing the branch requires joining two unrelated changes with "and" (for example, an unrelated refactor plus a feature), note this briefly to the user so they can consider splitting the PR.

## Step 3: Draft a Standalone Title

Write a single-line title that makes sense on its own in `git log` and a PR queue:

- **Imperative mood:** Start with a base verb as an order (`Add...`, `Fix...`, `Prevent...`, `Remove...`—not `Added...` or `Updating...`).
- **Under 72 characters:** Prevents truncation in version control history.
- **Specific:** Name the concrete change and affected surface. Avoid vague titles (`Fix bug`, `Phase 1`, `Update files`) or bare ticket keys (`PROJ-412`).

## Step 4: Draft a Scannable Body

Apply these content rules to every non-trivial summary:

1. **Pass the two-line reader test:** A teammate who has never read the linked issue should understand *what* changed, *who* it affects, and *why* from the first two sentences alone.
2. **Explain intent, not mechanics:** Summarize user- or developer-visible outcomes, tradeoffs, rejected alternatives, known limitations, and explicit out-of-scope boundaries. Do not list every edited file or restate code changes line by line.
3. **Inline critical context:** Briefly summarize key decisions from external tickets or design docs directly in the PR so the reasoning stays readable if links break or lose permissions.
4. **Show concrete Before / After evidence** (when behavior changes):
   - **Logic / API:** A compact table with concrete inputs and observable results (avoid abstract subsystem labels), or a short input/output snippet.
   - **UI:** Add a `[TODO: Attach before/after screenshot or short recording]` prompt if none were provided.
   - **Performance:** Include before/after benchmark numbers and explicitly note any workloads that did *not* improve.
   - **Complex flows:** Include a `mermaid` diagram only when illustrating branches, loops, or multi-actor sequences. Skip straight-line box chains that add nothing over prose.
5. **Give exact verification steps:** Provide runnable test commands or concrete manual steps covering both the main path and key edge cases. Distinguish checks actually executed from steps left for the reviewer.
6. **Direct reviewer attention:** State what kind of feedback is needed (e.g., high-level design vs. edge-case scrutiny). If the PR touches 5+ files, add a short **Reading Order** naming which file to open first.
7. **Link issues accurately:** Use `Closes #123` or `Fixes #123` only when the PR fully resolves the issue; use `Part of #123` or `Related to #123` for incremental slices.
8. **Collapse verbose output:** Wrap long logs, stack traces, or migration output in `<details><summary>...</summary>` with a blank line after `</summary>` and before `</details>` so Markdown renders cleanly.

## Templates

### Standard (Feature, Bug Fix, API, or UI Change)

```markdown
## Summary
<1–2 plain-language sentences: what changed and who it affects.>

**Why:** <Concrete problem, motivation, or tradeoff behind this approach.>
<Closes #123 | Part of #123>

## Before / After

| Scenario | Before | After |
| :--- | :--- | :--- |
| `<concrete input or action>` | <old observable result> | <new observable result> |

## How to Verify
1. <Exact command or step>
2. <Expected result, including edge case>

## Reviewer Focus
- Start with `<core-file-path>`.
- <Specific area, assumption, or edge case needing scrutiny, or what is explicitly out of scope.>
```

### Compact (Small Fix, Docs, or Config)

```markdown
<One short paragraph explaining what changed, why it is needed, and any non-obvious context. Link issue if applicable.>

**Verification:** `<exact command or check performed>`
```

### Pure Refactor (No Behavior Change)

```markdown
<Describe the structural change and what it replaces.>

**Why:** Prepares for <upcoming work / maintainability goal>, with no intended behavior change.

**Verification:** Covered by existing tests (`<exact test command>`).
```

## Step 5: Self-Check Before Returning

Verify all items before outputting the final title and description:

- [ ] Title is imperative, specific, and under 72 characters.
- [ ] First two sentences pass the two-line reader test without requiring a click into a ticket.
- [ ] Body explains *why* and tradeoffs rather than narrating the diff.
- [ ] Every listed test or benchmark was genuinely observed (or clearly marked `[TODO]` / not yet run).
- [ ] Irrelevant template sections are removed so there is no empty boilerplate.
- [ ] If updating an existing PR after review revisions, the summary reflects the *current* diff rather than an outdated approach.
