# conductor

A Claude Code skill for doing any task, from a one-line fix to a multi-hour build. The main session (Opus) plans first and decides whether the work needs agents at all. When it does, cheap Haiku workers do the tasks, Sonnet foremen check and stitch each group of related tasks, and Opus reviews everything before it is committed. State lives in small files so long work survives a fresh context.

By [Hamza Abu Ayyash](https://github.com/7mz410). The plan-first step, the three-tier team (Opus lead, Sonnet foremen over groups of Haiku workers), the on-demand file split and the review rules are original to conductor, and it grew out of Hamza's earlier skill [crew](https://github.com/7mz410/crew). A few ideas come from other projects, listed under Credits.

## How the team works

Every task starts with a short plan: its size (small, medium, large), whether agents are needed and why, and, if they are, how the work is grouped.

| role | model | job |
|---|---|---|
| Worker | Haiku | One task each: search, mechanical edit, test, draft. |
| Foreman | Sonnet | One per group of workers whose tasks are similar or complete each other. Reads the group's diffs against their briefs, runs the group's check, fixes small gaps, reports one summary. |
| Lead | Opus (main session) | Plans, groups, briefs, reviews every foreman's output and the final diff, commits. Secrets, deletions, pushes and deploys are never delegated. |

Claude Code subagents can't start their own subagents, so the lead launches each group's workers and then that group's foreman. Groups of one or two workers skip the foreman. Small tasks use no agents at all.

## What a plan looks like

The first reply to a task is a plan like this one, for a request to add CSV export to an app's reports page:

```
Size: medium, one session.
Agents: yes. Three independent pieces, and the tests can be written in parallel.
Team:
  Group "export" (foreman: Sonnet)
    M1-1 Haiku: add CSV writer to reports/export.py
    M1-2 Haiku: add Export button to reports page
  Group "tests" (no foreman, one worker)
    M1-3 Haiku: tests for empty, unicode and 10k-row reports
  Lead (Opus): reviews both groups and the final diff.
Done when: `pytest tests/reports` passes and the button downloads a file.
Needs your OK: nothing (no deps, no deploy).
```

A one-line fix gets `Size: small. Agents: no.` and is just done.

Medium and large work ends with a three-part report: **Done** (with the check's output line), **Surprises** (what differed from the plan) and **Open** (questions for you).

## Token-light by design

`SKILL.md` holds only the core rules (about 1.5k tokens, down from about 3.8k). The rest loads only when the task needs it:

- `crew.md`: goal sign-off, team rules, worker and foreman briefs, verification. Read when the plan says agents.
- `design.md`: UI rules (tokens, RTL, accessibility, states). Read for UI work.
- `long-runs.md`: state files and the fresh-context cycle. Read for large work.

## What's in it

- **Plan first.** Size, agents yes or no, team layout, before the first edit.
- **Done is a command.** Medium and large work agrees checkable done checks, non-goals and approvals with you on one screen before spending tokens.
- **Briefs Haiku can't misread**, with scope fences, a "done when" check and a capped report.
- **Failure has a ceiling.** At most two fix rounds per task, then the lead does it or marks it blocked.
- **"Found nothing" gets checked.** When an agent reports no match, no issues or unchanged, the lead runs one targeted check before believing it.
- **Reviews with a checklist.** Bugs, security, behaviour under real load, missing tests, speed and code that shouldn't exist, each finding backed by a concrete failing case.
- **Loop guard.** The same failure twice means switch approach; a third time means stop and report.
- **Read vs inferred.** Every claim in a report is tagged as read from source (with `path:line`) or inferred; the lead spot-checks read claims and verifies inferred ones. Idea borrowed from [graphify](https://github.com/Graphify-Labs/graphify)'s EXTRACTED / INFERRED edges.
- **One file to start from.** `.conductor/index.md` (60 lines max) says what the project is, where things live and where the work stands. Each session reads it instead of scanning the tree, and it is updated at the end of every task that changed files. If graphify's graph exists, it's queried too.
- **Deterministic before model.** Where things are defined and who calls them comes from `grep`, AST tools or graphify, not from agents reading files.
- **Laziest code that works.** Reuse, stdlib, native platform and installed dependencies before new code; surgical changes; bug fixes start with a repro.
- **Answer first, terse, in your language**, at three levels (lite, full, ultra), full prose for warnings, irreversible actions and anything written for another reader.
- **No AI-sounding prose.** Docs, READMEs, PR text and messages for other people go through the `humanizer` skill before handoff when it's installed.
- **Cost counted as billed.** Stable prompt prefix, batched steps, tools loaded only when used.
- **Safety.** Careful deletes, no secrets in files, no push or deploy without approval, honest "unverified" when it is.

## Install

```sh
git clone https://github.com/7mz410/conductor.git
cp -r conductor/conductor ~/.claude/skills/
```

Optional session log: `hooks/conductor-session-log.sh` appends one line per session (date, branch, commit, changed files, commit subjects) to `.conductor/progress.md`. It only runs in git repos that have a `.conductor/` folder. Copy it to `~/.claude/hooks/`, make it executable, and add it to `~/.claude/settings.json`:

```json
"hooks": {
  "SessionEnd": [{ "hooks": [{ "type": "command", "command": "~/.claude/hooks/conductor-session-log.sh", "timeout": 10 }] }]
}
```

The hook only lists files. Claude writes the summary in `index.md`.

Run the main session on Opus and start with `/conductor`.

## Controls

- `stop voice`, `stop build`, `stop crew`: turn off one part.
- `/conductor voice lite|full|ultra`: how terse replies are. lite keeps full sentences and drops filler, full is the default, ultra cuts to fragments. Every level keeps negations, numbers and code exact.
- `normal mode`: turn everything off.

Your project's own `CLAUDE.md`, `PROJECT.md` or `README.md` wins where it conflicts with the skill.

## Credits

Created and maintained by [Hamza Abu Ayyash](https://github.com/7mz410). Ideas adapted from:

- Harness design ideas from [epoptes](https://github.com/ramigb/epoptes) by Rami GB (MIT).
- Loop guard, repo facts and cost rules adapted from [TokenEconomizer](https://github.com/microsoft/TokenEconomizer) by Microsoft Research and UC Berkeley (Apache 2.0).
- Read/inferred claim tags and the saved repo map borrowed from [graphify](https://github.com/Graphify-Labs/graphify) by Graphify Labs (Apache 2.0); when its graph exists, the skill queries it.
- Terse voice rules, voice levels, answer-first and the `normal mode` switch, plus the check on agents' "found nothing" claims (from cavecrew), adapted from [caveman](https://github.com/JuliusBrussee/caveman) by Julius Brussee (Apache 2.0).
- Prose for other readers is routed through [humanizer](https://github.com/blader/humanizer) by Siqi Chen (MIT), installed separately.
- Coding rules, the review checklist and the `shortcut:` debt list adapted from [ponytail](https://github.com/DietrichGebert/ponytail) by Dietrich Gebert (MIT) and [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) by multica-ai (the skill file is marked MIT).

## License

MIT
