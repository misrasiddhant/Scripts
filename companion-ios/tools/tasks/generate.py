#!/usr/bin/env python3
"""Validate modules.py and generate TASKS.md, docs/tasks/*.md and docs/boundaries.tsv.

Usage: python3 -I tools/tasks/generate.py [--check]
--check validates and verifies the generated files are up to date (for CI).
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import modules as plan  # noqa: E402

MODS = {m["id"]: m for m in plan.MODULES}
MAX_STACK_SIZE = 6
DEFAULT_BASE = "master"


def slug(text):
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")[:40]


def validate():
    errors = []
    if len(MODS) != len(plan.MODULES):
        errors.append("duplicate module ids")
    order = {m["id"]: i for i, m in enumerate(plan.MODULES)}
    stack_members = defaultdict(list)
    for m in plan.MODULES:
        stack_members[m["stack"]].append(m["id"])
        if m["stack"] not in plan.STACKS:
            errors.append(f'{m["id"]}: unknown stack {m["stack"]}')
        if m["cx"] not in plan.AGENTS:
            errors.append(f'{m["id"]}: unknown complexity {m["cx"]}')
        for d in m["deps"]:
            if d not in MODS:
                errors.append(f'{m["id"]}: unknown dependency {d}')
            elif order[d] >= order[m["id"]]:
                errors.append(f'{m["id"]}: dependency {d} is listed after it')
            elif MODS[d]["stack"] == m["stack"] and stack_members[m["stack"]].index(d) > len(stack_members[m["stack"]]) - 1:
                errors.append(f'{m["id"]}: dependency {d} not earlier in stack')
        if not m["scope"] or not m["done"]:
            errors.append(f'{m["id"]}: needs scope and done-when')
    for s, members in stack_members.items():
        if len(members) > MAX_STACK_SIZE:
            errors.append(f"stack {s} has {len(members)} PRs (max {MAX_STACK_SIZE})")
    for s in plan.STACKS:
        if s not in stack_members:
            errors.append(f"stack {s} has no modules")
    # stack-level dependencies must be acyclic and respect phase order
    sdeps = stack_deps()
    for s, ds in sdeps.items():
        for d in ds:
            if d >= s and not (d[0] < s[0] or (d[0] == s[0] and d < s)):
                errors.append(f"stack {s} depends on later stack {d}")
    # every scenario is owned; no unknown scenario ids
    known = {x for xs in plan.SCENARIOS.values() for x in xs}
    owned = defaultdict(list)
    for m in plan.MODULES:
        for sc in m["scen"]:
            if sc not in known:
                errors.append(f'{m["id"]}: unknown scenario {sc}')
            owned[sc].append(m["id"])
    for sc in sorted(known - set(owned)):
        errors.append(f"scenario {sc} has no owning module")
    if len(known) != 82:
        errors.append(f"expected 82 scenarios, found {len(known)}")
    # boundaries must not overlap
    seen = {}
    for m in plan.MODULES:
        for p in m["paths"]:
            if p in seen and p != "docs/release/**" and p not in plan.SHARED_PATHS:
                errors.append(f'path {p} claimed by {seen[p]} and {m["id"]}')
            seen[p] = m["id"]
    return errors, owned


def stack_deps():
    out = defaultdict(set)
    for m in plan.MODULES:
        for d in m["deps"]:
            ds = MODS[d]["stack"]
            if ds != m["stack"]:
                out[m["stack"]].add(ds)
    for s in plan.STACKS:
        out.setdefault(s, set())
    return out


def reachable(s, sd, seen=None):
    seen = set() if seen is None else seen
    for d in sd[s]:
        if d not in seen:
            seen.add(d)
            reachable(d, sd, seen)
    return seen


def reduce_edges(ds, sd):
    """Drop edges already implied through another dependency (transitive reduction)."""
    return {d for d in ds if not any(d in reachable(o, sd) for o in ds if o != d)}


def stack_list(stack):
    return [m for m in plan.MODULES if m["stack"] == stack]


def branch(m):
    pos = [x["id"] for x in stack_list(m["stack"])].index(m["id"]) + 1
    return f'stack/{m["stack"]}/{pos:02d}-{m["id"].lower()}-{slug(m["title"])}'


def base_of(m):
    members = stack_list(m["stack"])
    i = [x["id"] for x in members].index(m["id"])
    return DEFAULT_BASE if i == 0 else branch(members[i - 1])


def agent_label(cx):
    a = plan.AGENTS[cx]
    return f'{a["model"]}'


def gen_boundaries():
    lines = ["# id\tstack\tbranch\tbase\tallowed paths (semicolon separated, relative to companion-ios/)"]
    for m in plan.MODULES:
        lines.append("\t".join([m["id"], m["stack"], branch(m), base_of(m), ";".join(m["paths"])]))
    return "\n".join(lines) + "\n"


def card(m, owned):
    a = plan.AGENTS[m["cx"]]
    out = [f'### {m["id"]} — {m["title"]}', ""]
    out.append(f'| Stack | Complexity | Agent | Reviewer | Depends on |')
    out.append('|---|---|---|---|---|')
    deps = ", ".join(m["deps"]) or "none"
    out.append(f'| {m["stack"]} (PR {[x["id"] for x in stack_list(m["stack"])].index(m["id"]) + 1} of {len(stack_list(m["stack"]))}) | {m["cx"]} | `{a["model"]}` ({a["id"]}, effort {a["effort"]}) | {a["reviewer"]} | {deps} |')
    out.append("")
    out.append(f'Branch `{branch(m)}`, base `{base_of(m)}`.')
    out.append("")
    out.append("**In scope**")
    out += [f"- {s}" for s in m["scope"]]
    out.append("")
    out.append("**Out of scope**")
    out += [f"- {s}" for s in m["out"]]
    out.append("")
    out.append("**Done when**")
    out += [f"- [ ] {s}" for s in m["done"]]
    if m["scen"]:
        out.append(f'- [ ] Scenarios pass: {", ".join(m["scen"])}')
    out.append("")
    out.append("**Boundary** (the PR may change only these paths)")
    out += [f"- `{p}`" for p in m["paths"]]
    out.append("")
    return "\n".join(out)


def gen_phase_files(owned):
    files = {}
    for ph, title in plan.PHASES.items():
        stacks = [s for s in plan.STACKS if s[0] == ph]
        body = [f"# Phase {ph}: {title}", "", "_Generated by tools/tasks/generate.py. Edit tools/tasks/modules.py instead._", ""]
        for s in stacks:
            ds = sorted(stack_deps()[s])
            body.append(f"## Stack {s}: {plan.STACKS[s]}")
            body.append("")
            body.append(f'Starts after: {", ".join(ds) if ds else "nothing (branches from the default branch)"}. PRs in order: {" → ".join(m["id"] for m in stack_list(s))}.')
            body.append("")
            for m in stack_list(s):
                body.append(card(m, owned))
        name = f"phase-{ph}-{slug(title)}.md"
        files[f"docs/tasks/{name}"] = "\n".join(body)
    return files


def gen_tasks_md(owned):
    sd = stack_deps()
    out = ["# Companion task list", "",
           "_Generated by tools/tasks/generate.py from tools/tasks/modules.py. Do not edit by hand._", "",
           "One module is one PR. PRs are stacked in the order below; common modules land first, then one feature at a time. "
           "Each PR can touch only its boundary (`docs/boundaries.tsv`, enforced by `tools/stack/check-boundary.sh`).", ""]
    cnt = defaultdict(int)
    for m in plan.MODULES:
        cnt[m["cx"]] += 1
    out += ["## Agent assignment at a glance", "",
            "| Complexity | Agent | Effort | Reviewer | Modules |", "|---|---|---|---|---|"]
    for cx, a in plan.AGENTS.items():
        out.append(f'| {cx} | `{a["model"]}` ({a["id"]}) | {a["effort"]} | {a["reviewer"]} | {cnt[cx]} |')
    out += ["", f"Total: {len(plan.MODULES)} modules in {len(plan.STACKS)} stacks. How complexity is scored: `docs/AGENTS.md`.", "",
            "## Stack order", "", "```mermaid", "graph LR"]
    for s in plan.STACKS:
        out.append(f'  S{s}["{s}: {plan.STACKS[s]}"]')
    for s, ds in sd.items():
        for d in sorted(reduce_edges(ds, sd)):
            out.append(f"  S{d} --> S{s}")
    out += ["```", "",
            "A stack starts only when every stack it depends on has merged. Stacks with no path between them can be built in parallel.", ""]
    for ph, title in plan.PHASES.items():
        out.append(f"## Phase {ph}: {title}")
        out.append("")
        for s in [x for x in plan.STACKS if x[0] == ph]:
            ds = sorted(sd[s])
            out.append(f'### Stack {s}: {plan.STACKS[s]}')
            out.append(f'After: {", ".join(ds) if ds else "—"}')
            out.append("")
            out.append("| # | Module | Task | Cx | Agent | Depends on | Scenarios |")
            out.append("|---|---|---|---|---|---|---|")
            for i, m in enumerate(stack_list(s), 1):
                out.append(f'| {i} | {m["id"]} | {m["title"]} | {m["cx"]} | {agent_label(m["cx"])} | {", ".join(m["deps"]) or "—"} | {", ".join(m["scen"]) or "—"} |')
            out.append("")
        fname = f"phase-{ph}-{slug(title)}.md"
        out.append(f"Detail: `docs/tasks/{fname}`")
        out.append("")
    out += ["## Scenario coverage", "", "Every one of the 82 scenarios has at least one owning module.", "",
            "| Area | Scenario | Owning modules |", "|---|---|---|"]
    for area, ids in plan.SCENARIOS.items():
        for sc in ids:
            out.append(f'| {area} | {sc} | {", ".join(owned[sc])} |')
    out.append("")
    return "\n".join(out)


def main():
    errors, owned = validate()
    if errors:
        print("Plan is invalid:")
        for e in errors:
            print(" -", e)
        sys.exit(1)
    outputs = {"TASKS.md": gen_tasks_md(owned), "docs/boundaries.tsv": gen_boundaries()}
    outputs.update(gen_phase_files(owned))
    if "--check" in sys.argv:
        stale = [p for p, c in outputs.items() if not (ROOT / p).exists() or (ROOT / p).read_text() != c]
        if stale:
            print("Out of date, run generate.py:", *stale, sep="\n - ")
            sys.exit(1)
        print("Plan valid and generated files are up to date.")
        return
    for p, c in outputs.items():
        f = ROOT / p
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(c)
    print(f"Plan valid: {len(plan.MODULES)} modules, {len(plan.STACKS)} stacks, "
          f"{sum(len(v) for v in plan.SCENARIOS.values())} scenarios covered. Wrote {len(outputs)} files.")


if __name__ == "__main__":
    main()
