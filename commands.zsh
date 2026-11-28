# claude-multi-account
# https://github.com/PandaOpus/claude-multi-account

# 1) Add to ~/.zshrc, then open a new terminal
alias cc1='env -u CLAUDE_CONFIG_DIR claude'
alias cc2='CLAUDE_CONFIG_DIR=~/.claude-2 claude'
alias cc3='CLAUDE_CONFIG_DIR=~/.claude-3 claude'

# 2) Run once: share CLAUDE.md and settings.json
mkdir -p ~/.claude
touch ~/.claude/CLAUDE.md
if [ ! -e ~/.claude/settings.json ]; then
  echo '{}' > ~/.claude/settings.json
fi
for d in ~/.claude-2 ~/.claude-3; do
  mkdir -p "$d"
  for f in CLAUDE.md settings.json; do
    if [ ! -e "$d/$f" ] && [ ! -L "$d/$f" ]; then
      ln -s ~/.claude/"$f" "$d/$f"
    fi
  done
done

# 3) Type cc2 and sign in; same for cc3
