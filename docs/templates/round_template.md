# 第 N 轮 — <轮次名称>

> **使用说明**:将本模板复制到 `docs/planning/round_<N>_plan.md`(计划阶段)和
> `docs/reports/phase_<N>.md`(报告阶段),保留所有标题,逐节填写。**任何标题不得删除**:
> 留空时写 `n/a` 或 `none`,不要省略 —— 空白本身就是信号。

---

## 范围(Scope)

- **任务**:<例 "相机-only BEV 3D 检测";后续轮次 "相机+LiDAR 融合 BEV">
- **数据集快照**:<例 "nuScenes v1.0-trainval,官方 train/val split";vertical-slice 用 v1.0-mini> —
  转换产物 commit / freeze tag:<填入>
- **参与模型(bake-off 轨道)**:<列出本轮全部架构 + 配置尺寸 + 来源仓库 + commit>
- **本轮排除**:<明确不做的事,例如 "不做 LiDAR 融合、不做真实 rig 适配、不调 BEV grid 范围"——
  把"不在范围"写出来,避免范围漂移>
- **dev 算力**:<例 "默认单 RTX 4090 D 24GB;某候选需要时租多卡,记录 GPU-hours">

## 预承诺决策规则(Pre-committed decision rules)

> **关键**:本节必须在训练**开始前**写完并提交。训练完成后**只允许**应用、不允许修改。
> 允许修改的唯一路径是开下一轮。

按优先级编号(bake-off 同时评 **训练可行性** 与 **部署可行性**):

1. **精度主阈值**:<例 "候选在 nuScenes val NDS ≥ 0.40 视为合格基线">
2. **训练可行性门槛**:<例 "必须在单 4090 24GB 上以 ≤ X GPU-hours 收敛到合格基线,否则降级为
   '需租卡' 标注,不淘汰但记成本">
3. **部署可行性门槛**:<例 "ONNX 导出成功 + TRT engine 在 Orin 构建成功 + 估算 ≤ Y ms/帧;
   deformable-attention 等阻塞算子需有插件路径,否则标 'deploy-blocked'">
4. **平局规则**:<例 "NDS 差距 < 2 pp 时,优先 (a) 部署可行性 > (b) 许可证(Apache/MIT > GPL)>
   (c) 向 BEVFusion 融合终局可扩展性">

## 训练轨道(Tracks)

| 轨道(model+size) | 启动脚本 | venv / 环境 | 备注 |
|---|---|---|---|
| <bevdet-r50> | <scripts/training/train_bevdet.sh> | <BEVDet/.venv 或共享> | <主部署候选;vertical-slice 先行> |
| <streampetr-r50> | <...> | <...> | <精度/效率候选> |
| <bevformer-small> | <...> | <...> | <精度天花板探针;可能需租卡> |

> **每条轨道的运行目录都必须有 `args.yaml`/resolved config + `SEED.txt`**(轮次复现性硬约束;
> SEED.txt 在训练 START 前预写,resume 不重写)。**评估产出 `runs/<model>/<run_id>/metrics.json`**
> (nuScenes NDS/mAP/TP-errors dump)—— 这是 `bev-reviewer` + `check_bev_coverage.py` 的 review target。

## 评估矩阵(Eval matrix)

每条轨道完成后,**完整**填写;缺哪条说明为什么没做。

| 维度 | 说明 | 是否完成 |
|---|---|---|
| 精度(nuScenes val) | NDS / mAP / per-class AP / mATE·mASE·mAOE·mAVE·mAAE | <Y/N + 链接到 metrics.json> |
| 训练成本 | config 尺寸、收敛 epoch、峰值 VRAM、GPU-hours、是否 4090-feasible | <Y/N> |
| 部署可行性 | ONNX 导出 / TRT 构建 / 估算 Orin ms-帧 / 阻塞算子 | <Y/N> |

特别关注的弱类(nuScenes 常见:bicycle / motorcycle / pedestrian / traffic_cone / barrier):
<列出 per-class AP>。

## 决策应用(Decision applied)

- **入选基线**:<最终选定的模型 + 配置>
- **触发的规则**:<规则 1/2/3/4 中具体哪条,用一句话引用规则原文>
- **被淘汰 / 降级的轨道**:<列出 + 一句话原因(精度不达标 / deploy-blocked / 需租卡成本过高)>

如果**没有**轨道达标:<明确写"无入选;触发回退路径 X",不要装作没事>。

## BEV 评审覆盖(BEV review coverage)

- **覆盖率**:所有已评估 `(model/run_id)` 的 ledger 状态 = `current`(不允许 `never` / `stale`)。
- **bev-reviewer 关键发现摘要**:<3-5 条 bullet,引用 `runs/_review/summary.md`>。
- **coverage-gaps(若有 deferral)**:<列出绕过门禁推迟评审的 run + `bypass_log.csv` 行号 + 理由>。

## 结转下一轮(Carry-forward to Round N+1)

> **不允许写 "TBD"**。每条都必须可执行、可量化。

- [ ] <项目 1:例 "R2 接入真实 5 相机 rig,需 calibration 仓库交付旋转外参(当前 R0.6(b) pending)",
  含验收标准>
- [ ] <项目 2:例 "入选模型走完整 Orin 部署集成(本轮只做 feasibility 探针)">

## 报告(Report)

- 计划文档:`docs/planning/round_<N>_plan.md`
- 阶段报告:`docs/reports/phase_<N>.md`
- 变更记录:在阶段报告内"变更记录"章节追加,不允许覆盖历史。

## 团队签字(Team sign-off)

| 角色 | 必经环节 | 完成 |
|---|---|---|
| 计划 | C1 `codex-plan-conflictor` 迭代对抗至 `VERDICT: AGREED` | <Y/N + 轮数> |
| 选型(若有) | E3 `oss-tool-vetter`(三方研究 + 许可/部署门禁)→ C1 | <Y/N> |
| 训练/评估 | A1 `ml-engineer` 完成轨道;A2 `data-scientist` 解读指标 | <Y/N> |
| 关键代码 | B2 `code-reviewer` + C3 `codex-review-conflictor` 均 AGREED | <Y/N / n/a> |
| 评审覆盖 | D1 `bev-reviewer` ledger 全 `current` | <Y/N> |
| 报告 | C2 `codex-report-conflictor` 迭代对抗至 `VERDICT: AGREED` | <Y/N + 轮数> |
