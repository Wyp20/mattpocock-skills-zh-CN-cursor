# 示例 tasks

这些 task 按它们解决的问题分组。每一项都写明：启动它那些 run 的 trigger 是什么、一次 run 做什么、接下来触发什么。大多数 factory 从这里面的一种起步，再把下一个串上去，慢慢变大。

## 没经 triage 的 ticket 越堆越多

**Explore task**
- Trigger：一张 ticket 被创建，或者人给它打上 label。
- Does：对照 codebase 检查这张 ticket 里的说法，能复现就复现，把它分进一个类别（好做、需要人、不是 bug），并把发现留在 ticket 上给 implementer。它从不 push。
- Triggers：好做的那些，触发一次 implementer run。其余的，结束时把 ticket 标成等待人。

## ready 的 ticket 等着有人来做

**Implementer task**
- Trigger：一张 ticket 被标成 ready，可以由人来标，也可以由一次 explore run 来标。
- Does：把这张 ticket 做出来，直到 automated checks 通过，并打开一个 draft PR。
- Triggers：一次 automated review run。

## PR 在等 review

**Automated review task**
- Trigger：一个 PR 打开了，还没有 automated review，或者人给它打了 label。
- Does：对照 codebase 的 standards，以及它来自的那张 ticket，审查这份 diff。
- Triggers：失败时触发一次 rework run。通过时它就结束，PR 等 human review，然后由人来合并。

## 失败的 automated review 搁着没修

**Rework task**
- Trigger：一次 automated review run 把一个 PR 判为失败。
- Does：只修 automated review 点了名的地方，然后 push。
- Triggers：一次 automated review run。失败达到设定的次数之后，它结束，并把 PR 标成等待人。

## spec 大到一次 run 装不下

**Decompose task**
- Trigger：一张 spec ticket 被打上 label。
- Does：把这份 spec 拆成多张 ticket，每张记下它依赖哪些 ticket。
- Triggers：一次 implementer run。

这里的 implementer run 会去挑下一张依赖全部已经关闭的 ticket，然后再次触发自己，直到一张 ticket 都不剩。

## 迁到更严的 automated check

一条新的 lint 规则（或一项更严的 type 设置）被打开，但只有一部分文件能通过。规则只对通过的文件强制执行，通不过的则留在一份例外清单上。

**Ratchet task**
- Trigger：一个每天响一次的时钟。
- Does：从例外清单上取一个文件，修到更严的检查通过，并打开一个 PR。
- Triggers：一次 automated review run。例外清单空了以后，这次 ratchet run 就没有可取的文件，迁移即完成。

一天一个小 PR，human review 就一直便宜；而这项检查只会越来越严。

## 用户报了 bug，可没人读

应用里的一个 feedback button 就是 ticket source：每一份报告它都提交成一张 ticket，上面已经带着 explore 这个 label。剩下的交给 explore run。

## 生产上的问题发现得太晚

一个 monitor（慢查询、错误率）是 ticket source。每个问题它提交一张 ticket；再看到同一个问题，就改成在那张还开着的 ticket 上评论。修复合并之后，问题要是还在，它会把这张 ticket 重新打开。

## factory 自己的 run 在失败

**Fix task**
- Trigger：orchestrator 报告一次失败的 run。
- Does：把失败的日志提交成一张 ticket；这次失败要是修得了，就试着用一个 PR 去修。
- Triggers：一次 automated review run。fix run 自己这份工作要是再失败，就什么都不触发，所以修复不会连成一串。因为改的是 factory 本身，它永远要经过 human review。

## codebase 在漂移

**Architecture task**
- Trigger：一个每晚响一次的时钟。
- Does：扫描最近的变更，找出可以重构的候选，合成一张 ticket 提交上去。
- Triggers：什么都不触发。人挑一个候选，给它打上 label，通常的那条链就从这里开始。

## 同样的错误一再回来

**Retro task**
- Trigger：一个 PR 合并了，并且做了节流：每十个已合并的 PR 才取一个。
- Does：读这个 PR、它的 ticket、它的那些 automated review，还有它的 run 日志，然后用一个 PR 提议修改 factory 自己的 instructions。
- Triggers：一次 automated review run。
