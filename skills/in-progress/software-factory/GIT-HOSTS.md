# Git hosts

> 调研于 2026-10，不保证仍然最新。先用它摸清格局，再自己去查当前的选项：产品、价格、限额和 beta 都变得很快。

## 类型

### 一体化平台

git host 和 ticket tracker、一套充当 orchestrator 的 CI、以及托管的 runner 捆在一起，共享同一条事件流、同一套权限模型。一个产品同时填上 git host、ticket tracker、orchestrator 和 runner，它的 CI run 页面也常常把 observability platform 一起盖住。每一次 PR、review、label 和 check 事件既是 webhook，也是原生 trigger，所以这一类型的 trigger 清单最全。

**何时选它**：factory 起步还小，代码已经在那儿，或者用户只想要一张账单、一个登录。这就是 [SKILL.md](SKILL.md) 里的 “All on GitHub” 设计。这些厂商也发布自己的 agent：要么跟用户的 run 抢活，要么嵌进来成为其中的一次 run。

- [GitHub](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api)：默认选择；Issues、Actions、Apps，以及最大的集成生态。
- [GitLab](https://about.gitlab.com/pricing/)：issues、merge requests、CI/CD 和 runners 在一个产品里，SaaS 或自托管。

### 套件里的 git host

作为一套更大产品里的一个模块来卖的 git host。ticket tracker 是旁边的产品（Jira、Azure Boards），靠链接和 webhook 接上。tracker 的事件走另一条流，所以 orchestrator 要自己把两个事件源接到一起。

**何时选它**：组织已经在用这套套件，人的日常在 Jira 或 Azure Boards 里。factory 就继承那个 tracker，把它当作人类界面。

- [Bitbucket Cloud](https://support.atlassian.com/bitbucket-cloud/docs/api-request-limits/)：Atlassian 的 git host，与 Jira 和 Bitbucket Pipelines 配对。
- [Azure DevOps (Azure Repos)](https://learn.microsoft.com/en-us/azure/devops/integrate/concepts/rate-limits)：Repos、Boards、Pipelines 和 Entra 身份都在同一个组织里，因此四个 slot 它都填得上。
- [AWS CodeCommit](https://aws.amazon.com/blogs/devops/aws-codecommit-returns-to-general-availability/)：一个只带 IAM 身份的纯 git host；给它配一个外部 tracker 和 CI。

### 自托管的 git host

用户在自己的基础设施上跑的 git host，常常和 orchestrator、runner 放在同一个网络上。速率限额由运营者来定，所以上限就是硬件。它填上的每一个 slot，升级、备份和在线时间都归用户管。

**何时选它**：代码必须留在本地，或必须气隙；用户想把按席位的费用降到零；或者 SaaS 的 API 预算在给一座忙碌的 factory 限流。Forgejo 和 Gitea 适合小团队，并捆绑 issues 以及与 GitHub Actions 兼容的 CI；GitLab 自托管和 GitHub Enterprise Server 适合组织，并保留它们的 Apps 和 service accounts。

- [Forgejo](https://forgejo.org/2026-10-release-v17-0/)：社区主导、轻量，带 Forgejo Actions。
- [Gitea](https://about.gitea.com/)：轻量，带 Gitea Actions；也有托管版可买。
- [GitLab self-managed](https://about.gitlab.com/install/) 和 [GitHub Enterprise Server](https://docs.github.com/en/enterprise-server@latest)：放在用户自己基础设施上的完整平台。

### 以 review 为先的、以及去中心化的 git host

review 模型并不走 branch 加 PR 这一形的 git host：一种是按 commit 的 patchset，label 靠投票；一种是仓库联邦在用户自己跑的节点上。大多数 factory 工具都假设有 PR，所以你得准备多造一些胶水。在 Gerrit 里，一次 automated check run 用 bot 账号投 `Verified`，人投 `Code-Review`。

**何时选它**：用户的团队已经在用这种方式 review，或者把联邦看得比生态更重。

- [Gerrit](https://www.gerritcodereview.com/)：带 label 投票的 patchset review；Android 和 Chromium 的那套模型。
- [Tangled](https://blog.tangled.org/ci/)：建在 AT Protocol 上的 git 托管，带 stacked PR 和它自己的 CI runner。

### 为 agent 而生的 git host

把 agent 当作主要作者来建造的新 git host：commit 吞吐高，用服务端读取代替 clone，并且按 agent 归因。这整个类型还早（截至 2026-10），gate 和速率限额可能还没公布：去问厂商。

**何时选它**：factory 要对一个大仓库跑很多并发的 run，而且 clone 时间或 API 限额成了瓶颈。先在单个仓库的镜像上试点一个，GitHub 留着当退路。

- [Cursor Origin](https://cursor.com/origin)：来自 Graphite 团队，带 GitHub 同步，以及签过名的 PR、review 和 push webhook。
- [GitLab next-gen SCM](https://about.gitlab.com/blog/gitlab-next-gen-scm/)：重做过的 GitLab 后端，带不用 clone 的 agent API。

### 给 run 用的 Git 存储

无头的、API 优先的 git 仓库，可以成千地建出来：有 branch、commit 和 diff，没有 PR、review 或 gate。它们只填这个 slot 的一半，每次 run 会铸造一个短命的、按仓库分开的 token。

**何时选它**：run 需要便宜的、每次 run 一份的草稿仓库或 fork（一张 ticket 一个 fork，或一个 agent 的工作状态），而 PR 仍然落到上面那些类型里的完整 git host 上。

- [Cloudflare Artifacts](https://www.cloudflare.com/product/artifacts/)：Workers 上与 git 兼容的存储；每个 task fork 一份 baseline。
- [Pierre code.storage](https://code.storage/docs)：白标的 git API，带临时 branch。

## 继续调研

用这些问题核对每一个候选：

1. **Triggers**：哪些事件（PR opened、push、review submitted、label added、check finished）能作为 webhook 到达 orchestrator，投递有没有签名？
2. **Identity**：一次 run 能否以专用的 bot 或 app 身份行动？这样 run 可以归因到具体身份，一次 automated review run 可以批准另一个身份写的 PR，并且由此决定这次 run 自己的 push 会不会触发下一次 run。
3. **Gates**：required checks、required approvals 和 branch protection，在用户的计划和仓库可见性下是否可用？bot 能不能放进 bypass 名单？
4. **Rate limits**：每一台 runner 上的每一次 run，共享多大的 API 预算，按什么单位（installation、token、user、workspace），以及它怎样随规模变化？
5. **Slots filled**：同一个产品还覆盖 ticket tracker、orchestrator、runner 和 observability platform 中的哪些？

到 primary sources 里找答案：REST API 和 webhook 参考、速率限额页、定价和计划比较页、access token 或 app 文档，以及 changelog 或 release notes。

最快会过时的：beta 和 preview 状态（整个「为 agent 而生的 git host」类型，以及「给 run 用的 Git 存储」类型）、速率限额的数字、哪个计划会解锁 gate，以及经历收购、关停和重新开放之后还在不在。例如截至 2026-10，AWS CodeCommit 已经重新向新客户开放，而 Bitbucket Data Center 只以与 Cloud 搭配的 hybrid licence 形式出售。

## 长期有效的易错点

在设计依赖某一条之前，先核实它仍然成立。

- **GitHub 的 `GITHUB_TOKEN` 会把链条掐断。** 内置 Actions token 所引起的事件，不会启动新的 workflow run（`workflow_dispatch` 和 `repository_dispatch` 除外），所以一次 run 如果用它来 push，会不声不响地让下一次 run 起不来。从第一天起就给 run 一个 GitHub App 身份。
- **Gate 常常挡在付费计划后面。** 截至 2026-10，私有仓库上的 GitHub rulesets 需要 Pro、Team 或 Enterprise，GitLab 的 approval rules 需要 Premium，要强制执行的 Bitbucket merge checks 需要 Premium。
- **速率限额按身份计，bot 的类型会改变它。** 截至 2026-10，GitHub App installation 每小时 5,000 次请求，而 `GITHUB_TOKEN` 是 1,000；Bitbucket 的 user token 停在基础速率，access token 则会随规模升高；Azure DevOps 会按 bot 的 access level 提高它的预算。
- **套件里的 tracker 意味着两条事件流。** orchestrator 得自己把 git host 和 ticket tracker 的事件接到一起。
