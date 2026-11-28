# Changelog

## 1.0.0 - 2026-11-28

- One command per account (`cc1`, `cc2`, `cc3`) via `CLAUDE_CONFIG_DIR`.
- One-time setup that symlinks `CLAUDE.md` and `settings.json` back to `~/.claude`; safe to re-run, never overwrites existing files.
- Self-checking test (`zsh test/test.zsh`) with a fake `claude` in a temporary home.
