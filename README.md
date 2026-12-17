# noob-to-pro

**简体中文** | [English](./README.en.md)

**从「把需求丢给 AI 然后看着它写崩」，到独立交付真实工程项目（Noob to Pro）。** 靠的不是更强的模型，而是工程纪律：强模型只读总控（规划 / 审查 / 拍板），高性价比执行端专心写码；全局工程规则 + 脱敏项目脚手架把约定固化进文件；多端 Skills 一键同步分发，踩坑经验与交接状态持续沉淀。

> 👶 **第一次用 AI 完整做一个项目？不想看下面这堆目录与脚本说明？直接点这里看 👉 [新手小白 10 分钟无脑落地指南（README-for-noob.md）](./README-for-noob.md)**

## 三大功能区（三抽屉导航）

| 抽屉 | 里面有什么 | 什么时候用 |
|---|---|---|
| 🛠 **工具引擎区** | `skills/`（上游原版 + 定制 + 自研）、`profiles/`（角色清单）、`rules/`（全局工程规则）、`scripts/`（同步与分发脚本） | 一键拉取最新技能、按角色分发到 CodeBuddy / Trae / Antigravity。与文章区零耦合，只想要工具就只拿这四个目录 |
| 📐 **项目模板与复盘区** | `templates/project-scaffold/`（AGENTS / CONTEXT / 交接 / ADR / 工单脚手架）、`prompts/`（网页端 Gemini 总控原文）、`skills/custom/project-tech-review`（项目反向复盘技能） | 开新项目：复制脚手架搭骨架；做完项目：用 `project-tech-review` 反向吃透架构、数据流与技术细节 |
| 📚 **经验分享区** | `docs/WORKFLOW_GUIDE.md`（实战工作流手册）、`docs/SKILLS_CHEATSHEET.md`（技能速查表）、`share/`（一专题一文件夹沉淀的 AI 实战经验与进阶方案，含可复用 `templates/` 增量模板，带标签与验证状态） | 持续更新的 AI 实战技巧：拆会话防 Token 爆炸、多 Agent 分工、交接接力、踩坑记录 |

## 为什么做这个仓库

把整个需求一次性丢给 AI，然后看着它在第 300 行开始遗忘第 30 行的约定——这是大多数人用 AI 写代码的日常。常见的坑：**上下文爆炸**（一个会话塞满需求报错闲聊）、**口头交代规则**（换个窗口全部归零）、**规划执行不分**（模型边写代码边偷改架构）、**没有交接机制**（换会话一切从头解释）。

答案不是「更强的模型」，而是**工程纪律**：规则写进文件、决策冻结成 ADR、状态沉淀进交接文档、技能按角色分发。模型只是执行者，纪律才是团队的骨架。

## 核心架构

```
┌─────────────────────────────────────────────────────────────┐
│  强模型只读总控（Gemini / Antigravity + cv-planner 技能）      │
│  · 只做规划 / 审查 / 诊断 / 拍板，不写业务代码                 │
│  · 产出：spec、tickets、审查结论、下一轮精准指令               │
└──────────────────────────┬──────────────────────────────────┘
                           │ 标准化指令（text 代码块直出，
                           │  🔒 技能名独占首行触发）
                           ▼
┌─────────────────────────────────────────────────────────────┐
│  高性价比执行端（CodeBuddy / Trae / WorkBuddy）                │
│  · rules/agent_rule.txt（Karpathy 全局工程规则）              │
│  · Matt Pocock Skills（implement / tdd / code-review / ...）  │
│  · 项目内 AGENTS.md + docs/agents/*（仓库级协作宪法）          │
└──────────────────────────┬──────────────────────────────────┘
                           │ 每轮收尾：原子 commit + 同步简报
                           ▼
┌─────────────────────────────────────────────────────────────┐
│  状态沉淀层（换窗口 / 换电脑 / 换 Agent 无缝接力）             │
│  · docs/HANDOFF_LATEST.md（唯一最新交接快照，≤250 行）        │
│  · docs/adr/（已冻结架构决策，新数据证伪才推翻）               │
│  · GLOSSARY.md（术语表）+ CONTEXT.md（红线 + 实测参数账本）    │
└─────────────────────────────────────────────────────────────┘
```

角色隔离由 `profiles/` 清单硬保证：**执行端永远拿不到 `cv-planner`（总控技能），规划端永远拿不到 `implement` / `implement-spec` / `tdd`（写代码技能）**，部署脚本内置违规即终止的校验。

**核心主链路一行流**：`/grill-with-docs`（读仓拷问，术语进 `GLOSSARY.md`，关键决策落 `docs/adr/`）→ 同窗口 `/to-spec` → `/to-tickets` → `/implement`（一次一张票）→ `/handoff`（更新交接，换新窗口接力）→ 收尾 `project-tech-review` 复盘。详见 [Matt Pocock 技能速查表](docs/SKILLS_CHEATSHEET.md)。

## 三步快速上手

### ① 导入全局规则

把 `rules/agent_rule.txt` 全文粘贴到每个执行 Agent 的「全局规则 / User Rules」设置里（CodeBuddy、Trae 均有全局规则入口）。五条 Karpathy 式纪律（先想后写、最简实现、外科手术式改动、目标驱动验证、中文代码导读）对所有项目生效。（纯英文注释/导读版见 [`rules/agent_rule.en.txt`](./rules/agent_rule.en.txt)。）

### ② 一键部署 Skills

```powershell
# 1. 复制配置模板，填入你本机各 Agent 的技能目录路径
Copy-Item local-targets.example.json local-targets.json
notepad local-targets.json   # 路径支持 %USERPROFILE% 占位

# 2. 先 DryRun 看计划（不写任何文件）
.\scripts\deploy.ps1 -Profile all -DryRun

# 3. 确认无误后实际分发（写入前自动全量备份到 %USERPROFILE%\skill-backups\）
.\scripts\deploy.ps1 -Profile execution   # 升级 CodeBuddy / Trae
.\scripts\deploy.ps1 -Profile planning    # 升级 Antigravity
```

没有 Antigravity？把 `prompts/gemini-web-cv-planner.md` 原文配置成网页端 Gemini 的 Gem / 保存技能，即可获得同款规划总控。

**支持客户端与默认目录对照表**：

| 客户端 | 角色 | 默认技能目录 | 模板默认状态 |
|---|---|---|---|
| CodeBuddy | execution | `%USERPROFILE%\.codebuddy\skills` | 启用 |
| Trae CN | execution | `%USERPROFILE%\.trae-cn\skills` | 启用 |
| Antigravity | planning | `%USERPROFILE%\.gemini\config\skills` | 启用 |
| Claude Code | execution | `%USERPROFILE%\.claude\skills` | 关闭（opt-in） |
| Codex CLI | execution | `%USERPROFILE%\.agents\skills` | 关闭（opt-in） |
| DSH（DeepSeek Harness） | execution | `%USERPROFILE%\.dsh\skills` | 关闭（experimental） |

- **新接入客户端**：在 `local-targets.json` 把对应目标的 `enabled` 改为 `true`，再跑 `deploy.ps1` 即可；`enabled: false` 的目标会被 `SKIP (disabled)`，不创建目录、不备份。也可用 `-Target` 精准分发，如 `.\scripts\deploy.ps1 -Target claude-code,codex`。注意：**`-Target` 不会覆盖 `enabled: false`**，需先把该目标的 `enabled` 改为 `true` 再分发。
- **DSH 为 experimental**：需先启用 `@deepseek-ai/dsh-skill`、`@deepseek-ai/dsh-skill-filesystem`、`@deepseek-ai/dsh-tool-skill` 插件；注意 DSH 对技能 description 有默认 500 字符截断限制，超长描述的触发语义可能被截断。

> **工位机极简拉取**：如果以后 `share/` 经验库变大，而你只想在另一台机器上拿技能工具，用稀疏检出只拉四个引擎目录：
>
> ```powershell
> git clone --sparse <你的仓库地址> noob-to-pro
> cd noob-to-pro
> git sparse-checkout set skills profiles scripts rules
> ```

### ③ 初始化新项目 / 复盘旧项目

```powershell
# 开新项目：复制脱敏脚手架到新项目根目录
# /E 含子目录；/XC /XN /XO 跳过所有已存在的同名文件，只补缺失、不覆盖
robocopy templates\project-scaffold <你的项目目录> /E /XC /XN /XO
```

被跳过的已有文件（如 `.gitignore`、`AGENTS.md`）请先备份，再手动比对合并脚手架版本，别丢了自己的规则。

新项目里让执行 Agent 运行 `/setup-matt-pocock-skills` 补全工单/分诊/领域文档约定，把 `<占位符>` 替换成实际内容。

做完项目想真正吃透代码？对执行 Agent 说「用 project-tech-review 解读 <项目目录>」——只读分层侦察，产出带来源的技术解读报告 + 个人贡献亮点素材，AI 写的每一行都不再是黑盒。

## 日常维护

```powershell
# 同步上游最新原版（重建 skills/upstream/，不碰 overrides/custom；
# 结束打印新增/删除/变更与 overrides 冲突提示）
.\scripts\sync-upstream.ps1              # PATH 里没有 git 时加 -GitPath <git.exe 路径>

# 同步后重新分发
.\scripts\deploy.ps1 -Profile all -DryRun
.\scripts\deploy.ps1 -Profile all

# 可选：-Prune 删除目标目录中清单外的技能（默认保留；删除前已自动备份）
.\scripts\deploy.ps1 -Profile execution -Prune
```

定制某个上游技能：把 `skills/upstream/<name>/` 复制到 `skills/overrides/<name>/` 再改，**永远不要直接改 `upstream/`**（会被下次同步冲掉）。每次同步后按脚本提示做三方合并。

## 安全约定

- 所有实际写入前，目标技能目录自动全量备份到 `%USERPROFILE%\skill-backups\deploy-<时间戳>\`；
- `local-targets.json`（本机真实路径）已 gitignore，**严禁提交**；
- 本仓库公开发布：不收任何含本机路径、公司/项目隐私的技能或文档。

## 延伸阅读

- [docs/WORKFLOW_GUIDE.md](docs/WORKFLOW_GUIDE.md)：拆会话防 Token 爆炸、规则落盘、规划执行分工、交接无缝接力。
- [docs/SKILLS_CHEATSHEET.md](docs/SKILLS_CHEATSHEET.md)：Matt Pocock 技能体系速查表——什么时候敲哪个 `/技能`，一张表查完。
- [share/README.md](share/README.md)：经验分享总目录（一专题一文件夹沉淀的 AI 实战经验与进阶方案，含可复用模板，带标签与验证状态）。
- 上游技能库：[mattpocock/skills](https://github.com/mattpocock/skills)（MIT License）。

## 致谢与开源协议（Credits & License）

- **上游核心技能**：[mattpocock/skills](https://github.com/mattpocock/skills)（MIT License）——本仓库 `skills/upstream/` 直接同步自 Matt Pocock 的开源工程技能库，完整保留其原版许可证声明（见 [skills/upstream/LICENSE](skills/upstream/LICENSE)）。
- **早期落地启发**：[gongyijie85/mattpocock-skills-dsh](https://github.com/gongyijie85/mattpocock-skills-dsh)——感谢作者早期对 Matt Pocock Skills 的实践与整理启发；本仓库为适配多端客户端，后续改为直接同步上游原版技能，未包含该仓库的 DSH 适配代码。
- **全局工程规则灵感**：`rules/agent_rule.txt` 的工程思维原则改编自社区整理的 Andrej Karpathy LLM 编码实践建议。
- **本仓库协议**：本仓库原创脚本、文档、脱敏模板与自研技能采用 MIT License（见根目录 [LICENSE](LICENSE)）；`skills/upstream/` 沿用上游原版 MIT License。