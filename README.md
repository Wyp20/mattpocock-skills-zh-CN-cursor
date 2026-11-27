# Cursor 简体中文 Skills

这是一组给 [Cursor](https://cursor.com/docs/skills) 用的简体中文 agent skills。每个 skill 是一个目录，里面有 `SKILL.md`。Cursor 递归查找 `SKILL.md`，skill 的名字是包含该文件的目录名，例如 `tdd`、`triage`。

这些 skill 用来做日常工程，而不是把整套流程交给一个大框架。它们小，可以改，也可以拆开用。

## 和两个来源的关系

- 英文上游是 Matt Pocock 的 [mattpocock/skills](https://github.com/mattpocock/skills)，MIT 许可证。本仓库跟踪的上游提交是 [`6f7f783`](https://github.com/mattpocock/skills/commit/6f7f7831a625f040a8e06a0e7954826b87ce775a)（2026-11-25）。`LICENSE` 保留上游版权声明。
- 简体中文参考是第三方仓库 [vinvcn/mattpocock-skills-zh-CN](https://github.com/vinvcn/mattpocock-skills-zh-CN)。它同步到的上游提交是 `mattpocock/skills@d1478fc`。相对这个基线没有改动的正文，沿用该仓库的译文，并把代码块换回当前上游的原文。
- 上游在 `d1478fc` 之后改过的文件，按当前上游重译，不沿用过期译文。包括 `implement-spec`、`chief-of-staff`、`domain-modeling/GLOSSARY-FORMAT.md`、`skills/in-progress/README.md`，以及当时还不存在的 `software-factory`。
- 本仓库不是 Matt Pocock 或 vinvcn 的官方项目。没有加入上游不存在的 skill。

命令、代码、路径、标识符和工具名保持原文。说明文字是简体中文。`description` 写明何时使用该 skill。

## 为 Cursor 做的适配

上游面向多种 agent，其中有只在 Claude Code 里有效的步骤。本仓库改的是这些步骤，好让 skill 在 Cursor 里能执行：

- 跨 skill 调用写成「读取并遵循 skill `<name>`」。Cursor 没有名为 Skill 的工具。
- `git-guardrails-claude-code` 安装 Cursor 的 `beforeShellExecution` hook（`.cursor/hooks.json` 或 `~/.cursor/hooks.json`），不安装 Claude Code 的 `PreToolUse`。目录名仍用上游的名字。
- `claude-handoff` 用 Cursor CLI 的 `agent -p` 在后台启动一个新 agent。Cursor 没有 `claude --bg` 或 `claude agents`。目录名仍用上游的名字。
- `setup-matt-pocock-skills` 和 `setup-ts-deep-modules` 把仓库说明写进 `AGENTS.md`。Cursor 读的是这个文件。
- 标成 user-invoked 的 skill 使用 `disable-model-invocation: true`。在 Cursor 里输入 `/skill-name` 才会用到它们。
- 各 skill 目录里的 `agents/openai.yaml` 是上游给 Codex 的元数据，原样保留。Cursor 不读这些文件。

`software-factory` 的调查里仍然列出 Claude Code、Codex 和其他产品。那是在比较外部产品，不是让 Cursor 去调用 Claude Code。

## 安装到 Cursor 的用户 skills 目录

用户级目录是 `~/.cursor/skills/`。Cursor 也会读取 `~/.agents/skills/`，但下面的步骤安装到 `~/.cursor/skills/`。不要把文件装进本说明作者的电脑；在你自己的机器上执行。

```bash
git clone https://github.com/Wyp20/mattpocock-skills-zh-CN-cursor.git
mkdir -p ~/.cursor/skills
cp -a mattpocock-skills-zh-CN-cursor/skills/. ~/.cursor/skills/
```

分类子目录可以保留。Cursor 会向下找到每一个 `SKILL.md`，skill 名是直接包含 `SKILL.md` 的那一层目录。

只装一个 skill 时，把它的目录复制到 `~/.cursor/skills/` 下面，例如：

```bash
mkdir -p ~/.cursor/skills/tdd
cp -a mattpocock-skills-zh-CN-cursor/skills/engineering/tdd/. ~/.cursor/skills/tdd/
```

然后新开一个 Agent 聊天，或重新打开 Cursor。在侧边栏打开 Customize → Skills，确认名字出现在列表里。在 Agent 聊天输入 `/`，可以按名字调用，例如 `/tdd`、`/triage`。

`disable-model-invocation: true` 的 skill 不会被自动套用，只有你输入 `/skill-name` 时才会进入上下文。其余 skill 由 agent 根据 `description` 判断要不要使用。

这些文件只在你本机的 `~/.cursor/skills/` 里。要让你自己发起的 Cloud Agent 也能用，在 Cursor 里打开 Settings → Agents，在 Context and Tools 下打开 Sync Skills for Cloud Agents。同步的是 `~/.cursor/skills/`，不是项目里的副本。

项目内而不是用户级时，把同样的目录复制到仓库的 `.cursor/skills/`。那一份只对该项目生效，并且可以提交。

`npx skills add` 通常写入 `.agents/skills/` 或 `~/.agents/skills/`，不是 `~/.cursor/skills/`。要进用户 skills 目录，用上面的 `cp`。
