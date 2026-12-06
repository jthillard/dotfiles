---
name: delegate
description: Proactively hand mechanical work to a free opencode model (big-pickle) via ~/script/oc-delegate to save Claude tokens, then review the diff. Use it without being asked whenever a task or plan step is low-judgement and bulky - the same kind of edit across 3+ files, ~100+ lines of boilerplate/scaffolding, tests for already-specified behaviour, renames/format conversions, or reading/summarising large logs or unindexed code. Also when the user says "delegate", "opencode" or "big-pickle".
---

# Delegating to opencode

You stay the orchestrator: you decide, specify, and review. The delegate does the typing.

## When to delegate
- Boilerplate and scaffolding, repetitive edits across many files, renames and format conversions
- Tests for behaviour you have already specified, docs drafts
- Read-only: broad search-and-summarise over large or unindexed code, reading long logs

Decide after planning: once the steps are known, delegate the mechanical ones and do the judgement steps yourself, in parallel where the files don't overlap.

## When not to delegate
- Design decisions, tricky debugging, security-sensitive code
- A step the user is reviewing line by line with you, or one whose design is still undecided
- Small edits where writing the prompt costs more than doing them

## How
Run from the repo root (it works only inside the current directory):

```sh
~/script/oc-delegate "<task>"        # may edit files and run commands
~/script/oc-delegate -r "<question>" # read-only (opencode plan agent)
~/script/oc-delegate -m opencode/deepseek-v4.1-flash-free "<task>"  # other free model
```

The prompt must stand alone, because the delegate knows nothing about this conversation. Name the exact files, the expected result, the conventions to follow, and what to leave alone. Split big jobs into independent tasks and run them in parallel as background Bash calls, but only when they touch different files.

The output is the delegate's final message plus `git status --short`. Commit, push, reset, checkout, stash, recursive rm and sudo are blocked. You do those yourself.

## Review (mandatory after edit tasks)
1. Read `git diff` for the touched files, plus any new files.
2. Run the relevant build, lint or tests.
3. Fix small problems yourself. For bigger ones, re-delegate once with concrete feedback, or revert the delegate's hunks and do the work yourself.
4. Never report delegated work as done or verified without this review. Tell the user which parts were delegated.
