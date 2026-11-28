# claude-multi-account

在一台电脑上同时登录几个 Claude Code 账号：每个账号配一个命令（`cc1`、`cc2`、`cc3`），换账号就是换个命令，不用登出再登录；记忆文件 `CLAUDE.md` 和设置 `settings.json` 只留一份，几个账号都读它。

[English](README.md) | 简体中文

## 原理

Claude Code 把登录信息、设置和会话记录放在一个配置目录里，默认是 `~/.claude`；设置环境变量 `CLAUDE_CONFIG_DIR` 就会改用别的目录。每个账号用一个自己的目录，各自登录、互不影响；再用软链接让这些目录里的 `CLAUDE.md` 和 `settings.json` 指回 `~/.claude` 里原来那一份。

## 环境要求

- 已安装 Claude Code，终端里能直接运行 `claude`
- zsh（macOS 的默认 shell）。在 macOS 上测过。
- Windows：原理相同，但这里的命令是 zsh 写法，没有在 Windows 上测试过；WSL 里应该可以直接用，但同样没有测试过。

## 使用

全部命令在 [`commands.zsh`](commands.zsh)，一共三步：

**① 把下面三行加到 `~/.zshrc`，然后开一个新终端**

```zsh
alias cc1='env -u CLAUDE_CONFIG_DIR claude'
alias cc2='CLAUDE_CONFIG_DIR=~/.claude-2 claude'
alias cc3='CLAUDE_CONFIG_DIR=~/.claude-3 claude'
```

**② 在终端里运行一次**（不放进 `~/.zshrc`）：记忆文件和设置指向原来那一份；原来没有的先建上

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

**③ 敲 `cc2`，按提示登录账号 2；`cc3` 同理**

之后敲哪个命令，就用哪个账号；参数照常传，比如 `cc2 --resume`。`cc1` 是你原来的账号（`~/.claude`）。

- alias 只在交互式终端里生效；写脚本时直接用 `CLAUDE_CONFIG_DIR=~/.claude-2 claude`。
- 第 ② 步重复运行不会出错，已经存在的文件不会被覆盖。某个账号想用自己的 `settings.json`，先放好再运行。
- **加第四个账号**：照着加一行 `cc4`（目录 `~/.claude-4`），把 `~/.claude-4` 加进第 ② 步的目录列表再运行一次，开个新终端，敲 `cc4` 登录。
- 想共用更多东西（技能、代理、命令等），照第 ② 步的写法再加软链接。

## 检查

```zsh
zsh test/test.zsh
```

在临时目录里用一个假的 `claude` 把三步跑一遍，把每个命令拿到的配置目录和每个软链接的指向和预期对比，打印 `PASS` 或 `FAIL`；不碰你真实的配置。

## 卸载

1. 从 `~/.zshrc` 删掉 `cc1`、`cc2`、`cc3` 那三行，开个新终端。
2. 不再用的账号目录可以删掉，例如 `rm -rf ~/.claude-2`：这会删掉该账号的登录信息和它自己的会话记录；里面的 `CLAUDE.md`、`settings.json` 只是软链接，删掉不影响 `~/.claude` 里的原文件。

## 出处

`CLAUDE_CONFIG_DIR` 见 Claude Code 官方文档：[环境变量](https://code.claude.com/docs/en/env-vars)、[`.claude` 目录](https://code.claude.com/docs/en/claude-directory)。做法是作者自己日常在用的配置，整理后公开。

## 参与

欢迎提 issue 和 pull request；提交前请先跑一遍 `zsh test/test.zsh`。

## 许可证

代码：MIT（[`LICENSE`](LICENSE)）。文字：CC BY 4.0（[`LICENSE-docs`](LICENSE-docs)）。

## 免责声明

非 Anthropic 官方项目，与 Anthropic 无关联。这里只讲配置做法；账号怎么用，请按你所用服务的条款自行判断。命令运行前请先读一遍。
