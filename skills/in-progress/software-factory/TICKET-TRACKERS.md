# Ticket trackers

> 调研于 2026-10，不保证仍然最新。先用它摸清格局，再自己去查当前的选项：产品、价格、限额和 beta 都变得很快。

ticket tracker 是 factory 的人类界面。下面每一种类型都是起点：先读它是什么、factory 何时选它，再拿例子去对照 [继续调研](#继续调研) 里的问题。

## 类型

### 1. Git host 自带的 tracker

建在 git host 里面的 tracker，因此 ticket、branch 和 PR 共享同一个产品、同一套权限模型和同一个身份。factory 在自身还小、团队已经住在这个 git host 上，或仓库是公开的时候选它。这就是 “All on GitHub” 设计：git host 的 CI 填上 orchestrator 这个 slot，不需要胶水。label 才是可靠的路由器，因为 status 住在另一块板上。外部开发者在代码所在的地方提交；非开发者需要一个账号，所以 feedback button 通过 API 来提交。自托管的 git host 会把自己的 tracker 一起带上。

- [GitHub Issues](https://docs.github.com/en/copilot/concepts/agents/about-third-party-agents)：默认选择；面向 Copilot、Claude 和 Codex 的 assign-to-agent。
- [GitLab Issues](https://about.gitlab.com/blog/how-to-use-a-work-item-created-trigger/)：由 work item 触发的 Duo Agent Platform 流程。
- [Forgejo](https://forgejo.org/2026-10-release-v17-0/)：自托管，与 Actions 兼容。

要核实：哪些 assign-to-agent 功能仍在 preview、哪些计划包含它们；原生 agent 会读之后的 comment，还是只在指派的那一刻读 ticket（截至 2026-10，Copilot 只在指派时读）。

### 2. 为 agent 而生的开发 tracker

面向软件团队的独立 SaaS tracker，把 agent 当作一等的 assignee，带有 agent API 和它自己的编码 agent。当产品、支持或设计人员在安排工作、团队已经住在那里，或想要打磨好的 triage 与规划视图时，factory 选它。这就是 “Linear tickets” 设计。status 和 workflow 是一等的，所以 “moved to Ready” 是一个干净的 trigger。agent 以 app 用户的面目出现，人可以把工作委派给它，run 也可以把进度流进 ticket。这里的原生 agent 是所有类型里最深的，因此一个也可以部分填上 orchestrator 和 runner 这两个 slot。

- [Linear](https://linear.app/developers/agents)：最按 agent 来塑造的 tracker。
- [Jira](https://support.atlassian.com/jira-software-cloud/docs/collaborate-on-work-items-with-ai-agents/)：由 status 触发的 agent；适合已经在用 Atlassian 的组织。
- [Shortcut](https://www.shortcut.com/help/integrations/using-ai-agents)：指派一个 story，或在 comment 里提及一个 agent。
- [YouTrack](https://www.jetbrains.com/youtrack/)：workflows-as-code；可以自托管。

要核实：agent API 的状态（Linear 的截至 2026-10 仍是 developer preview）；原生 agent 的 run 如何计量、如何定价；agent 的席位费用；agent webhook 的确认时限；哪个计划解锁面向客户的表单；自托管版本的终止支持日期。

### 3. 开源的开发 tracker

一个 Linear 风格的 tracker，你可以跑在自己的基础设施上，旁边还有一个云版本。当数据必须留在内部（气隙、受监管），或用户想一边购买它、一边阅读并修改 tracker 源码时，factory 选它。按 state、label 和自定义属性来路由，做法和类型 2 大体相同；原生 agent 更年轻。

- [Plane](https://developers.plane.so/dev-tools/agents/overview)：类似 Linear；每个 app 有自己的 bot 用户；agent 在 comment 里回复。
- [Huly](https://github.com/hcengineering/huly-selfhost)：带双向 GitHub 同步的一体化工作区；运营起来栈很重。
- [OpenProject](https://www.openproject.org/)：成熟的经典项目管理。

要核实：agent 功能的状态（Plane 的截至 2026-10 是 beta）；哪个版本带有 guest 角色和 intake 表单；许可证；自托管栈的运营成本。

### 4. 通用工作工具

一种工作管理或文档工具，它的数据库或任务列表兼任 tracker。当它服务的是一支已经住在那里的非工程团队，或 ticket 主要是内容、运营或调研而不是代码时，factory 选它。表单是它的强项：任何一个有链接的人都能提交 ticket。路由靠的是灵活的数据库属性，所以每座 factory 都自己发明 schema。开发者需要的上下文（diff、PR）在 git host 上，隔一次点击。只有 SaaS。

- [Notion](https://www.notion.com/help/custom-agents)：数据库即 tracker；agent 在数据库变更时触发。
- [Asana](https://asana.com/product/ai/ai-teammates)：AI Teammates 接过被指派的任务。
- [ClickUp](https://clickup.com/brain/cloud-agents)：Cloud Agents 在任务线程里返回一个 PR。
- [Trello](https://developer.atlassian.com/cloud/trello/guides/rest-api/webhooks/)：board 和 list；webhook 再加上 Butler 自动化。

要核实：webhook 的延迟和粒度（截至 2026-10，Notion 会把内容更新攒成一批，晚一两分钟才到）；哪个计划包含 agent。

### 5. 仓库原生的 tracker

ticket 以文件形式存在仓库里（JSONL、Markdown），由 agent 通过 CLI 或 MCP server 编辑，并像代码一样合并。当只有一个开发者在本地驱动 agent、并且想把计划放进 git，或是把它当作一次 run 在真正 tracker 旁边的工作记忆时，factory 选它。推向 git host 的一次 push 是唯一的 trigger，所以 orchestrator 对文件做 diff，找出变了什么。身份就是 git host 的身份。从外部提交，只能是一次 commit 或一个 PR，这在所有类型里最弱，所以一旦有别人来提交 ticket，factory 就会转去用 git host 自带的 tracker。

- [Beads](https://github.com/steveyegge/beads)：带依赖跟踪的 JSONL，因此一次 run 能挑出下一张未被阻塞的 ticket。
- [Backlog.md](https://github.com/MrLesk/Backlog.md)：带看板视图和 MCP server 的 Markdown 任务。

### 6. 自己建

factory 自己的 app 把 ticket 存在自己的数据库里，通常就放在 orchestrator 旁边。这就是 “Own tracker” 设计。当这个 tracker *就是* 产品（一个内部平台、一座面向客户的支持 factory），或没有现成的模式能套上时，factory 选它。trigger 变成了函数调用；下面问题里的每一项特质，都变成要自己写、自己维护的代码，所以这个 skill 更倾向于买。一个带 webhook 的 [Airtable](https://airtable.com/developers/web/api/webhooks-overview) base 是盖了一半的中间方案。

## 继续调研

用这些问题核对每一个候选。正是它们决定这个 slot：

- **Triggers**：哪些 ticket 变更（created、labelled、status moved、assigned、commented、mentioned）会发出 webhook 或事件，让 orchestrator 能把它变成一次 run？有多快，粒度有多细？
- **Routing**：一次 run 能读哪些 label、status 或字段，从而知道自己的种类（explore、implement、rework）？
- **Thread**：人能在 comment 里回复一个 agent 吗？那条回复会触发下一次 run 吗？
- **Identity**：是否有 API，再加上一个 bot 身份，让 run 作为它们自己行动，让人能分清 agent 和同事？这个 bot 是否占用一个席位？
- **Native agents**：一张 ticket 能否直接指派给一个 agent？哪些 agent，在哪个计划上，怎样计量？它读的是什么：指派那一刻的 ticket，还是整条线程？
- **Outside filing**：ticket source 或客户如何创建 ticket：表单、邮件、聊天、API？哪个计划把它解锁？
- **Hosting**：只有 SaaS，还是可以自托管，依据哪种许可证？

答案在 primary sources 里：API 和 webhook 参考（事件列表、payload、投递和重试规则）、agent 或 app 的开发者文档、定价页和计划比较表，以及 changelog 或 release notes。优先看这些，而不是博客文章和比较站点。

最容易先过时的是这些：agent 功能及其 preview 或 beta 状态、agent 的计量方式和 credit 价格、agent 和表单被挡在哪个计划后面、速率限额，以及自托管版本的收购、关停和终止支持日期。webhook 的事件列表和路由模型变得很慢。

## 长期有效的易错点

在依赖某一条之前，先核实它仍然成立：

- **GitHub 的 `GITHUB_TOKEN` 陷阱**：用默认的 `GITHUB_TOKEN` 做出的改动，不会触发新的 workflow run。一次 run 若要靠给 ticket 打 label 或写 comment 来触发下一次 run，就得通过 GitHub App token 去做。
- **指派当时的上下文**：有些原生 agent 只在被指派的那一刻读 ticket，所以之后的上下文要写到 PR 上。
- **Agent webhook 要求很快确认**：orchestrator 先立刻确认，然后再启动这次 run。
- **通用工作工具里分批的 webhook** 到得晚；需要 run 及时启动的 factory，改为在属性变更上触发，或者改选别的类型。
