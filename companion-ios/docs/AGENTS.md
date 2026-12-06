# Agent assignment

Each module is given to one agent, chosen by the module's complexity. The complexity of each module is set in `tools/tasks/modules.py`; the per-module assignment is in `TASKS.md`.

## Tiers

| Complexity | Agent | Effort | Reviewer | Typical module |
|---|---|---|---|---|
| S | Haiku 5.5 (`claude-haiku-5-5`) | low | Sonnet | Scaffold, tokens, a notification, one intent file |
| M | Sonnet 5.5 (`claude-sonnet-5-5`) | medium | Opus | Domain rules with a clear spec, screens built from the design system, one adapter |
| L | Opus 5.5 (`claude-opus-5-5`) | high | Opus, in a fresh session | Ledger and sync logic, OAuth providers, persistence, anything with framework quirks |
| XL | Opus 5.5 (`claude-opus-5-5`) | max | Two independent Opus reviews plus a human | Code where one defect leaks data off the phone or acts in your name |

Fable is not used. Opus is the top tier; XL differs from L by maximum effort and stricter review, not by model. Edit `AGENTS` in `modules.py` to change any of this.

## How complexity is scored

Score each criterion 0 to 2 and add them up. The module is XL when the security criterion is 2, otherwise by total.

| Criterion | 0 | 1 | 2 |
|---|---|---|---|
| Rule ambiguity | Spec is exact | A few judgment calls | Heuristics, parsing, or fuzzy matching |
| State and concurrency | Pure functions | Some stored state | Idempotence, resume, sync, background work |
| Platform quirks | Plain Swift | Standard framework use | CloudKit limits, App Intents, Foundation Models, WidgetKit data sharing |
| External services | None | One read-only service | Auth plus network plus failure modes |
| Security blast radius | Nothing sensitive | Stores or reads sensitive data | A defect can send data off the device or act in your name |
| Breadth | One folder, few files | One package | Several packages or a public contract others rely on |

Total 0 to 3 is S, 4 to 6 is M, 7 to 9 is L, and 10 or more is also L. Only the security criterion creates an XL. Re-score a module if its scope changes, edit `modules.py`, and regenerate.

## Rules for every agent

- Work on one module only, on the branch from `tools/stack/start.sh <ID>`.
- Change only the files in the module's boundary. Run `tools/stack/check-boundary.sh <ID>` before pushing; it must pass.
- If the work needs a change outside the boundary, stop and report it. Do not widen the boundary yourself.
- Follow the plan's naming rules, design-system tokens and the component rules (44 pt targets, AX5, VoiceOver sentence, previews for every state, light and dark, Increase Contrast, Reduce Transparency).
- Write the module's scenarios as Swift Testing tests, named as readable sentences.
- Do not open a pull request unless the user asked for it. Do not merge, approve or resolve review threads.
- Never commit real emails, tokens, API keys or fixture data.

## Prompt template for the agent

```text
You are implementing module {ID} "{TITLE}" of the Companion iOS app.

Read first: docs/PLAN.md, the card for {ID} in docs/tasks/, and the cards of the modules it depends on.
Branch: {BRANCH} (base {BASE}). Start it with tools/stack/start.sh {ID}.

Do exactly the "In scope" list. Do not do anything in "Out of scope".
You may change only: {PATHS}
Done when every checkbox on the card is true and these scenarios pass: {SCENARIOS}.

Before you finish:
1. swift-format and swift test pass for the touched packages.
2. tools/stack/check-boundary.sh {ID} passes.
3. Fill in docs/PR_TEMPLATE.md in your final message: summary, what is out of scope, test evidence.
If you are blocked or need a change outside the boundary, stop and say what and why.
```

Start agents with the `claude` agent type and the model from the table. Use a separate worktree per agent when several run in parallel.

## Parallel work

Stacks with no path between them in the stack graph (`TASKS.md`) can run at the same time, each with its own agent. Inside a stack, modules go one after another because each branch is based on the previous one.

Review runs on the module's own diff only, because each PR's base is the previous PR in the stack. The reviewer uses the code-review skill at the effort level that matches the complexity, and checks the boundary, the scenarios on the card and the privacy rules in the plan.
