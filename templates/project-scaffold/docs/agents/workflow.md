# 工作流规则（workflow）

> `AGENTS.md` 各节的操作细则。单一事实来源：本文。AGENTS.md 只保留指针。

## 1. Git 门禁（git gate）

每个编码类 ticket 的完成定义 = 实现 + 审查 + 原子提交，缺一不可：

1. **开工前**：记录当前基准点——`git rev-parse --short HEAD`（或最近的 tag）写进 ticket 的 `Status:` 行。
2. **实现**：按 `implement` / `tdd`（red-green-refactor）完成编码，测试全绿。
3. **审查**：以开工基准点为 diff 基准执行 `code-review`——双轴检查：仓库编码规范 + 是否符合原始 spec/issue 要求。审查问题修复后重跑，直到无阻塞问题。
4. **提交**：一次原子 commit（一个 ticket 一个 commit，message 用 `feat:/fix:/chore:/docs:` 前缀 + ticket 号）。

完成标准：`git status` 干净、code-review 无阻塞项、commit hash 已回填 ticket。

## 2. 单仓策略

- 布局：规划文档（`CONTEXT.md`、`docs/adr/`、`.scratch/**/*.md`）+ 代码（`src/<PROJECT_NAME>/`）+ 配置（`configs/*.yaml`）+ 脚本（`scripts/`）+ 测试（`tests/`）全部在本仓。
- 大文件边界由 `.gitignore` 守护：原始采集数据、派生图片/视频与 `*.jsonl` 逐样本缓存不入库但保留本地；`configs/*.yaml`、`manifests/*.json`、`docs/**`、`.scratch/**/*.md` 均为追踪对象。
- 原始数据通过本地配置路径读取（如 `configs/paths.yaml` 记录绝对路径），代码内不得硬编码数据路径；原始数据目录只读，禁止改写。
- 暂不拆双仓；若后续数据量迫使拆仓，先出 ADR。

## 3. 实证原型前置（prototype-first）

触发条件（任一）：<参数选取类改动>、<测量/精度类算法>、<性能预算内的耗时敏感模块>。

顺序：`prototype` 在**真实样本**上跑通并输出实测数字（参数合理域、精度、耗时）→ 数字写进 ticket/spec → `to-spec` → `tdd`。

完成标准：原型实测指标覆盖 spec 中对应验收值，无"拍脑袋参数"进入正式实现。

## 4. 规划端同步简报（sync briefing）

每完成一个里程碑或一组 ticket，回复末尾附以下固定格式（五项，缺项写"无"）：

```
## 同步简报
- 已完成票号：<ticket ids>
- Git commit：<short hash>（<tag 如有>）
- 实测关键指标：<数字，如召回/耗时/精度>
- 新增/修改 ADR：<ADR 编号与标题，无则"无">
- ready-for-human 阻塞：<等用户/业务方决策的事项，无则"无">
```