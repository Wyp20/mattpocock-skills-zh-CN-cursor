# Runners

> 调研于 2026-10，不保证仍然最新。先用它摸清格局，再自己去查当前的选项：产品、价格、限额和 beta 都变得很快。

runner 是**一次性的**：每次 run 都从一台新机器开始，结束时什么都不留下。有五种类型来填这个 slot。它们的差别主要在谁拥有 agent loop、谁拥有机器：

| 类型 | Agent loop | 机器 | 还填上 |
| --- | --- | --- | --- |
| CI runner | 你的，在 CI job 里面 | CI 厂商的，或你的 | orchestrator、observability platform |
| MicroVM API | 你的，在 orchestrator 里或在 runner 上 | 提供商的 | 无 |
| 捆绑的 agent 平台 | 厂商的 | 厂商的 | orchestrator 的一部分、observability platform |
| 自带 worker | 厂商的 | 你的 | orchestrator 的一部分、observability platform |
| 自有 VPS 或容器 | 你的 | 你的 | 无 |

runner 是按 run 来选的：review run 用便宜的 CI runner，implementer run 用 microVM，这是一种正常的设计。

## CI runners

每个 CI job 一台新的 VM 或 pod，由 git host 自己的 workflow 引擎启动；agent CLI 是这个 job 里的一步。orchestrator 用一个 workflow trigger（issue、PR、schedule、手动 dispatch）来启动一次 run，再用一个 concurrency group 让两次 run 不会落在同一张 ticket 上。托管的 runner 生来就是一次性的；自托管的 runner 要靠临时模式才到这一步：每个 job 一个 pod，跑完就删。费用按分钟计。

**何时选它**：git host 是 GitHub 或 GitLab，而且每一个 trigger 都是 git host 上的事件或一个时钟。这样 workflow 文件就是 orchestrator，run 页面就是 observability platform，一个产品填上三个 slot。

起点：
- [GitHub Actions](https://docs.github.com/en/actions/reference/limits)：全部放在 GitHub 上的 factory 的默认选择；[pricing](https://docs.github.com/en/billing/reference/actions-runner-pricing)。
- [Claude Code GitHub Action](https://code.claude.com/docs/en/github-actions)：把 Claude Code 当作 workflow 里的一步。
- [GitLab hosted runners](https://docs.gitlab.com/ci/runners/hosted_runners/linux/)：每个 job 一台临时 VM。
- [Actions Runner Controller](https://docs.github.com/en/actions/concepts/runners/actions-runner-controller)：自托管，在用户的 Kubernetes 上每个 job 一个临时 pod。

## MicroVM API

一次 SDK 调用在大约一秒内创建一台隔离的 microVM（厂商的说法是 “sandbox”）；orchestrator 往里面 exec 命令，或者在里面启动一个 agent CLI。费用按 vCPU 和内存的秒数计。orchestrator 每次 run 创建一台，结束时把它杀掉，并设一个 timeout 当最后的保险。提供商也卖持久化（pause/resume、snapshot、drive）；factory 只把它当缓存用，run 和 run 之间的记忆仍然放在 ticket tracker、git host 和 orchestrator 里。

**何时选它**：factory 有自己的 orchestrator（一台 server、一条队列），并且想要许多短命的、并行的 run，而不用自己管机器。比较最长 run 时长、并发上限，以及等模型的那段时间计不计费：截至 2026-10，Vercel 只对 active CPU 计费，所以在那里，等模型的时间几乎不花钱。

起点：[E2B](https://e2b.dev/pricing)，[Daytona](https://www.daytona.io/pricing)，[Modal Sandboxes](https://modal.com/docs/guide/sandboxes)，[Vercel Sandbox](https://vercel.com/docs/vercel-sandbox/pricing)。

## 捆绑的 agent 平台

带 runner 的托管编码 agent：厂商为每次 run 准备一台新的 VM 或容器，在那里跑自己的 agent loop，并 push 一个 branch 或 PR。留得下来的只有 branch。run 可以从 git host 或 ticket tracker 里的一次 @-mention 或指派、一条聊天消息、一个 schedule，或一次 HTTP 调用开始，因此这个平台填上 orchestrator 的很大一部分；它的 transcript 视图则填上 observability platform。费用折进席位或订阅里，或者按 run 另收。

**何时选它**：用户想要最少的活动部件，并且接受那家厂商的 agent。先确认它的 trigger 盖得住用户的 ticket tracker。

起点：
- [Claude Code cloud](https://code.claude.com/docs/en/claude-code-on-the-web)，另外有 [scheduled tasks](https://code.claude.com/docs/en/routines)，用来接 cron、API 和 GitHub 事件这些 trigger。
- [Claude Managed Agents](https://platform.claude.com/docs/en/managed-agents/overview)：API 优先；对着一个 environment 创建一次 run，并把事件流出来。
- [Codex cloud](https://developers.openai.com/codex/cloud)：每个 task 一个容器。
- [Copilot coding agent](https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent)：把 issue 指派给 Copilot；它的 runner 就是一个 GitHub Actions runner。

## 自带 worker

捆绑平台保留自己的 agent loop 和 run 队列，但 tool call 在用户自己托管的 worker 上执行。worker 向外轮询厂商，认领一次 run，执行完，然后退出：形状和自托管的 CI runner 一样。一次性得由用户自己保证：把 worker 放在 Kubernetes 或一个 microVM API 下面跑，让每次 run 都拿到一块新磁盘。费用是厂商的席位或用量，加上用户自己的机器。

**何时选它**：用户想要捆绑的 agent，但 run 必须够得到私有网络，数据必须留在用户的机器上，或者要用定制硬件。

起点：[Claude Code self-hosted environments](https://code.claude.com/docs/en/self-hosted-environments)，[Cursor self-hosted pool](https://cursor.com/docs/cloud-agent/self-hosted-pool)，[Copilot coding agent on ARC](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/customize-the-agent-environment)。

## 自有 VPS 或容器

用户租来的、或自己跑的一台机器，每次 run 起一个新容器（或一台新机器）：机器可以活几个月，容器只活一次 run。最长 run 时长就是 orchestrator 定的那个截止时间。一次性靠的是 `docker run --rm`、一个设了 `ttlSecondsAfterFinished: 0` 的 Kubernetes Job，或者结束时被销毁的机器；每一份缓存都放在一条路径上，下一次 run 会把它当成可有可无。费用按月固定，或者只在跑着的时候按秒计。

**何时选它**：run 很长、很稳或者很重，按小时的成本成了大头，或者已经有一台 server 在托管 orchestrator。

起点：[Fly Machines](https://docs.fly.io/machines/overview)（[pricing](https://docs.fly.io/about/pricing)），[Hetzner Cloud](https://www.hetzner.com/cloud/) 再加上 Docker，[Kubernetes Jobs](https://kubernetes.io/docs/concepts/workloads/controllers/job/)。

## 继续调研

### 决定这个 slot 的问题

手里拿着这座 factory 的 run，用这些问题核对每一个候选：

1. **orchestrator 怎样启动一次？** workflow trigger、一次 SDK 调用、一次 @-mention、一次 HTTP 调用，或者一条由 worker 来认领的厂商队列。这跟设计里已经点名的那个 orchestrator 对得上吗？
2. **最长的 run 有多长，并发上限是多少？** 按计划层级，把默认 timeout 和天花板都找出来，以及撞到上限时会怎样。拿它们去对设计里最长的那次 run，和最忙的那一阵。
3. **成本是什么形状？** 按分钟、按 vCPU 和内存的秒数、只按活跃 CPU、按 run、按席位，或者按月固定。等模型的时间计费吗？模型的 token 含在价格里，还是另加？
4. **一次性是怎么做到的？** 默认就是新的、有一个临时开关，或者由 orchestrator 自己拆掉。有哪些持久化功能，设计能不能把它们限制在缓存上？
5. **一次 run 能够到什么？** 私有网络、出站防火墙或 allowlist、secret 怎么送到 runner，还有谁能读到这些 secret。
6. **它还填了哪些别的 slot？** 把它读到的 trigger 算成 orchestrator 的覆盖，把它的 run 页面或 transcript 算成 observability platform 的覆盖。

### 答案在哪里

- 看厂商的**限额或配额页**和**定价页**，而不是落地页。
- 看创建那次调用的 **SDK 或 API 参考**：里面的 timeout、生命周期和网络参数。
- 看**安全或网络文档**里关于防火墙、allowlist 和 secret 怎么处理的部分。
- 看 **changelog 或 release notes**，确认 beta、preview 和 GA 状态，以及计划门槛（Team、Enterprise）。
- 如果是 CI runner，看 git host 的**计费文档**。

### 什么最快过时

- **价格和免费额度。** 截至 2026-10，GitHub 曾经宣布要对自托管 runner 按分钟收费，后来又推迟了。
- **beta、preview 和 early-access 状态**，以及哪个计划才解锁某项功能。截至 2026-10，Claude Managed Agents 和 Claude Code 的自托管环境都还在 beta。
- 每个层级的**默认 timeout 和最长 run 时长**。
- 捆绑平台上的 **trigger 集成**：哪些 ticket tracker 和聊天工具能启动一次 run。
- **启动时间**。那是厂商说的；要紧的话就自己量。

上面这些类型特质（谁拥有 loop、谁拥有机器、它填哪些 slot）变得很慢；这里的任何数字，都不如这些特质可信。
