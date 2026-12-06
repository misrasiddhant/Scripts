#!/usr/bin/env bash
# Fail if the current branch changes any file outside its module's boundary.
#
# Usage: tools/stack/check-boundary.sh [MODULE_ID] [BASE_REF]
#   MODULE_ID  defaults to the module whose branch name matches HEAD
#   BASE_REF   defaults to the module's base branch from docs/boundaries.tsv
set -euo pipefail

project="$(cd "$(dirname "$0")/../.." && pwd)"
tsv="$project/docs/boundaries.tsv"
prefix="$(git -C "$project" rev-parse --show-prefix)"   # e.g. companion-ios/
current="$(git -C "$project" rev-parse --abbrev-ref HEAD)"
id="${1:-}"
base="${2:-}"

if [[ -n "$id" ]]; then
  row="$(awk -F'\t' -v id="$id" '$1 == id' "$tsv")"
else
  row="$(awk -F'\t' -v b="$current" '$3 == b' "$tsv")"
fi
if [[ -z "$row" ]]; then
  echo "No module found for ${id:-branch $current}. Pass a module id, e.g. FND2." >&2
  exit 2
fi

IFS=$'\t' read -r id stack branch default_base globs <<<"$row"
base="${base:-$default_base}"
# STACK_ROOT overrides the default branch until the project is merged into it.
[[ "$base" == "master" ]] && base="${STACK_ROOT:-master}"

base_ref=""
for candidate in "$base" "origin/$base"; do
  if git -C "$project" rev-parse --verify --quiet "$candidate^{commit}" >/dev/null; then
    base_ref="$candidate"
    break
  fi
done
if [[ -z "$base_ref" ]]; then
  echo "Base '$base' not found locally or on origin. Fetch it, or pass BASE_REF." >&2
  exit 2
fi

merge_base="$(git -C "$project" merge-base HEAD "$base_ref")"
IFS=';' read -r -a patterns <<<"$globs"
violations=()
count=0
while IFS= read -r file; do
  [[ -z "$file" ]] && continue
  count=$((count + 1))
  if [[ -n "$prefix" && "$file" != "$prefix"* ]]; then
    violations+=("$file  (outside companion-ios/)")
    continue
  fi
  rel="${file#"$prefix"}"
  ok=false
  for pattern in "${patterns[@]}"; do
    # In [[ ]], * also matches '/', so '**' behaves as expected.
    # shellcheck disable=SC2053
    if [[ "$rel" == $pattern ]]; then ok=true; break; fi
  done
  $ok || violations+=("$rel")
done < <(git -C "$project" diff --name-only "$merge_base" HEAD)

if (( ${#violations[@]} )); then
  echo "Boundary check FAILED for $id (stack $stack, base $base_ref):" >&2
  printf '  - %s\n' "${violations[@]}" >&2
  echo "Allowed: ${globs//;/, }" >&2
  echo "If the change is needed, split it into the owning module or update tools/tasks/modules.py in its own PR." >&2
  exit 1
fi
echo "Boundary check passed for $id: $count changed file(s), all inside the module boundary."
