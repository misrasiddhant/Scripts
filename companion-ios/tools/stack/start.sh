#!/usr/bin/env bash
# Create the branch for a module, based on the previous PR in its stack
# (or the default branch for the first PR in a stack).
#
# Usage: tools/stack/start.sh MODULE_ID
set -euo pipefail

project="$(cd "$(dirname "$0")/../.." && pwd)"
tsv="$project/docs/boundaries.tsv"
id="${1:?Usage: tools/stack/start.sh MODULE_ID (for example FND2)}"

row="$(awk -F'\t' -v id="$id" '$1 == id' "$tsv")"
[[ -n "$row" ]] || { echo "Unknown module $id" >&2; exit 2; }
IFS=$'\t' read -r id stack branch base globs <<<"$row"
# STACK_ROOT overrides the default branch until the project is merged into it.
[[ "$base" == "master" ]] && base="${STACK_ROOT:-master}"

if git -C "$project" rev-parse --verify --quiet "$branch^{commit}" >/dev/null; then
  echo "Branch $branch already exists." >&2
  exit 1
fi

source_ref=""
for candidate in "$base" "origin/$base"; do
  if git -C "$project" rev-parse --verify --quiet "$candidate^{commit}" >/dev/null; then
    source_ref="$candidate"
    break
  fi
done
[[ -n "$source_ref" ]] || {
  echo "Base '$base' does not exist yet. Start the previous module in stack $stack first." >&2
  exit 1
}

# Only the first PR in a stack branches from the default branch, so its stack dependencies must be merged.
if [[ "$base" == "master" ]]; then
  echo "First PR in stack $stack: make sure every stack it depends on is merged (see TASKS.md)."
fi

git -C "$project" switch -c "$branch" "$source_ref"
echo "On $branch (from $source_ref)."
echo "Boundary: ${globs//;/, }"
echo "Card: grep -n '^### $id ' docs/tasks/*.md"
echo "Before pushing: tools/stack/check-boundary.sh $id"
