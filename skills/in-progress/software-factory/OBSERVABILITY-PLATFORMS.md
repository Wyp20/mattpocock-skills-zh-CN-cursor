# Observability platforms

> 调研于 2026-10，不保证仍然最新。先用它摸清格局，再自己去查当前的选项：产品、价格、限额和 beta 都变得很快。

用来填 observability platform 这个 slot，或用来决定一个刻意的「无」。类型按**人需要在一次 run 内部看到什么**来分：它的 log、它的 agent trace（每一次模型调用和每一次 tool call 各是一个 span），或这条 trace 接到用户系统的其余部分。自托管还是 SaaS，这条线横切后面的三种类型。如果一次 run 应该根据平台看到的东西采取行动，就把这个平台做成 ticket source：由一个 monitor 去提交 ticket，再由 run 来读。

## runner 如何接入

每种类型都经由五种 hook 之一接收数据。填这个 slot 的时候，把 hook 的名字和产品一起说出来。

- **Harness OTel**：agent harness 自己导出 OpenTelemetry。Claude Code 和 Claude Agent SDK 要设 `CLAUDE_CODE_ENABLE_TELEMETRY=1`，再加上 `OTEL_*` 变量，prompt 和 tool 输出要另外 opt-in；Codex CLI 则接受一个 `[otel]` 块，放在 `config.toml` 里。（[Claude Agent SDK](https://code.claude.com/docs/en/agent-sdk/observability)，[Claude Code](https://code.claude.com/docs/en/monitoring-usage)，[Codex config](https://developers.openai.com/codex/config-advanced)）
- **Platform push**：模型平台替你把 trace 送出去，Claude Managed Agents 就是送到 Claude Console 里配置的 OTLP 目的地。（[Claude docs](https://platform.claude.com/docs/en/manage-claude/opentelemetry/api)）
- **SDK wrapper**：runner 代码里的一次调用，例如 LangSmith 的 `configure_claude_agent_sdk()`。
- **Hook plugin**：一个 Claude Code hook 在每一次 Stop 时读取 session transcript 并送出去，Langfuse 的 Claude Code plugin 就是这么做的。
- **Gateway**：runner 的模型 base URL 指向一个会记日志的代理。runner 侧代码为零，而且它只看得到模型调用：harness 里面的 tool call 仍然看不见。

OpenTelemetry 是共同的线路：harness OTel 和 platform push 都能落进任何一个 OTLP 后端。GenAI 语义约定（`invoke_agent`、`chat`、`execute_tool` 这几种 span）还没定下来，所以 span 的名字还会漂。（[OTel GenAI agent spans](https://opentelemetry.io/docs/specs/semconv/gen-ai/gen-ai-agent-spans)）

## 类型 1：无（runner 或 orchestrator 的产品已经展示得够）

**它是什么**：人在 runner 或 orchestrator 已经把这次 run 展示出来的地方读它：CI 的 run 页面、sandbox 的仪表板、存成 run artifact 的 agent transcript。不用建 hook，自托管的程度和 runner 一样，费用也捆在一起。

**factory 何时选它**：一天只有几次 run，一个人在看，要问的是「失败了没有，它打印了什么？」大多数 factory 从这里开始；等到需要跨 run 搜索、按每次 run 汇总 token 或成本，或者留存要比 runner 自己保留的更久，再从这里长出去。

**起点**：[GitHub Actions run logs](https://docs.github.com/en/organizations/managing-organization-settings/configuring-the-retention-period-for-github-actions-artifacts-and-logs-in-your-organization)，[E2B sandbox logs and metrics](https://e2b.dev/docs)，[Daytona sandbox telemetry](https://www.daytona.io/docs/en/observability/otel-collection/)，[OpenAI Agents SDK traces](https://openai.github.io/openai-agents-python/tracing/)。sandbox 产品常常把同一份数据经 OTLP 转发出去，那就是通向类型 2 的路。

**核实**：每种 runner 产品的留存天数；有的 sandbox 留得极少（Daytona：3 天，截至 2026-10）。

## 类型 2：LLM 与 agent tracing 平台

**它是什么**：围绕 agent trace 建的后端。每一次 run 是一棵由模型调用和 tool call 组成的树，带上 token 成本、prompt 和 session，通常上面还有 eval 和 dataset。

**factory 何时选它**：人会拿着很多次 run 问「这个 agent 为什么要那样做」；一次 retro run，或者一个人，要比较各次 run；token 开销需要按 run 汇总。自托管一个开源的，可以把 transcript 留在内部。

**这一类型的特点**：接收 harness OTel、SDK wrapper 或 hook plugin，常常也接收 platform push。按量计费，而 agent run 的 span 很多（每次 tool call 一个 span），所以按 run 做预算，不要按请求。

**起点**：[Langfuse](https://langfuse.com/pricing) 和 [Arize Phoenix](https://phoenix.arize.com)（开源，可以自托管），[LangSmith](https://www.langchain.com/pricing-langsmith)，[Braintrust](https://www.braintrust.dev/pricing)。

**核实**：免费层的限额，计费单位（trace、span、unit 或 GB；Braintrust 在 2026-03 改成了按 GB），哪个层级解锁自托管，以及当前的归属。

## 类型 3：通用 APM 与 logging 后端

**它是什么**：用户已经有的那套可观测栈（log、metric、每个 service 的分布式 trace），再加一个 agent 或 LLM 的视图。

**factory 何时选它**：团队已经在为一套付钱；run 需要和这个应用自己的 trace 接上（Agent SDK 会传播 `TRACEPARENT`，所以一次 run 嵌在调用方的 trace 里面）；或者已经有一个 monitor 类型的 ticket source 在从它读。

**这一类型的特点**：harness OTel 直接打到厂商的 OTLP 端点。按 GB、按事件或按 host 计价，所以一座 factory 的用量，在已有的账单上只是舍入误差，换一张新账单就成了意外。

**起点**：[Datadog Agent Observability](https://www.datadoghq.com/product/llm-observability/)，[Grafana Cloud](https://grafana.com/pricing/)，[Honeycomb](https://www.honeycomb.io/pricing)，[SigNoz](https://signoz.io/pricing/)（开源）。

**核实**：agent 视图是 GA 还是 preview，哪些 harness 有设置指南，以及免费层的用量。

## 类型 4：带请求日志的 LLM gateway

**它是什么**：放在 runner 和模型提供商之间的代理，记下每一次请求和响应，旁边还有路由、key、预算和缓存。

**factory 何时选它**：用户想要按 run 封顶花费，或者想让很多 runner 共用一个 key 库，日志是跟着来的；又或者这个 harness 自己没有导出。它只看得到模型调用，所以 tool call 要配上类型 2 或类型 3。

**起点**：[LiteLLM Proxy](https://docs.litellm.ai/docs/proxy/logging)（开源，把日志转发到 Langfuse 或 OTel），[Portkey](https://portkey.ai/pricing)。

**核实**：SaaS 上按请求怎么计价，以及这个产品是不是还在积极开发（Helicone 在被收购之后进入了维护模式，截至 2026-10）。

## 继续调研

用决定这个 slot 的问题来核对每一个候选：

1. **runner 或 orchestrator 是不是已经展示得够了？** 把人需要的（跨 run 搜索、按 run 的成本、留存）和 run 页面或 sandbox 仪表板实际给的比一比。这里如果回答是，那就是刻意的无。
2. **agent harness 怎样导出 trace？** 先看这个 harness 支持五种 hook 里的哪几种，再看产品接受哪几种。确认 tool call 是作为 span 到达的，以及 prompt 和 tool 输出要不要 opt-in。
3. **能不能自托管？** 许可证、哪个层级允许、它跑在什么上。transcript 必须留在内部时，这一点说了算。
4. **成本是什么形状？** 计费单位、免费层，以及按「每次 tool call 一个 span、再乘上每天的 run 数」估一次 run 要多少。
5. **留存多久？** 每个层级保留多少天，对照一次 run 出了问题的时候，人会往回看多远。

**答案在哪里**：厂商的定价页（单位、层级、留存）；厂商针对这个 harness 的集成文档；harness 自己的监控文档（它导出什么、哪些 flag 是 beta）；OpenTelemetry 的 GenAI 语义约定；产品仓库里的许可证和发布活跃程度；厂商的 changelog 或 blog 里关于归属变更的记录。

**什么最快过时**：免费层的限额和价格；beta 和 preview 标记（Claude Code 的 trace 导出、Console 的 platform push、厂商的 agent 视图）；归属和维护状态；计费单位；留存天数；GenAI 的 span 名字。
