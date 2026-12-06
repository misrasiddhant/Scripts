# PR stacks

## The rules

1. **One module, one PR.** The module list is `TASKS.md`. A PR has one purpose and one boundary.
2. **The boundary is enforced.** `docs/boundaries.tsv` lists the paths each PR may change. `tools/stack/check-boundary.sh` fails the PR if anything else changes, including files outside `companion-ios/`.
3. **Common first.** Phase 0 stacks (0A core, 0B design system, 0C platform) merge before any feature stack starts. Domain types, units, persistence, tokens, shared components, the app shell, the Reminders adapter and the widget foundation are all built once, there.
4. **Then one feature at a time.** A feature stack holds that feature's logic first, then its screens. A feature never edits another feature's folder. Where two features meet, the earlier one leaves a named slot and the later one fills it (for example, the To-dos tab leaves a slot that Suggestions fills).
5. **Components ship with the feature that needs them.** Only shared components live in Phase 0. MacroRing arrives with nutrition, MealCard with the meal plan, SuggestionCard with suggestions, and so on, each under its own folder in the design system package.
6. **Stacks run in parallel when the graph allows.** A stack may start once every stack it points to in the graph has merged.
7. **Logic before screens.** A reviewer reads the rules and their tests in one PR, and the screens in the next.

## Branches

`stack/<stack>/<position>-<module>-<slug>`, for example `stack/1D/01-kit7-pantry-ledger-and-cooked-deduction`.

- The first PR in a stack has the default branch (`master`) as its base. Until the project itself is merged into `master`, set `STACK_ROOT=<branch holding the project>` for `start.sh` and `check-boundary.sh`.
- Every later PR has the previous branch in its stack as its base.
- `tools/stack/start.sh KIT7` creates the right branch from the right base.

## Day to day

```bash
tools/stack/start.sh FND2            # branch from the previous PR in the stack
# ... implement the module ...
tools/stack/check-boundary.sh FND2   # must pass
git push -u origin stack/0A/03-fnd2-kitchen-domain-entities
```

Create the pull request with its base set to the previous branch. In this environment use the REST API:

```bash
gh api repos/<owner>/<repo>/pulls \
  -f title="FND2: Kitchen domain entities" \
  -f head="stack/0A/03-fnd2-kitchen-domain-entities" \
  -f base="stack/0A/02-fnd1-quantity-and-unit-conversion" \
  -f body="$(cat pr-body.md)"
```

## Merging a stack

Merge from the bottom up.

1. Merge the first PR into `master`.
2. Retarget the next PR's base to `master`. If GitHub deleted the merged branch it does this automatically.
3. If the first PR was squash-merged, move the rest of the stack onto the new `master` before merging the next PR:

   ```bash
   git rebase --onto master <old-base-branch> <this-branch>
   git push --force-with-lease
   ```

4. Repeat up the stack.

Only rewrite branches that belong to your own stack. If a branch has commits you did not make, merge instead of rebasing.

## Changes that cross a boundary

- **A fix in a lower PR** goes on that PR's branch, then rebase the branches above it.
- **A fix in a module that already merged** goes in its own small PR touching only that module's boundary.
- **A boundary that is wrong** is changed in `tools/tasks/modules.py` in its own PR, then `python3 -I tools/tasks/generate.py` regenerates the docs. CI runs `generate.py --check`.

## Database schema

Each feature adds its own schema step (`V2_Todos`, `V3_Inbox`, and so on) in its own persistence folder. The migration plan (`Kitchen/Schema/CompanionMigrationPlan.swift`, created by FND4) lists steps in merge order. It is the one shared file in the project: the modules that add a schema step (TDO0, INB1, RUL0, AGT0) may each append one line to it, and their boundaries include it. If two parallel stacks both add a step, whichever merges second renumbers its step when it rebases.

## Definition of done for every PR

- [ ] Only the module's boundary changed (`check-boundary.sh` passes)
- [ ] Every checkbox on the module's card is true
- [ ] The module's scenarios exist as Swift Testing tests and pass
- [ ] Components: every state has a preview; they pass the accessibility harness (AX5, dark, Increase Contrast, Reduce Transparency, Reduce Motion)
- [ ] No literal sizes, colours or fonts outside the design tokens
- [ ] Names follow the plan's naming rules; `swift-format` is clean
- [ ] No message text, tokens, keys or real fixtures in the diff
- [ ] PR description filled in from `docs/PR_TEMPLATE.md`
