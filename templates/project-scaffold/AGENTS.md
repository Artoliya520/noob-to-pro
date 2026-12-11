# AGENTS.md

> 本文件是仓库级 Agent 协作宪法：只保留「规则 + 指针」，操作细则统一放 `docs/agents/`。
> 优先级：本文件与已冻结 ADR / spec / ticket > 全局工程规则。
> 使用方法：把 `<占位符>` 替换为你的项目实际内容，删除不适用的段落。

## Git 门禁

本地 Git 仓库已启用。编码类 ticket 完成 `implement + tdd` 后，以开工前的 commit/tag 为基准执行 `code-review`（双轴：编码规范 + spec 一致性），通过后再做一次原子 commit。流程与完成标准见 `docs/agents/workflow.md`。

## Issue tracker

Issues live as local markdown files under `.scratch/<feature-slug>/` (no remote). See `docs/agents/issue-tracker.md`.

## Triage labels

Default five-role vocabulary: needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix. See `docs/agents/triage-labels.md`.

## Domain docs

Single-context: `GLOSSARY.md` (lazy) + `docs/adr/` at repo root; `CONTEXT.md` holds red lines + measured parameters. See `docs/agents/domain.md`.

## 实证原型前置

<!-- 适用场景：任何"参数拍脑袋会翻车"的领域——CV 阈值/几何测量、性能敏感模块、
     硬件交互时序等。不涉及实测的项目可删除本节。 -->

凡涉及 <SENSITIVE_CHANGE_TYPES>（如图像阈值、几何测量、耗时敏感模块）的改动：先以 `prototype` 在真实样本上实测验证，再进入 `to-spec` 与 `tdd`。

## 单仓策略

规划、代码（`src/<PROJECT_NAME>/`）、配置（`configs/`）、脚本（`scripts/`）、测试（`tests/`）与领域文档（`GLOSSARY.md`、`CONTEXT.md`、`docs/`）统一在本仓维护；原始大数据（<RAW_DATA_KIND>）走本地只读配置路径（已 gitignore），暂不拆双仓。

## 批处理与省 Token 规范

<!-- 通用工程纪律：一次违规 = 一次全量重跑风险。非批处理项目可裁剪第 3/4 条。 -->

凡遍历大样本集的脚本，遵循以下四条：

1. **强制冒烟测试（fail-fast）**：脚本必须支持 `--limit N`；首次运行先在前台跑 `--limit 3` 并打印首个样本完整字段。单样本失败立即打印完整 traceback 与文件路径并**终止退出**——禁止静默吞异常进失败清单后继续跑完。3 个样本全通过才允许全量。
2. **扫描与统计解耦**：重耗时的样本遍历（Pass 1）只负责把逐样本原始指标落盘 `raw_metrics.jsonl`（或 .csv）；统计汇总与出图脚本**只读缓存文件**。汇总逻辑有 bug 只改汇总层，严禁因报表问题重跑全量。
3. **耗时拆分统计**：性能基准测试必须拆分 I/O 耗时（如 `disk_decode_ms`）与纯计算耗时（如 `algo_compute_ms`）分别出 P50/P95，不得混算。
4. **禁止模型读图自检**：Agent 不用多模态视觉逐张读取抽样可视化图。可视化由脚本拼成 1 张带文字标注的缩略网格（如 4×4 `contact_sheet.jpg`，宽 ≤2000px），留给人工本地打开确认。

## 规划端同步简报

每完成一个里程碑或一组 ticket，在回复末尾附固定格式简报，模板见 `docs/agents/workflow.md`。

## 转贴规划端的表格与简报格式（硬约束）

凡需人工转贴给规划端复核的「实测数据表格」与「同步简报」，**禁止直接散落在普通正文里渲染**（IDE 复制会丢失 `|` 变成 Tab），必须统一封装在单个 `markdown` 代码块（三反引号围栏 + `markdown` 语言标记）内：

- 表格用标准 Markdown 管道符语法 `| 列1 | 列2 |`，表头下紧跟 `|---|---|` 分隔行；
- 「改动摘要表」与「同步简报」同属一次回执时，放进**同一个** `markdown` 代码块，便于用户一键复制；
- 代码块外只用普通文字说明结论、阻塞项与产物路径（路径不要依赖表格承载）。

## 标准交接文档规范

仓库内固定维护唯一最新交接快照：`docs/HANDOFF_LATEST.md`。每次**切换执行 Agent、完成里程碑、或准备新开规划端对话**前，覆盖更新该文件并做一次原子 commit（历史版本由 Git 自动留痕，不另建历史副本）。

任何 Agent 在收到"生成交接文档"或执行 `/handoff` 时，必须按以下固定章节输出，严格压缩在 **250 行以内**，去过程叙述，只保留可验证的硬事实。**其中节 0 必须为以下 3 行固定头，每次覆盖更新时逐字原样保留，禁止改写、精简或删除。**

```markdown
## 0. 规划端协作入口（固定头，更新交接文档时原样保留）
- **主协议**：规划端请加载并遵循已保存技能 **`cv-planner`** 接管本仓库规划、审查与指令生成。
- **离线兜底**（仅当未加载上述技能时生效）：两段式输出（工程审查与拍板 → 单个 `text` 纯文本代码块直出指令）；调用 🔒 手动技能时 `/技能名` 必须独占代码块第 1 行；严禁将规划端拆轮纪律写入执行指令。
```

1. **项目快照与核心红线**：一句话目标、L1–Ln 红线精简清单。
2. **已冻结架构与实测参数账本**：ADR-0001~最新 ADR 的一句话结论 + 冻结硬数值（关键参数、标定值、验收残差、性能 P50/P95、命名防碰撞约定等）。
3. **Git 与工作区锚点**：当前分支、最新 HEAD commit hash 与消息、`git status` 是否干净、运行环境路径与核心依赖版本。
4. **本地关键路径地图**：仓库路径、只读原始数据路径（按 `configs/paths.yaml`）、参数账本路径、Spec 与 ADR 索引路径。
5. **Ticket 进度与 Frontier 状态表**：所有票号、状态、依赖关系、最近一次测试与 `code-review` 通过基准 commit。
6. **已知坑点与外部阻塞项**：已踩过的环境/数据坑 + 等待人工/业务方回复的事项。
7. **下一棒直接开工指引**：下一个执行 Agent 立刻做什么（精确到票号/命令）、新规划端对话需要决策什么。