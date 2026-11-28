#!/bin/zsh
# Tests commands.zsh (or the file given as the first argument) in a temporary HOME with a fake `claude`
# that only prints the CLAUDE_CONFIG_DIR and arguments it receives. Your real config is never touched.
# Cases:
#   have = ~/.claude already has a memory file and settings; account 3 already has its own settings.json (must be kept)
#   none = ~/.claude is empty (step 2 creates the files first, so no link points to nothing)
# The commands are sourced twice to check that re-running step 2 is safe.
set -eu
CMDS=${1:-${0:A:h}/../commands.zsh}; CMDS=${CMDS:A}
fail=0

expect_have='dir=<unset> args=--resume
dir=~/.claude-2 args=
dir=~/.claude-3 args=-p hi
.claude-2/CLAUDE.md -> ~/.claude/CLAUDE.md content: [- Start every answer with a panda emoji.]
.claude-2/settings.json -> ~/.claude/settings.json content: [{"theme":"dark"}]
.claude-3/CLAUDE.md -> ~/.claude/CLAUDE.md content: [- Start every answer with a panda emoji.]
.claude-3/settings.json own file: [mine]'

expect_none='dir=<unset> args=--resume
dir=~/.claude-2 args=
dir=~/.claude-3 args=-p hi
.claude-2/CLAUDE.md -> ~/.claude/CLAUDE.md content: []
.claude-2/settings.json -> ~/.claude/settings.json content: [{}]
.claude-3/CLAUDE.md -> ~/.claude/CLAUDE.md content: []
.claude-3/settings.json -> ~/.claude/settings.json content: [{}]'

for CASE in have none; do
  T=$(mktemp -d); mkdir -p $T/bin $T/home
  print -r -- '#!/bin/sh
echo "dir=${CLAUDE_CONFIG_DIR:-<unset>} args=$*"' > $T/bin/claude; chmod +x $T/bin/claude
  if [[ $CASE == have ]]; then
    mkdir -p $T/home/.claude $T/home/.claude-3
    echo '- Start every answer with a panda emoji.' > $T/home/.claude/CLAUDE.md
    echo '{"theme":"dark"}' > $T/home/.claude/settings.json
    echo mine > $T/home/.claude-3/settings.json
  fi
  got=$(env -i PATH=$T/bin:/usr/bin:/bin HOME=$T/home CLAUDE_CONFIG_DIR=/should/be/ignored zsh -f -c "
    source $CMDS; source $CMDS
    eval 'cc1 --resume'; eval cc2; eval 'cc3 -p hi'  # eval: resolved at run time, so an alias version works too
    for d in ~/.claude-2 ~/.claude-3; do for f in CLAUDE.md settings.json; do
      if [ -L \$d/\$f ]; then echo \"\${d#\$HOME/}/\$f -> \$(readlink \$d/\$f | sed s#\$HOME#~#) content: [\$(cat \$d/\$f)]\"
      else echo \"\${d#\$HOME/}/\$f own file: [\$(cat \$d/\$f)]\"; fi
    done; done" 2>&1 | sed "s#$T/home#~#g")
  rm -rf $T
  want=${(P)${:-expect_$CASE}}
  if [[ "$got" == "$want" ]]; then echo "PASS $CASE"
  else
    echo "FAIL $CASE"; diff <(print -r -- "$want") <(print -r -- "$got") || true; fail=1
  fi
done
exit $fail
