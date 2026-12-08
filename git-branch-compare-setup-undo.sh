#!/usr/bin/env bash
# remove-branch-compare.sh
# Reverses setup-branch-compare.sh: deletes git-branch-compare.html and
# git-branch-compare.php from the current directory and removes their
# entries from .gitignore.
#
# Usage: bash remove-branch-compare.sh
set -euo pipefail

FILES=("git-branch-compare.html" "git-branch-compare.php")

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

  # Copy every line except the exact matches; grep exits 1 when nothing is
  # output (e.g. the file only contained our entries), so tolerate that.
  grep -vxF -e "${FILES[0]}" -e "${FILES[1]}" .gitignore > "$tmp" || true

  if cmp -s .gitignore "$tmp"; then
    echo ".gitignore had no matching entries (unchanged)"
  else
    cat "$tmp" > .gitignore   # keeps the original file's permissions
    echo "Removed entries from .gitignore"
  fi
else
  echo "No .gitignore found (skipped)"
fi