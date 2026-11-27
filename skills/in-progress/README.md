# In Progress

Beta。这些 skills 是有意公开的：试用它们，告诉我哪里坏了。在它们毕业进入稳定 bucket 之前，它们被排除在 plugin 和顶层 README 之外，没有 docs pages，并且可能毫无预警地变更或消失。

Plugin 不会提供它们。直接安装某一个：

```bash
npx skills@latest add Wyp20/mattpocock-skills-zh-CN-cursor --skill=<name> -a cursor
```

这条命令通常写入项目的 `.agents/skills/`，不是 `~/.cursor/skills/`。要装进 Cursor 的用户 skills 目录，按仓库根目录 README 把 skill 目录复制过去。

- **[loop-me](./loop-me/SKILL.md)**：通过多个 sessions 把自己 grilling 成可实现的 workflow specs，使用当前目录作为 stateful workspace。User-invoked。
- **[writing-beats](./writing-beats/SKILL.md)**：以自选路径（choose-your-own-adventure）风格，把文章塑造成一段节拍旅程。选一个 starting beat，只写那个 beat，然后 pivot 到下一个，直到文章自然结束。
- **[writing-fragments](./writing-fragments/SKILL.md)**：Grilling session，从你身上挖掘 fragments（异质的写作碎块），并把它们追加到单一文档中，作为未来文章的 raw material。
- **[writing-shape](./writing-shape/SKILL.md)**：拿一份 raw material markdown 文件，一段一段地把它塑造成文章，并在每一步论证格式选择。
- **[claude-handoff](./claude-handoff/SKILL.md)**：把当前对话写成 handoff summary，并启动一个新的 Cursor agent 立刻接着做。User-invoked。
- **[setup-ts-deep-modules](./setup-ts-deep-modules/SKILL.md)**：在 TypeScript repo 中接入 dependency-cruiser，让每个 package 成为 deep module：implementation 隐藏在 subfolders 中，只能通过其 entry-point files 访问，tests 则通过这些 entry points 来调用它。User-invoked。
- **[software-factory](./software-factory/SKILL.md)**：用于设计 software factory 的共享语言：它运行的 tasks，以及它接入的 services。和一场 grilling session 一起调用它。User-invoked。
- **[chief-of-staff](./chief-of-staff/SKILL.md)**：把工作交给全新的 subagents，并把学到的内容记入按日期组织的 wiki，让下一次 session 能接上。User-invoked。
