# Companion (iOS)

A personal iPhone app for meals, pantry, groceries, appointments and to-dos, built on Apple's frameworks with Claude as the intelligence. Source plan: [Kitchen & Life Companion — iOS Architecture and Design Plan](https://claude.ai/artifact/DfLLGiV83ciRfr5XdALjgA).

**Status:** planning. No Swift code yet. The first task is FND0 (repo scaffold). Nothing here has been compiled; this container has no Swift toolchain.

## Where things are

| Path | What |
|---|---|
| `TASKS.md` | The task list: 68 modules, 23 PR stacks, agent per module, scenario coverage |
| `docs/tasks/` | One card per module: scope, out of scope, done-when, boundary |
| `docs/PLAN.md` | The plan in one page, and the open points |
| `docs/PR_STACKS.md` | How the PR stacks work and how to merge them |
| `docs/AGENTS.md` | How complexity picks the agent, and the prompt to give it |
| `docs/boundaries.tsv` | Branch, base and allowed paths for every module |
| `tools/tasks/modules.py` | **The one place to edit the plan** |
| `tools/tasks/generate.py` | Validates the plan and regenerates `TASKS.md`, `docs/tasks/`, `docs/boundaries.tsv` |
| `tools/stack/` | `start.sh` creates a module's branch; `check-boundary.sh` enforces its boundary |

## Working on a module

```bash
python3 -I tools/tasks/generate.py --check   # plan is valid and docs are current
tools/stack/start.sh FND1                    # branch from the right base
# implement exactly what the card in docs/tasks/ says
tools/stack/check-boundary.sh FND1           # must pass before you push
```

## Editing the plan

Change `tools/tasks/modules.py`, then run `python3 -I tools/tasks/generate.py`. It refuses a plan with an unknown or backwards dependency, a stack over six PRs, two modules claiming the same path, or a scenario with no owner.

The project sits in a folder of the `Scripts` repository, so the CI workflow is staged under `ci/` (created by FND0) until the project moves to its own repository.
