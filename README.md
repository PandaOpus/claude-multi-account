# claude-multi-account

Stay signed in to several Claude Code accounts on one machine: one command per account (`cc1`, `cc2`, `cc3`). Switching accounts means typing a different command, not logging out and back in. Your memory file `CLAUDE.md` and `settings.json` stay in one place, and every account reads them.

English | [简体中文](README.zh-CN.md)

## How it works

Claude Code keeps sign-in, settings and session history in a config directory, `~/.claude` by default. Setting the `CLAUDE_CONFIG_DIR` environment variable makes it use another directory instead. Each account gets its own directory, so each one signs in separately. Symlinks then point that directory's `CLAUDE.md` and `settings.json` back to the originals in `~/.claude`.

## Requirements

- Claude Code installed, with `claude` on your `PATH`
- zsh (the default shell on macOS). Tested on macOS.
- Windows: the same idea works, but these commands are written for zsh and haven't been tested on Windows. Inside WSL they should work as they are, though that hasn't been tested either.

## Usage

All commands are in [`commands.zsh`](commands.zsh). Three steps:

**1. Add these three lines to `~/.zshrc`, then open a new terminal**

```zsh
alias cc1='env -u CLAUDE_CONFIG_DIR claude'
alias cc2='CLAUDE_CONFIG_DIR=~/.claude-2 claude'
alias cc3='CLAUDE_CONFIG_DIR=~/.claude-3 claude'
```

**2. Run this once in a terminal** (not in `~/.zshrc`). It points the memory file and settings back to the original copy, creating them first if they don't exist yet.

```zsh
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
```

**3. Type `cc2` and sign in to account 2 when prompted; same for `cc3`**

From then on, the command you type decides the account. Arguments pass through as usual, e.g. `cc2 --resume`. `cc1` is your original account (`~/.claude`).

- The aliases work in interactive shells. In a script, call `CLAUDE_CONFIG_DIR=~/.claude-2 claude` directly.
- Step 2 is safe to re-run and never overwrites existing files. If one account should keep its own `settings.json`, put it in place before running step 2.
- **Adding a fourth account:** add a `cc4` line (directory `~/.claude-4`), add `~/.claude-4` to the list in step 2 and run it again, open a new terminal, and type `cc4` to sign in.
- To share more (skills, agents, commands), add more symlinks the same way as step 2.

## Test

```zsh
zsh test/test.zsh
```

Runs all three steps in a temporary home directory against a fake `claude`, compares where each command and link points with the expected result, and prints `PASS` or `FAIL`. Your real config is never touched.

## Uninstall

1. Remove the `cc1`, `cc2` and `cc3` lines from `~/.zshrc` and open a new terminal.
2. Delete account directories you no longer need, e.g. `rm -rf ~/.claude-2`. This removes that account's sign-in and its own session history. The `CLAUDE.md` and `settings.json` inside are only symlinks, so the originals in `~/.claude` stay.

## Sources

`CLAUDE_CONFIG_DIR` is described in the official Claude Code docs: [environment variables](https://code.claude.com/docs/en/env-vars) and [the `.claude` directory](https://code.claude.com/docs/en/claude-directory). The setup is the author's own daily configuration, cleaned up for sharing.

## Contributing

Issues and pull requests are welcome. Please run `zsh test/test.zsh` before opening a pull request.

## License

Code: MIT ([`LICENSE`](LICENSE)). Text: CC BY 4.0 ([`LICENSE-docs`](LICENSE-docs)).

## Disclaimer

Not an official Anthropic project and not affiliated with Anthropic. This only describes a configuration; how you use your accounts is up to you under the terms of the service you use. Read the commands before running them.
