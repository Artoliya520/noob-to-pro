# skills/overrides —— 人工定制覆写层

本目录存放**对上游同名技能的人工定制版本**。部署时按 `upstream -> overrides -> custom`
分层叠加：此处的同名技能目录会整体覆盖 `skills/upstream/` 中的原版。

## 当前状态

本次迁移审计（上游 commit 见根目录 `UPSTREAM_META.json`）未发现需要保留的人工定制：
本地旧版与上游的差异全部为上游版本迭代（英文原文措辞更新），无中文规范注入、
无固定交接路径改写、无工具名魔改残留。因此本目录暂为空。

## 使用约定

1. 若要定制某个上游技能，把 `skills/upstream/<name>/` 整目录复制到本目录再修改，
   不要直接改 `upstream/`（该目录由 `scripts/sync-upstream.ps1` 重建，改动会被冲掉）。
2. 每次同步上游后，检查脚本打印的「overrides 与上游变更冲突」提示，
   人工三方合并：上游新增语义要吸收，本地定制语义要保留。
3. 覆写技能必须保持合法 YAML Frontmatter（`name`、`description`），
   且不得包含任何本机路径、公司/项目隐私信息（本仓库公开发布）。