# Matt Pocock 技能体系速查表

> 什么时候敲哪个 `/技能`，一张表查完。
> 技能来源：[mattpocock/skills](https://github.com/mattpocock/skills) 上游原版（本仓库 `skills/upstream/` 同步，31 个正式技能）+ 2 个自研技能（`skills/custom/`）。
> 带 🔒 的技能为 `disable-model-invocation: true`：**不会自动触发，需手动输入 `/技能名` 调用**；其余按描述自动匹配。
> 部署方法见 [README](../README.md)，新手全流程见 [README-for-noob.md](../README-for-noob.md)。

## 主链路速记（背下这一行就够用）

```text
/grill-with-docs（读仓拷问，术语进 GLOSSARY.md，关键决策落 docs/adr/）
  → 同窗口直接 /to-spec（不再追问，纯汇总成 spec.md）
  → /to-tickets（拆票）→ /implement（一次一张票）
  → /handoff（更新交接，换新窗口接力）
  → 项目收尾：project-tech-review（只读复盘吃透代码）
```

还没建仓库、纯聊想法？把起点换成 `/grill-me`。极小改动可跳过 `/to-spec` 直接 `/implement`。

## 实现与编码

| Skill | 用途 |
|---|---|
| implement 🔒 | 按 spec 或一组 ticket 执行实现 |
| implement-spec 🔒 | 按单份 spec 直接执行实现（小型工作的轻量入口） |
| tdd | 测试驱动开发：先写测试再实现，red-green-refactor |
| code-review | 以某个固定点（commit/branch/tag）为基准做双轴审查：编码规范 + 是否符合原始 spec |
| pr | 整理并产出 Pull Request（描述、变更摘要） |
| diagnosing-bugs | 疑难 bug / 性能回归的系统化诊断循环（说「诊断/debug 这个」即触发） |
| wizard | 生成交互式 bash 向导，引导人工完成配密钥、基础设施开通等只有人能做的步骤 |

注：`resolving-merge-conflicts` 已被上游正式退役，本仓库不再收录；合并冲突交给执行 Agent 按仓库规范常规处理即可。

## 规划与需求

| Skill | 用途 |
|---|---|
| grill-with-docs 🔒 | **官方主链路起点**：先读代码库再多轮拷问打磨方案；聊透的术语实时记进 GLOSSARY.md，「难逆转、有重大权衡」的架构决策自动落档 docs/adr/ 成 ADR；聊完同窗口接 /to-spec |
| grill-me 🔒 | 不读仓的强化面谈版：还没建仓库、纯聊想法时用它把需求问清 |
| grilling | 就计划/决策/想法对用户连环追问，压力测试思路（grill 触发） |
| to-spec 🔒 | 不再追问，把当前对话已敲定的细节 + ADR 直接综合成 spec 并发布到 issue 跟踪器 |
| to-tickets 🔒 | 把计划/spec 拆成一组带阻塞关系的 tracer-bullet ticket |
| to-questionnaire 🔒 | 把无法独自决定的问题变成问卷交给他人填写 |
| wayfinder 🔒 | 把超过单会话容量的大工程规划成 ticket 地图，逐个解决 |
| wait-what 🔒 | 上一条消息没说明白时，要求对方重新表述 |
| retro 🔒 | 阶段复盘：回顾做得好/不好与可改进项，沉淀经验 |

## 设计与研究

| Skill | 用途 |
|---|---|
| codebase-design | 深模块设计词汇：接口设计、接缝位置、可测性与 AI 可导航性 |
| domain-modeling | 建设领域模型：GLOSSARY.md 术语表与 ADR 的编写维护 |
| prototype | 造一次性原型验证状态模型、逻辑或 UI 方向 |
| research | 起后台代理对着高可信一手来源调研，结论落成 Markdown 存进仓库 |
| improve-codebase-architecture 🔒 | 扫描代码库找架构深化机会，出 HTML 报告并逐项深挖 |

## 协作与文档

| Skill | 用途 |
|---|---|
| triage 🔒 | 按 triage 状态机推进 issue/外部 PR，产出 agent-ready 简报 |
| handoff 🔒 | 把当前会话压缩成交接文档，供下一个会话接手 |
| teach 🔒 | 在本工作区内教用户学一个概念/技能 |
| ask-matt 🔒 | 技能路由：不确定该用哪个 skill 时问它 |
| setup-matt-pocock-skills 🔒 | 首次使用初始化：配置 issue 跟踪器、triage 标签与领域文档布局（to-spec / to-tickets / triage 依赖该配置） |
| writing-for-agents | 撰写给 agent 看的文档（skill、AGENTS.md 等）的规范参考 |

## 工程杂项（misc）

| Skill | 用途 |
|---|---|
| setup-pre-commit | 配置 pre-commit 钩子，提交前自动跑格式/静态检查 |
| git-guardrails-claude-code | 给 Claude Code 加 Git 护栏，拦截危险操作 |
| migrate-to-shoehorn | 迁移到 shoehorn 类型断言辅助方案（TypeScript 项目适用） |
| scaffold-exercises | 批量搭建练习/示例工程骨架（教学场景适用） |

## 自研技能（custom）

| Skill | 用途 |
|---|---|
| cv-planner | 规划总控端专属（仅部署到 Antigravity/Gemini 侧）：只读审查、拍板、直出执行指令；执行端不装 |
| project-tech-review | 项目做完后只读反向复盘：分层侦察产出带来源的技术解读报告 + 个人贡献亮点素材，不改任何业务代码 |

## 首次使用

先跑一次 `setup-matt-pocock-skills` 🔒：配置 issue 跟踪器（GitHub/GitLab/本地）、triage 标签与领域文档布局。`to-spec` / `to-tickets` / `triage` 等依赖该配置。