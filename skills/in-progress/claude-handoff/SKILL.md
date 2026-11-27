---
name: claude-handoff
description: "把当前对话交给一个新的 Cursor agent，让它立刻接着做。适用于用户要把当前会话交接给一个全新的 agent 并立即开始时。"
argument-hint: "下一个 session 将用于什么？"
disable-model-invocation: true
---

把当前对话写成 handoff summary，让一个全新的 agent 能继续工作。保存到用户操作系统的临时目录，再启动一个 Cursor agent，把该文件当作 prompt，然后立刻把控制权交还当前会话。

目录名仍是上游的 `claude-handoff`。Cursor CLI 没有 `claude --bg`，也没有 `claude agents`。用下面的 `agent` 命令代替。官方命令名是 `agent`，旧名 `cursor-agent` 指向同一个程序。

先把 summary 写入文件，再让 shell 读出文件。引用 `"$(cat "$SUMMARY")"` 时，文件里的反引号和 `$` 不会被再次执行。

```bash
SUMMARY="$(mktemp)"
LOG="$(mktemp)"
# 先把 summary 写入 "$SUMMARY"，然后：
agent -p --trust --workspace "$PWD" --output-format text "$(cat "$SUMMARY")" > "$LOG" 2>&1 &
echo "pid=$! log=$LOG summary=$SUMMARY"
```

`agent` 不在 PATH 上时，改跑 `cursor-agent`，参数相同。两个都不在时，不要编造启动命令：把 summary 文件路径告诉用户，请他们在新的 Agent 聊天里打开它。

`agent -p` 没有 `--name`。把描述性名称写在 summary 的第一行。把 pid、log 路径和 summary 路径告诉用户。没有与 `claude agents` 对等的作业列表；用户查看 log。若用户正在交互式 Cursor CLI 里，也可以在一条消息前加上 `&`，把同一份 summary 交给 Cloud Agent，然后到 https://cursor.com/agents 查看。

在 summary 里写一个 "suggested skills" section，写明下一个 agent 应读取并遵循哪些 skills。

不要重复已经落在其他产物里的内容（specs、plans、ADRs、issues、commits、diffs）。用路径或 URL 指向它们。

删掉敏感信息，例如 API key、密码或可识别个人的信息，因为 summary 会变成下一个 agent 的 prompt。

如果用户传入了参数，把它们当作下一个 session 要聚焦的事情，并据此写 summary。
