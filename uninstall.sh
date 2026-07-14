#!/bin/zsh
# Remove the user-wide tabdriver skill and CLI symlinks created by install.sh.
# Only removes them if they are symlinks (i.e. ours) — never a real directory/file.
set -euo pipefail

removed=0
for target in "$HOME/.claude/skills/tabdriver" "$HOME/bin/tabdriver"; do
  if [[ -L $target ]]; then
    rm "$target"
    print "Removed $target"
    removed=1
  elif [[ -e $target ]]; then
    print -u2 "Skipping $target — exists but is not a symlink (not installed by install.sh)"
  fi
done

(( removed )) && print "Done." || print "Nothing to uninstall."
