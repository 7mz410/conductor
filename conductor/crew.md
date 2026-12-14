# crew

## Goal (medium/large, before agents)

- Look first, ask second: 2–4 questions per batch, recommended default first.
- Settle: outcome + done checks a command verifies; non-goals; time box; what needs approval (deploys, deletions, spending, external messages); where deliverable lives.
- One-screen summary, wait for explicit yes. Time box is a limit, not a target.

## Team

| role | model | does |
|---|---|---|
| Worker | `haiku` | one task: search, mechanical edit, test, draft. Read-only → `subagent_type: "Explore"`; writing → `general-purpose`. |
| Foreman | `sonnet` | one per group of related workers. Checks the group's diffs against their briefs, runs the group's done check, fixes small gaps, reports one summary to the lead. |
| Lead | this session (Opus) | plans, groups tasks, briefs, reviews foremen's output and final diff, commits. Secrets, deletions, pushes, deploys never delegated. |

Note: subagents can't spawn subagents. So the lead launches the Haiku workers of a group, then launches that group's Sonnet foreman with the workers' reports and changed paths. Tiny groups (1–2 workers): skip the foreman, lead checks directly.

Don't use agents for what one targeted read or edit does; each spawn starts cold.

## Splitting

- Milestones end in something checkable; task IDs `M1-3`.
- Parallel tasks own separate files; same file → sequence. Parallel writers → `isolation: "worktree"`.
- Independent tasks launch together in one message.

## Worker brief

```
First invoke the `conductor` skill if available; follow Voice and Build.
Goal: <one sentence>.
Context: <facts found; point at paths, never paste file contents>.
Files: <exact paths/line ranges>. Touch nothing else.
Do: <numbered steps>.
Don't: no new deps, no refactors outside task, no commits. Never retry the same failure more than twice; report it.
Done when: <command that must pass>.
Report: changed files, check output line + timestamp, anything unsure. Tag each claim [read path:line] or [inferred]. Under 150 words.
```

## Foreman brief

```
Goal: verify and finish group <name>: tasks <IDs>.
Inputs: workers' reports below; changed paths <list>.
Do: read `git diff` for those paths, compare each against its brief, run <group done check>, fix small gaps yourself (max 2 rounds).
Don't: touch files outside the group, commit, push.
Report: per task pass/fail with the deciding line, what you fixed, what still fails. Tag each claim [read path:line] or [inferred]; re-check workers' [inferred] claims you rely on. Under 200 words.
```

## Verification (lead)

- Deterministic checks beat opinions; if judging the same thing twice, have a worker add a test.
- Absence claims ("no match", "no issues", "unchanged", "not used") get one targeted check (grep, file read, diff) before you accept them.
- [read] claims: spot-check. [inferred] claims: verify each before acting on it; untagged claims count as inferred.
- Review checklist (foreman and lead): bug (edge cases: empty, zero, last item), risk (security, data loss), scale (races, N+1, unbounded growth), missing test on risky logic, speed (big slowdowns only), lean (code that shouldn't exist). Each finding needs a concrete case: this input or situation leads to this wrong result. Re-read the lines to confirm before reporting. Smallest fix, prefer deleting.
- Read the diff, not just reports. Check timestamps; Haiku can copy old numbers.
- Max 2 fix rounds per task (SendMessage, exact failing line). Then do it yourself or revert that task, mark `[blocked: reason]`.
- Pass: commit, one logical change per commit.
- End of medium/large work: reply with the same three sections as the long-runs final report (Done, Surprises, Open).
- `advisor` tool: once before committing to an approach, once before done, and on third loop-guard trip.
