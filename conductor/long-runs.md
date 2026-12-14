# long runs

State lives in `.conductor/` (or the project's planning folder), not the conversation.

| file | content | cap |
|---|---|---|
| `index.md` | the project entry file (see SKILL.md → Project index) | 60 lines |
| `goal.md` | signed-off summary | one screen |
| `backlog.md` | `- [ ] M1-3 what`; `[ ]` `[~]` `[x]` `[blocked: why]` `[cut]` | collapse old milestones |
| `handoff.md` | overwritten each stop: state, half-done work, next 3 tasks, gotchas | 25 lines |
| `progress.md` | one line per round or session (the hook appends too) | — |
| `decisions.md` | append-only `date · decision · why` | — |
| `lessons.md` | only mistakes that cost >1 fix round and can recur | 30 lines |
| `facts.md` | `- fact · seen N · last YYYY-MM-DD` (working command spellings, required env vars, flaky tests); contradicted → delete | 20 lines |

Cycle:
1. Orient: index, goal, handoff, current milestone, lessons, facts.
2. One round: 1–3 tasks through the crew loop.
3. Verify, tick backlog, append progress, overwrite handoff.
4. Stop after ~3 rounds or heavy context; a fresh session continues from the files.

- Approval items wait for the user while other work continues; nothing else can move → stop and say what you need.
- Behind schedule: cut at milestone level, record in `decisions.md`.
- Finish: all tasks closed, done checks pass once more, then a final report in `handoff.md` with exactly three sections, each a short list:
  - **Done:** what changed, with the done-check output line.
  - **Surprises:** what turned out different from the plan or the map (and update the index Map if structure changed).
  - **Open:** questions and follow-ups for the user, most important first, plus every `shortcut:` marker the work added (`git diff <start>.. | grep 'shortcut:'`).
