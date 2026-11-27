---
name: git-guardrails-claude-code
description: "设置 Cursor hooks，在危险 git 命令（push、reset --hard、clean、branch -D 等）执行前阻止它们。适用于用户想防止破坏性 git 操作、添加 git safety hooks，或在 Cursor 里阻止 git push / reset 时。"
---

# 设置 Git Guardrails

安装一个 `beforeShellExecution` hook，在 Cursor 执行危险 git 命令之前拦截并阻止它们。

目录名仍是上游的 `git-guardrails-claude-code`。hook 写入 Cursor 的 `hooks.json`，不写入 Claude Code 的 `.claude/settings.json`。

## 会阻止什么

- `git push`（包括 `--force` 等所有变体）
- `git reset --hard`
- `git clean -f` / `git clean -fd`
- `git branch -D`
- `git checkout .` / `git restore .`

被阻止时，agent 会收到一条 BLOCKED 消息，说明用户没有授权它执行这些命令。

脚本依赖 `jq`。先确认 `jq` 在 PATH 里；没有的话，hook 只能对原始输入做粗匹配。

## 步骤

### 1. 询问范围

问用户：只装**当前项目**（`.cursor/hooks.json`），还是**所有项目**（`~/.cursor/hooks.json`）？

### 2. 复制 hook 脚本

随本 skill 提供的脚本：[scripts/block-dangerous-git.sh](scripts/block-dangerous-git.sh)

按范围复制到目标位置：

- **项目**：`.cursor/hooks/block-dangerous-git.sh`
- **用户**：`~/.cursor/hooks/block-dangerous-git.sh`

用 `chmod +x` 加上可执行权限。

### 3. 写入 hooks.json

项目级 hook 的工作目录是仓库根目录。用户级 hook 的工作目录是 `~/.cursor/`。

**项目**（`.cursor/hooks.json`）：

```json
{
  "version": 1,
  "hooks": {
    "beforeShellExecution": [
      {
        "command": ".cursor/hooks/block-dangerous-git.sh",
        "failClosed": true
      }
    ]
  }
}
```

**用户**（`~/.cursor/hooks.json`）：

```json
{
  "version": 1,
  "hooks": {
    "beforeShellExecution": [
      {
        "command": "./hooks/block-dangerous-git.sh",
        "failClosed": true
      }
    ]
  }
}
```

如果文件已经存在，把这条 hook 合并进现有的 `hooks.beforeShellExecution` 数组。不要覆盖其他设置。保留已有的 `"version": 1`；文件是新建的时候才写上 version。

### 4. 询问是否要改名单

问用户要不要在阻止列表里增加或删掉模式。按回答编辑已经复制出去的那份脚本。

### 5. 验证

跑一次：

```bash
echo '{"command":"git push origin main"}' | <path-to-script>
```

应当退出码为 0，并在 stdout 打印 `"permission":"deny"`。

再跑一次安全命令：

```bash
echo '{"command":"git status"}' | <path-to-script>
```

应当打印 `"permission":"allow"`。
