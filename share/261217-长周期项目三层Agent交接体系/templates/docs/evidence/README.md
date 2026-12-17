# README — 跨机实证证据晋升索引（可选层）

> **定位**：与 L2 `docs/handoff/LEDGER.md` 的「历史实测快照」配套，只收**可长期复用的最小证据集**，用于跨机 / 跨 Agent 复核已冻结的实测结论。
> **只复制，不移动、不改写**：原件一律留在 `.scratch/dist/`（已 gitignore）与本地只读数据集；本目录只放经筛选复制进来的副本，内容保持产出时原样。
> **可选启用**：纯软件长周期项目仅用三层交接体系即可；实证密集型项目（如 CV / 算法 / 性能调优）且多机协作时再启用本目录。

## 5 条收录规则

1. **只收文本 + 小基线**：脚本（`.py`）、报告（`.md`）、统计（`.json`）、逐样本指标（`.jsonl` / `.csv`）。全幅原始大图 / 视频、抽样可视化目录（`vis/`）、模型权重、交付压缩包（`.zip`）一律不入库。
2. **联系表例外**：`contact_sheet*.jpg`（带文字标注的缩略网格图）允许打破 `.gitignore` 的通用图片忽略，但**单张 ≤1MB**；超限须先降采样 / 降质量再晋升，并在索引表「备注」注明「降采样副本」。可在项目根目录 `.gitignore` 末尾追加以下 2 行例外规则：

```gitignore
# 证据晋升例外（单张 ≤1MB 才允许晋升，见 docs/evidence/README.md）
!docs/evidence/**/contact_sheet*.jpg
```

3. **大指标只晋升摘要**：逐样本指标文件 `>5MB` 只晋升统计摘要，并在索引表「备注」注明原文件路径与体积。
4. **原路径与原始 commit 可追**：索引表「原路径」指向本地 gitignored 原件（供执行机复现）；「原始 commit」记录产出该证据时的代码基准 commit。
5. **目录只读（append-only）**：证据一旦晋升不再就地修改；需新结论时新建轮次子目录（如 `r<NN>-<slug>/`），旧目录保留，历史由 Git 留痕。

## 目录结构示例

```text
docs/evidence/
├── README.md              # 本索引（append-only）
└── r<NN>-<slug>/
    ├── report.md
    ├── metrics_summary.json
    ├── raw_metrics_clean.jsonl
    └── contact_sheet_01.jpg
```

## 证据晋升索引表

| 轮次目录 | 文件 | 原路径（gitignored） | 用途 | 原始 commit | 备注 |
|---|---|---|---|---|---|
| `r<NN>-<slug>/` | `report.md`、`raw_metrics_clean.jsonl` | `.scratch/dist/r<NN>-<slug>/`（原件完整保留） | <一句话用途：如本轮实测结论与逐样本小基线复核> | `<short-hash>` | <小体积基线，逐样本文件 ≤5MB> |
| `r<NN>-<slug>/` | `contact_sheet_01.jpg` | `.scratch/dist/r<NN>-<slug>/vis/contact_sheet_01.jpg` | <带文字标注的缩略网格，仅供人工本地抽查，Agent 严禁读图> | `<short-hash>` | 降采样副本（≤1MB） |