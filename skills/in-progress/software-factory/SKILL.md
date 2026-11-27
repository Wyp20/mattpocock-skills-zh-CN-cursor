---
name: software-factory
description: "设计 software factory 时使用的共享语言：它跑哪些 task，以及接入哪些 service。适用于用户要设计一条软件工厂、为它的 task 和服务槽位选词时。"
disable-model-invocation: true
---

**software factory** 是一套 agent 系统，把 ticket、PR 和 schedule 变成已合并的代码，部署在用户选定的远程基础设施上。这个 skill 是设计它的语言。讨论或在白板上推演一座 factory 时，只用这些术语；用户一用到 _Avoid_ 下面的词，就说出那个 canonical term。

## Task 和 run

**Task**:
factory 执行的一种工作，定义一次、跑很多次：review、explore、implement、ratchet。一个 task 可以作用在一张 ticket、一个 PR，或整个 codebase 上。
_Avoid_: job, workflow, action，不要用它们作为 task 的名字。CI 厂商的 workflow 文件和其中的 job，是把 task 接上去的地方，不是 task 本身。

**Trigger**:
启动一次 run 的事件：ticket tracker 或 git host 上的一次变更、orchestrator 里的一个时钟，或另一次 run。

**Run**:
一个 task 在一台 runner 上的一次执行，从它的 trigger 直到结束，当作黑盒。一次 run 会再触发后面的 run：直接触发、经由 orchestrator 里的逻辑，或通过改动 ticket tracker 或 git host。一次 run 从不等待人：它结束；人之后对 ticket tracker 或 git host 的改动，会触发一次新的 run。
_Avoid_: session

**Runner**:
一次 run 在上面执行的一次性机器。上面没有任何东西能活过这次 run，哪怕机器本身是长期存在的：一次 run 对更早那些 run 的唯一记忆，就是 ticket tracker、git host 和 orchestrator。
_Avoid_: server, host, box, compute, sandbox

## Service

**Ticket tracker**:
ticket 所在的地方，也是 factory 的人类界面：人靠提交 ticket 来安排工作，在 comment 里跟 agent 交谈，他们对 ticket 的改动会触发 run。
_Avoid_: issue tracker, ticket manager, project board

**Ticket source**:
factory 之外、会在 ticket tracker 里创建 ticket 的任何东西：feedback button、monitor、error tracker、inbox。
_Avoid_: data source, trigger source, intake

**Git host**:
branch、PR 和 review 所在的地方。
_Avoid_: code host, forge, repo

**Orchestrator**:
接收 trigger、在 runner 上启动 run，并记下哪些 run 在排队、进行中或已结束的组件。
_Avoid_: dispatcher, scheduler, control plane

**Observability platform**:
runner 把 log、trace 和 status 送去的地方，让人能看见每次 run 里面发生了什么。可选：填着 runner 或 orchestrator 这个 slot 的产品，常常自己就展示得够了。在有东西把它写进 ticket tracker 或 git host 之前，一次 run 绝不会据此作出决定。
_Avoid_: observability, logs, monitoring, dashboard

## 设计一座 factory

一份设计有两半：**service**，每一个都是一个用产品填上的 slot；以及 **task**，它们的 run 推动工作穿过这些 service。

从用户的问题出发，而不是从 factory 出发：还没 triage 的 ticket、等着 automated review 的 PR、要迁过去的更严的 automated check、没人读的 bug。用户点了一个问题，或者还不知道该建什么的时候，去读 [EXAMPLE-TASKS.md](EXAMPLE-TASKS.md)，看哪些 task 能解决常见的那些。

### 先慢一点

每一个 trigger 都是加速器。加速器没有刹车，就成了一门 slop 大炮。刹车有三种：

- **Automated checks**：确定性的 gate（types、lint、tests），每一次 run 都得通过。
- **Automated review**：单独的一次 run，不带上下文地去读 diff，对照 codebase 的 standards，以及那张 ticket（要是有的话）。
- **Human review**：合并之前由人来读这个 PR；人抓住的东西，会变成新的 automated check，和更锐利的 automated review。

一次只加一个 automated trigger，一开始就节流（十份 bug 报告里取一份，或者时钟每天一次），并且每个 PR 都有 human review。等刹车赢得了信任，再把油门打开；每一圈 run 的循环，在交给人之前最多只试几次。

### 把每个 slot 填上

每个 service 都是一个 slot。一个产品可以填好几个 slot，一台 server 也可以托管好几个 service。三种设计并排放在这里：

| Service | All on GitHub | Linear tickets | Own tracker |
| --- | --- | --- | --- |
| Ticket tracker | GitHub Issues | Linear | 自有 app |
| Ticket source | feedback button | feedback button、monitor | feedback button、monitor |
| Git host | GitHub | GitHub | GitHub |
| Orchestrator | GitHub Actions | 自有 server + database | 自有 app |
| Runner | Actions runner | Actions、E2B、Daytona 或一台 VPS | 自有 app，或 sandbox |
| Observability platform | 无：Actions 的 run 页面就够了 | 一个 LLM tracing 平台 | 自有 app |

用户在给某个 slot 挑产品的时候，先读这个 slot 的调查，摸清格局，再自己去查现在的选项。每份调查都按类型把选项分组，并列出决定这个 slot 的问题：

- [TICKET-TRACKERS.md](TICKET-TRACKERS.md)
- [GIT-HOSTS.md](GIT-HOSTS.md)
- [RUNNERS.md](RUNNERS.md)
- [OBSERVABILITY-PLATFORMS.md](OBSERVABILITY-PLATFORMS.md)

买下这些 service，自己建 task：task 装着的是用户的设计，service 是通用的。ticket tracker 优先买现成的：它稳，人们已经会用，外部的人也容易放进来。

### 追问每一个 task

对每一个 task，回答：

1. 是什么触发它？
2. 它做什么？它读哪些 service，写哪些 service？
3. 它接下来触发什么？
4. 人在哪里重新进入？
5. 什么能防止两次 run 做同一件事？

对每一个 ticket source，回答：什么能防止它把同一张 ticket 提交两次？

每个 slot 都点了一个产品的名（observability platform 也可以是刻意选的「无」），而且每一个 task、每一个 ticket source 都答完了每一个问题，这份设计才算完成。
