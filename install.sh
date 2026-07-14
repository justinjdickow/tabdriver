#!/bin/zsh
# Install the tabdriver skill for the current user so every Claude Code session
# (any project) can use it. Symlinks the skill directory into ~/.claude/skills
# and the CLI into ~/bin if that's on your PATH.
set -euo pipefail

repo=${0:A:h}
skill_src="$repo/.claude/skills/tabdriver"
skill_dst="$HOME/.claude/skills/tabdriver"

mkdir -p "$HOME/.claude/skills"
if [[ -e $skill_dst && ! -L $skill_dst ]]; then
  print -u2 "Refusing to overwrite existing non-symlink $skill_dst"
  exit 1
fi
ln -sfn "$skill_src" "$skill_dst"
print "Skill installed: $skill_dst -> $skill_src"

if [[ -d $HOME/bin ]]; then
  ln -sfn "$skill_src/scripts/tabdriver" "$HOME/bin/tabdriver"
  print "CLI installed:   ~/bin/tabdriver"
else
  print "CLI available at: $skill_src/scripts/tabdriver (add to PATH if desired)"
fi

print "Done. New Claude Code sessions will pick up the 'tabdriver' skill."
