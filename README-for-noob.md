# 新手小白 10 分钟无脑落地指南

> 零基础也能照着抄作业跑起来的 AI 写项目实战手册。
> 不需要懂任何架构名词，跟着往下抄就行。想看完整原理再回 [README.md](./README.md)。

## 一、先用大白话讲明白：这套方法为什么管用

你以前用 AI 写项目大概是这样的：把想法一股脑丢进对话框，让它「帮我把整个项目写出来」。前 10 分钟很爽，后面它开始忘记你说过的要求、改东墙拆西墙，最后留下一堆你自己都看不懂的代码。

问题不在 AI 笨，在于你让它**一个人干了整个施工队的活**。这套方法就是把施工队配齐：

| 工地角色 | 对应本仓库的东西 | 干什么 |
|---|---|---|
| 只画图纸的架构师 | 网页端 Gemini（贴上 `prompts/gemini-web-cv-planner.md`） | 只想方案、挑毛病、拍板，**不动手写代码** |
| 专心敲代码的程序员 | CodeBuddy / Trae | 拿着图纸干活，干完自测，**不许私自改图纸** |
| 施工红线 | `rules/agent_rule.txt`（全局规则） | 「先想后写、别乱动无关代码」等铁律，贴一次永久生效 |
| 毛坯房骨架 | `templates/project-scaffold/` | 新项目开工前先复制进去，AI 进屋就知道规矩 |
| 交接班记录本 | 项目里的 `HANDOFF_LATEST.md` | 换窗口、换电脑、换 AI，看这个本子就能接着干 |

记住一句话：**AI 是工人，规矩写进文件里才是管理。** 口头叮嘱会忘，文件不会。

## 二、路线 A（最推荐 · 真无脑，3 分钟）：发一段话，让 AI Agent 全程代装

只要你有任意一个能操作本地终端的 AI Agent（CodeBuddy / Trae / 豆包工作 / Cursor 都行），把下面整段复制发给它，剩下全是它的事：

```text
请帮我一键安装 noob-to-pro 工程技能包，按以下步骤执行，每步完成后简要汇报：

1. 克隆仓库 https://github.com/Artoliya520/noob-to-pro.git 到 <目标目录>（我没指定的话，默认放当前工作区同级目录，并告诉我实际路径）。
2. 探测本机已安装哪些 AI 工具的全局技能目录：CodeBuddy（%USERPROFILE%\.codebuddy\skills）、Trae CN（%USERPROFILE%\.trae-cn\skills）、Antigravity（%USERPROFILE%\.gemini\config\skills）、Claude Code（%USERPROFILE%\.claude\skills）、Codex（%USERPROFILE%\.agents\skills）。只把真实存在的工具设为 "enabled": true，未安装的保持 false，严禁新建空目录。
3. 参考仓库里的 local-targets.example.json 生成本机 local-targets.json（该文件已被 gitignore，不会入库）。
4. 先运行 powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Profile all -DryRun 把部署预览给我看；我确认无误后再正式执行 powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 -Profile all（脚本写入前会自动备份我原有的技能）。
5. 把 templates/project-scaffold/ 里的全部文件复制到我的项目目录 <项目目录>（没有就帮我新建一个空文件夹）；已存在的同名文件（如 .gitignore、AGENTS.md）不要覆盖，列出来让我手动合并。
6. 部署完成后，把 rules/agent_rule.txt 的全文打印出来，提醒我粘贴到工具的「全局规则（Global Rules / User Rules）」设置里。
```

它装完后你只剩两件手工事：把打印出来的全局规则贴进设置；想配「架构师」的话，把 `prompts/gemini-web-cv-planner.md` 全文贴进网页版 Gemini 的 Gem。然后直接去第五节抄话术开干。

## 三、路线 B（零命令行 · 5 分钟轻量试水）：纯手动复制

不想跑任何脚本、先轻量试试水？全程网页 + 复制粘贴。

1. **下载本仓库**：GitHub 页面右上角绿色 `Code` 按钮 → `Download ZIP` → 解压到任意目录。
2. **配「架构师」**：打开网页版 Gemini，创建一个 Gem（或保存的指令），把解压目录里 `prompts/gemini-web-cv-planner.md` 的**全文**粘贴进去保存。以后所有「想方案、做决定」的事都问它。
3. **配「程序员」**：打开 CodeBuddy 或 Trae 的设置，找到「全局规则 / User Rules」，把 `rules/agent_rule.txt` 的**全文**粘贴进去保存。
4. **搭骨架**：用文件资源管理器把 `templates/project-scaffold/` 里的所有文件复制进你的项目文件夹（没有项目就新建一个空文件夹）。里面的 `<占位符>` 先不用管，AI 开工时会问你。

搞定。下面第五节直接抄话术开干。**注意：第五节的 `/技能` 指令需先完成路线 A 或 C 部署 Skills 才能用；未部署前只能用自然语言描述同样的任务——把代码块里 `/技能名` 下面的那段话直接发给 AI 即可。** 试水顺利后，随时可回路线 A 补装完整 Skills。

## 四、路线 C（手动跑脚本 · 可控进阶版）：自己敲命令，每一步自己把关

想完全掌控每一步？自己克隆、自己改配置、自己跑脚本。这一步把几十个现成「工作手法」（Skills）装进你的 AI 工具，让它们会按标准流程拆任务、写测试、做审查。

```powershell
# 1. 克隆仓库（装过 Git 就行）
git clone https://github.com/Artoliya520/noob-to-pro.git
cd noob-to-pro

# 2. 复制配置模板，改名成本机配置
Copy-Item local-targets.example.json local-targets.json

# 3. 用记事本编辑配置：没安装的工具把 "enabled" 改成 false（模板默认启用 CodeBuddy / Trae / Antigravity）
notepad local-targets.json

# 4. 先 DryRun 预览：只打印计划，不写任何文件
.\scripts\deploy.ps1 -Profile all -DryRun

# 5. 确认无误后一键安装（写入前会自动备份你原有的技能，放心跑）
.\scripts\deploy.ps1 -Profile all
```

**常见问题**：

- 报错「禁止运行脚本 / cannot be loaded because running scripts is disabled」→ 在当前窗口先跑一句再重试：
  ```powershell
  Set-ExecutionPolicy -Scope Process Bypass
  ```
  （只对当前窗口生效，关掉就恢复，最安全。）
- 报错「git 不是内部或外部命令」→ 把 `git` 换成你的 Git 完整路径，或先安装 Git。
- 想先看看会改什么再动手 → 加 `-DryRun` 参数，只打印计划不写文件。

脚本只负责装 Skills，装完还差三件手工事：① 把 `rules/agent_rule.txt` 全文贴进 CodeBuddy / Trae 的「全局规则」；② 把 `prompts/gemini-web-cv-planner.md` 全文贴进网页版 Gemini 的 Gem；③ 把 `templates/project-scaffold/` 复制到你的项目目录（已有同名文件先备份再合并）。做完再去第五节抄话术。

## 五、抄作业话术：从第一轮到交付

按真实顺序来。「架构师」= 网页 Gemini，「程序员」= CodeBuddy / Trae。每个代码块整段复制即用，`<尖括号>` 换成你自己的内容。不确定什么时候该敲哪个 `/技能`？查 [Matt Pocock 技能体系速查表（docs/SKILLS_CHEATSHEET.md）](./docs/SKILLS_CHEATSHEET.md)。

首次在项目里先运行 `/setup-matt-pocock-skills`（已复制脚手架可跳过），配好工单跟踪器与文档布局。

### ① 盘清需求并落盘关键决策（对程序员说 `/grill-with-docs`）

已经有项目仓库了？直接上 `/grill-with-docs`——它是官方主链路的起点：AI 会**先读代码库**，再对你多轮拷问。聊透的专有术语会实时记进 `GLOSSARY.md`（术语表）；遇到「难逆转、有重大权衡」的关键架构决策，会自动落档到 `docs/adr/` 变成 ADR。越聊，项目的「说明书」越厚实，后面谁接手都不用重新解释。

```text
/grill-with-docs

我想做 <一句话需求>。请先读代码库和已有文档，再连环拷问我：目标用户、核心功能、不做什么、模块边界、验收标准，全部问清楚；聊透的术语记进术语表，关键架构决策落成 ADR。本轮只盘方案，不写代码。
```

如果连仓库都还没建、只是纯聊想法，改用 `/grill-me`：它不读代码，专注把模糊想法问成一份需求小结，问完可以贴给「架构师」审一遍拍板。

### ② 同窗口无缝把结论写成方案书（对程序员说 `/to-spec`）

`/grill-with-docs` 聊完**不要立刻清窗口**！直接在同一个对话里输入 `/to-spec`——它不会再拷问你，只把刚才对话里敲定的全部细节 + 刚落档的 ADR，汇总成一份正式的规格方案书 `spec.md`：

```text
/to-spec

请把本轮对话敲定的全部细节与刚落档的 ADR 汇总并保存到本地 spec.md（若已配置工单跟踪器可一并同步）。
```

极小改动（改个文案、调个参数）也可以跳过 `/to-spec`，直接进第 ⑤ 步 `/implement`。

### ③ 拆小任务（对程序员说 `/to-tickets`）

```text
/to-tickets

请把第 ② 步产出的 spec.md 拆成可独立验收的小任务清单，每个任务一张票，写清完成标准和建议顺序。本轮不写代码。
```

### ④ 把 spec 与票贴给架构师审核拍板（对架构师说）

写码前最后一道闸：把第 ② 步的 spec.md 和第 ③ 步的票清单全文贴给「架构师」，让它审一遍再开工。

```text
这是刚产出的 spec.md 与票清单，请审核：模块边界是否合理、验收标准是否可判定、拆票顺序与依赖是否正确。有问题给出修改指令；没问题请明确拍板「按此执行」。
```

架构师要求修改就回第 ② / ③ 步改完再审；拍板通过才进入第 ⑤ 步。

### ⑤ 写代码并自测（对程序员说 `/implement`，一次只给一张票）

```text
/implement

请实现第 <N> 号票：<票的内容>。
要求：先读 spec.md 对应章节；写完跑通测试；只改这张票涉及的代码；完成后按 AGENTS.md 规范提交一次 commit 并汇报结果。
```

### ⑥ 换新窗口防失忆（交接班记录本）

一张票做完、或对话开始变卡变傻，就收尾换窗口。收尾前对程序员说：

```text
/handoff

请把当前进度更新到 docs/HANDOFF_LATEST.md：做完了什么、代码提交到哪个 commit、下一步该干什么，然后提交。
```

然后**新开一个干净窗口**，第一句永远是：

```text
请先读取 docs/HANDOFF_LATEST.md、CONTEXT.md 和相关任务票，确认当前进度后，按「下一棒指引」继续干活。
```

### ⑦ 项目做完，倒推学懂代码（对程序员说 `project-tech-review`）

项目跑起来不等于你学会了。最后一步让 AI 当老师，把整个项目拆给你看：

```text
请用 project-tech-review 技能解读 <项目目录路径>。
我实际独立完成的部分是 <如实说明>。请产出带来源的技术解读报告和我的贡献亮点素材，两份报告输出到 <仓库外目录>（不要写进项目仓库）。只读分析，不要改任何代码。
```

对着报告把每个核心模块问一遍「为什么这么写」，这个项目才真正变成你的。

## 六、新手最容易踩的 4 个大坑

1. **别在一个窗口聊到底**。聊得越久 AI 越容易忘事。换任务就换窗口，进度靠 `HANDOFF_LATEST.md` 接力，不靠聊天记录。
2. **别让 AI 一次改整个仓库**。一次一张票、改完跑测试再提交。一口气大改 = 出问题不知道是哪步坏的。
3. **别让总控既当裁判又当运动员**。想方案的 AI 不写代码，写代码的 AI 不改方案。同一个 AI 边写边改方案，会悄悄把难做的部分改成好做的样子糊弄你。
4. **做完一定要复盘学懂**。跳过第 ⑦ 步，项目是 AI 的，不是你的；下次要讲清这个项目、做维护、改需求，全都会露馅。

**避坑口诀：勤换窗口、小步快改、脑手分开、做完复盘。**

## 七、卡住了怎么办

- AI 不守规矩 → 检查全局规则贴了没、项目里有没有 `AGENTS.md`。
- 报错看不懂 → 原样贴给「架构师」，把它给的指令复制给「程序员」。
- 想搞懂原理 → 回 [README.md](./README.md) 看架构图，再读 [docs/WORKFLOW_GUIDE.md](./docs/WORKFLOW_GUIDE.md)。