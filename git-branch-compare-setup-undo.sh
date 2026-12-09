#!/usr/bin/env bash
# remove-branch-compare.sh
# Reverses git-branch-compare-setup.sh: deletes git-branch-compare.html,
# git-branch-compare.php and add-all.sh from the current directory and removes
# their entries from .gitignore. Files that don't exist are skipped.
#
# Usage: bash remove-branch-compare.sh
set -euo pipefail

FILES=("git-branch-compare.html" "git-branch-compare.php" "add-all.sh")

# ---------------------------------------------------------------- delete files
for f in "${FILES[@]}"; do
  if [ -f "$f" ]; then
    rm -f -- "$f"
    echo "Deleted $f"
  else
    echo "$f not found (skipped)"
  fi
done

# ---------------------------------------------------------------- clean .gitignore
if [ -f .gitignore ]; then
  tmp="$(mktemp)"
  trap 'rm -f "$tmp"' EXIT

  # Build one -e pattern per file so every entry in FILES is removed.
  args=()
  for f in "${FILES[@]}"; do args+=(-e "$f"); done

  # Copy every line except the exact matches; grep exits 1 when nothing is
  # output (e.g. the file only contained our entries), so tolerate that.
  grep -vxF "${args[@]}" .gitignore > "$tmp" || true

  if cmp -s .gitignore "$tmp"; then
    echo ".gitignore had no matching entries (unchanged)"
  else
    cat "$tmp" > .gitignore   # keeps the original file's permissions
    echo "Removed entries from .gitignore"
  fi
else
  echo "No .gitignore found (skipped)"
fi