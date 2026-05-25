# 团队成员名册 — 相机+LiDAR BEV 检测项目

> **状态:生效中**。本项目承袭 sibling 仓库 `../traffic-light/` 与 `../calibration/`
> 的代理 + 钩子工作模式,并整合 calibration 的两项增强:**三方并行调研**与
> **迭代式对抗循环(VERDICT 门控)**。
> `.claude/` 整个目录(代理、钩子、settings)per-machine / gitignored;本文档与
> [`agent_design.md`](./agent_design.md)、[`../templates/round_template.md`](../templates/round_template.md)
> 入仓,作为团队共识(实现 = 本机配置,文档 = 共识)。

## 组建该团队的原因

- 单人开发(你本人),处于 MVP 前研发阶段,为明泰自动驾驶系统交付 BEV 感知组件。
- **OSS-first**:不从零造 BEV 检测器 / 优化器,而是集成、封装、评估成熟开源仓库
  (mmdetection3d 家族:BEVDet / StreamPETR / BEVFormer / BEVFusion 等)。
- **分步路线**:R1 = 在公开数据集 nuScenes 上做相机-only BEV 多模型 bake-off(评估每个
  模型的**训练**与**部署**可行性)→ 后续轮次扩展到真实 5 相机环视 rig → 最终目标
  相机+LiDAR 融合 BEV。
- 多模型并行训练,共用一份评估管线(nuScenes NDS/mAP)。
- 边缘部署到 Jetson AGX Orin(CUDA Linux ARM SoC)。
- 轮次迭代方法论 + 研究驱动(有论文产出意图)。

目标是 **12 名核心专家分 4 个集群 + 3 名调研/选型专家(集群 E)+ 我作为队长**。

---

## 集群 A — 实施核心(4 名)

负责实际构建:训练、脚本、评估、导出。来源:`wshobson/agents` 市场插件。

| ID | 代理 | 来源 | 职责 | 何时调用 | 关联文件 |
|---|---|---|---|---|---|
| **A1** | `ml-engineer` | `machine-learning-ops` | PyTorch / mmdetection3d / BEV 训练 / ONNX / TensorRT / 边缘推理 | 启动新训练轨道;新增导出流程;延迟/精度回归;混合精度调优 | `scripts/training/`, `configs/`, 训练框架 glue, `weights/` |
| **A2** | `data-scientist` | `machine-learning-ops` | nuScenes EDA、类别不平衡、评估指标(NDS/mAP/mATE...)解读、消融设计 | 轮次范围锁定前(数据集统计);训练后(per-class AP 分析);设计消融时 | `data/`, `runs/<model>/<run_id>/metrics.json` |
| **A3** | `mlops-engineer` | `machine-learning-ops` | 何时/如何升级到 W&B / MLflow / DVC;多 run 追踪 | 实验数量超出文本日志承载;多模型并行;CI/CD 值得搭建 | `runs/`, `weights/` |
| **A4** | `cpp-pro` | `systems-programming` | 现代 C++、TRT 插件构建(deformable attention 等)、Orin 部署代码 | C++ / 部署 bug;新架构需要自定义 TRT 算子;性能优化 | 未来 `inference/cpp/`, TRT 插件 |

---

## 集群 B — 质量 / 评审(3 名)

只评审,不构建。

| ID | 代理 | 来源 | 职责 | 何时调用 |
|---|---|---|---|---|
| **B1** | `architect-review` | `comprehensive-review` | 系统设计层评审 | 结构性决定前:模型/backbone 选择、BEV grid 范围/分辨率、融合策略、与下游集成边界 |
| **B2** | `superpowers:code-reviewer` | `superpowers`(已装) | 阶段完成后对照计划 + 项目规范的评审 | 完成某轮步骤后;落地非平凡修复后;多文件改动合入前 |
| **B3** | `debugger` | `debugging-toolkit` | 根因分析 | NaN loss;NDS 崩塌;导出失败;性能悬崖;测试失败不暴露原因 |

> B2 选用 `superpowers:code-reviewer`(非 `comprehensive-review:code-reviewer`):前者"完工后对照
> 计划"框架与轮次方法论天然契合;后者偏安全/性能(本项目当前无 API / 服务 / PII),按需备用。

---

## 集群 C — Codex 对抗者 + PM 分解器(4 名,read-only 包装)

来自 codex 插件(GPT 系列)的对抗式第二意见,对冲主会话确认偏误。每位是对
`codex-companion.mjs` 运行时的薄包装,**禁用 `--write`**;对抗 conflictor 末尾强制输出
`VERDICT: AGREED|REVISE` 单行(供主会话正则匹配判定循环终止)。

| ID | 代理 | 职责 | 何时调用 |
|---|---|---|---|
| **C1** | `codex-plan-conflictor` | 计划反方评审 | 任何非平凡计划 `ExitPlanMode` 之前;锁定轮次范围/决策规则之前 |
| **C2** | `codex-report-conflictor` | 轮次报告反方评审 | `docs/reports/phase_*.md` 提交前 |
| **C3** | `codex-review-conflictor` | 关键代码变更第二意见(在 B2 之后) | 坐标/变换代码、训练/eval 配置、ONNX/TRT 导出、决策规则、hook 网关、`scripts/` 改动 |
| **C4** | `codex-pm-planner` | PM 侧请求分解(主会话调度团队**之前**) | 非平凡请求触发 ≥2 域 / 单域高利害 / 含模糊范围词 / 触发对抗回路。**不递归调度自己** |

> `codex:codex-rescue`(已装)= 底层运行时 + 通用逃生口(非结构化急救),与 C1-C4 互补。

---

## 集群 D — 自定义(4 名,受限写权限)

| ID | 代理 | 职责 | 写权限 |
|---|---|---|---|
| **D1** | `bev-reviewer`(承袭 traffic-light `demo-reviewer`) | 评审已评估 run(`runs/<model>/<run_id>/`):metrics.json 定量(NDS/mAP/TP-errors)+ viz 定性;维护 ledger(`runs/_review/ledger.json`,never/stale/current 三态,与 coverage 钩子共用) | 仅 `runs/_review/` |
| **D2** | `paper-researcher` | CV/ML 文献、related-work、消融批评、引用规范、论文起草 | **无**(frontmatter 不授予 Write/Edit/Bash) |
| **D3** | `doc-manager` | `docs/` + `research/` 树:撰写/重构/重命名/跨引用审计/语言合规 | `docs/`, `research/`, root `README.md` |
| **D4** | `script-maintainer` | `scripts/` 树:训练 wrapper、数据转换、eval、导出、ops 脚本;`exec`-trainer + SEED.txt 纪律 | `scripts/`, `docs/ops/scripts_reference.md` |

---

## 集群 E — 调研 + 选型(3 名,read-only)

承袭 calibration 的**三方并行调研**设计:任何调研/选型任务,**同一条消息内并行**分派
E1 + E2,主会话(CC)自己也跑一份;三份回收后由主会话整合,**显式列出三方分歧**,
裁决后才进入对抗循环。

| ID | 代理 | 引擎 | 职责 |
|---|---|---|---|
| **E1** | `codex-researcher` | Codex(`gpt-5.5`,read-only) | 异种模型独立调研流;偏部署/工程现实、复现性信号、主源 |
| **E2** | `gemini-researcher` | Gemini(钉 `gemini-3.1-pro-preview`,1M ctx,`--approval-mode plan`) | 独立调研流;偏 related-work 广度、leaderboard、跨模态证据 |
| **E3** | `oss-tool-vetter` | 本 Claude 代理(Read/WebSearch/WebFetch) | 给定子问题(选哪个 BEV 检测器 / 哪条 nuScenes 转换路径 / 哪套 TRT 导出链),跑三方研究 + **许可证/部署/维护硬门禁**,输出候选表 + 推荐 + 备选 + 风险。输出当作微计划过 C1 |

---

## 队长

- **你(人类 PM)+ 我(主会话)**:项目管理 / 编排。我调度专家、综合产出、把决策点上报你。
  不再增设助理 PM agent。

---

## 团队工作机制(协议)

### 汇报结构

```
你(人类 PM) → 我(主会话,队长) → 集群 A(构建)/ B(评审)/ C(对抗)/ D(自定义)/ E(调研选型)
```

### 迭代式对抗循环(高利害交付物)

**循环到所有参与评审方都明确 `VERDICT: AGREED`,不是一次评审就结束。** 硬上限 5 轮,
触顶升级用户裁决。任一 conflictor `REVISE` 即视为整体 REVISE(一票否决)。具体映射:

| 交付物 | 阶段 0 调研(三方) | 对抗参与方 |
|---|---|---|
| 非平凡计划(轮次范围、决策规则、架构) | ✅ | C1 |
| 轮次报告 `docs/reports/phase_*.md` | ✅ | C2(报告引用代码时先 B2) |
| 关键代码变更(坐标/变换、导出、决策规则) | 通常 ❌ | B2 **+** C3(均需 AGREED) |
| OSS 工具 / 模型选型 | ✅(此即调研本身) | E3 → C1 |
| 平凡 / docs-only | ❌ | 跳过 |

完整循环结构、边界情况、`ROUND_5_ESCALATION` 模板见 [`agent_design.md`](./agent_design.md) §四。

### 工具权限策略

- A 集群:写权限(构建代码)。
- B 集群:只读 + 评论。
- C / E1 / E2 集群:**严格只读**(codex/gemini 包装器禁用写)。
- E3 `oss-tool-vetter`:Read + Web,不安装/不 vendoring(只提议)。
- D 集群:受限写权限(见上表)。`paper-researcher` 完全无写权限(工具网关层强制)。

---

## 主动否决的人选

| 候选 | 否决原因 |
|---|---|
| `arm-cortex-expert` | Cortex-M MCU 专长;Orin 是 Linux ARM SoC + CUDA,领域不匹配 |
| `python-pro` | 与主会话 + `ml-engineer` 重叠,按需召唤即可 |
| `ai-engineer` | 聚焦 LLM/RAG/agent,不是 3D 检测 |
| `comprehensive-review:code-reviewer` | 与 `superpowers:code-reviewer` 重复,按需备用 |
| `comprehensive-review:security-auditor` | 当前阶段无显著安全面(无 API / 服务 / PII),未来引入云端组件再启用 |
| `tdd-orchestrator` | 训练/评估是经验性工作,非 TDD 形态 |

## 组建该团队需要做的事(本机)

1. 安装 4 个 wshobson 插件(`machine-learning-ops` / `systems-programming` /
   `comprehensive-review` / `debugging-toolkit`)+ codex 插件;在
   `.claude/settings.local.json` 的 `enabledPlugins` 登记。
2. 自定义代理 `.md` 已落入 `.claude/agents/`(本仓库 per-machine 已创建):C1-C4、
   D1-D4、E1-E3。
3. 钩子 `.claude/hooks/`:`graphify_auto_update.py`、`check_bev_coverage.py`。
4. 详见 [`agent_design.md`](./agent_design.md) §七 Round 0 待办。
