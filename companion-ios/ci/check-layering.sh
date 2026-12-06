#!/usr/bin/env bash
# Fail if any Packages/*/Package.swift depends on a package the layer table does not allow.
#
# Reads every `.package(path: "...")` in each manifest. The allowed table below is the one in
# the FND0 card and docs/PLAN.md. Test-only use of CompanionTestSupport cannot be told apart
# from product use at package level, so CompanionTestSupport is allowed everywhere except
# CompanionDomain (which must depend on nothing) and CompanionTestSupport itself.
#
# Usage: ci/check-layering.sh            (from anywhere; checks the repo this script lives in)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
[[ -d "$root/Packages" ]] || { echo "No Packages/ directory under $root" >&2; exit 2; }

exec python3 -I - "$root" <<'PY'
import glob
import os
import re
import sys

ALLOWED = {
    "CompanionDomain": set(),
    "CompanionDesignSystem": set(),
    "CompanionTestSupport": {"CompanionDomain"},
    "CompanionPersistence": {"CompanionDomain"},
    "CompanionAdapters": {"CompanionDomain"},
    "CompanionIntelligence": {"CompanionDomain"},
    "CompanionWidgets": {"CompanionDomain", "CompanionDesignSystem", "CompanionPersistence"},
    "CompanionIntents": {
        "CompanionDomain", "MealPlanningFeature", "RecipesFeature", "PantryFeature",
        "ShoppingFeature", "TodosFeature", "AgentFeature", "AssistantFeature",
    },
}
FEATURE_BASE = {"CompanionDomain", "CompanionDesignSystem"}
FEATURE_INTELLIGENCE = {"AgentFeature", "AssistantFeature", "InboxFeature", "RulesFeature",
                        "RecipesFeature", "MealPlanningFeature"}
FEATURES = {"MealPlanningFeature", "RecipesFeature", "PantryFeature", "ShoppingFeature", "InboxFeature",
            "RulesFeature", "TodosFeature", "AgentFeature", "AssistantFeature"}
for feature in FEATURES:
    ALLOWED[feature] = set(FEATURE_BASE) | ({"CompanionIntelligence"} if feature in FEATURE_INTELLIGENCE else set())

TEST_SUPPORT = "CompanionTestSupport"
EXPECTED = set(ALLOWED) | {TEST_SUPPORT}  # every package in the plan must exist
ALLOWED[TEST_SUPPORT] = {"CompanionDomain"}
for name in ALLOWED:
    if name not in ("CompanionDomain", TEST_SUPPORT):
        ALLOWED[name] = ALLOWED[name] | {TEST_SUPPORT}

root = sys.argv[1]
errors = []
found = {}
for manifest in sorted(glob.glob(os.path.join(root, "Packages", "*", "Package.swift"))):
    name = os.path.basename(os.path.dirname(manifest))
    found[name] = manifest
    with open(manifest, encoding="utf-8") as fh:
        text = fh.read()
    deps = set()
    for path in re.findall(r'\.package\(\s*path:\s*"([^"]+)"', text):
        deps.add(os.path.basename(os.path.normpath(path)))
    if name not in ALLOWED:
        errors.append(f"{name}: package is not in the layer table")
        continue
    for dep in sorted(deps - ALLOWED[name]):
        errors.append(f"{name} depends on {dep}, which the layer table does not allow")

for name in sorted(EXPECTED - set(found)):
    errors.append(f"{name}: package is in the layer table but has no Packages/{name}/Package.swift")

if errors:
    print("Layering check FAILED:", file=sys.stderr)
    for e in errors:
        print(f"  - {e}", file=sys.stderr)
    sys.exit(1)
print(f"Layering check passed: {len(found)} package manifests, all dependencies allowed.")
PY
