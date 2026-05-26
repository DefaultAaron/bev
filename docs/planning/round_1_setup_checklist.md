# 第 1 轮 — 执行准备清单(依赖/仓库 + 论文阅读)

> 本清单是 `docs/planning/round_1_plan.md` 的执行伴随文件,从该计划逐项抽出。
> 范围 = R1 执行所触及的全部依赖、仓库、数据、部署工具,以及为正确跑 R1 + 把握 R2 方向所需阅读的论文。
> **状态**:执行准备,待 PI greenlight 后逐项推进。勾选即代表该项验收通过(附产物路径)。
> 未来日期的 arXiv ID 标 ⚠️ = `verify-before-cite`,核实存在前不得作 claim 支撑。

---

## 一、依赖、库、仓库(install / clone)

> **硬约束(计划 §范围)**:四条轨道**各自独立 venv** —— 四套 mmcv/mmdet/mmdet3d pin 互不相容,**不**尝试单一共享训练环境。
> 唯一共享层 = nuScenes 转换 + `metrics.json`/eval 管线。每轨道须先过**环境验收表**
> (精确 CUDA/torch/torchvision/mmcv/mmdet/mmdet3d/编译器 + 自定义 CUDA 算子 build 状态 + 一条命令 eval smoke 通过)才进训练排程。

### 1.1 轨道仓库(top-level clone,gitignored;每仓一 venv)

- [ ] **BEVDet** — clone `HuangJunJie2017/BEVDet`,branch `dev3.0`,Apache-2.0
      (LSS 锚点 + 主部署候选;config `bevdet4d-r50-depth-cbgs.py`;commit 待 vertical-slice 锁定)
- [ ] **StreamPETR** — clone `exiawsh/StreamPETR`,Apache-2.0
      (sparse-query 精度参照;config `stream_petr_r50_flash_704_bs2_seq_24e.py`;commit 待锁定)
- [ ] **Sparse4D** — clone `HorizonRobotics/Sparse4D`,tag/branch `v3.0`,MIT
      (长距 query 中心比较 = Pilot-A 载重;config `sparse4dv3_temporal_r50_1x8_bs6_256x704.py`)
- [ ] **BEVFormer** — clone `fundamentalvision/BEVFormer`,Apache-2.0
      (dense-transformer 压力参照;tiny 单 4090 可训,small/base 仅租卡)
- [ ] **ignore 卫生**:`Sparse4D/` 加入 `.gitignore` + `.graphifyignore`(BEVDet/StreamPETR/BEVFormer 已在);更新 `THIRD_PARTY_LICENSES.md`
- [ ] **freeze-hash 清单**:四仓的 upstream commit + config 路径 + config hash + reference-metric 来源 + 本地 patch hash,每轨道开训前冻结(计划 §一.1)

### 1.2 每轨道 stack(按各仓自身路线装,**不跨 pin**)

- [ ] **mmdetection3d 家族** — `mmcv-full` / `mmdet` / `mmdet3d` 按各仓所需 pin(此即互斥轴)
- [ ] **PyTorch 2.x + torchvision** — 每 venv 配一套 CUDA toolkit
- [ ] **自定义 CUDA 算子 build**(环境验收表的 gate 行,非事后项):
  - [ ] BEVPool / **BEVPoolv2**(BEVDet)
  - [ ] **Flash-Attention**(StreamPETR `_flash_` config)
  - [ ] deformable-aggregation 算子(Sparse4D)
  - [ ] **MSDeformAttn**(BEVFormer)
- [ ] **每轨道环境验收表** — 填精确版本矩阵 + 算子 build 状态 + 一条命令 eval smoke 通过,记入 `docs/ops/`

### 1.3 共享数据 + eval 层(一处,四轨道共用)

- [ ] **nuScenes-devkit** — 官方 loader/eval;版本写入 `DATA_FREEZE.txt`
- [ ] **nuScenes v1.0-mini** — vertical-slice 先行(转换 + 训练 wrapper + eval + SEED/metrics 落盘跑通)
- [ ] **nuScenes v1.0-trainval** + **map-expansion** + **nuImages**(pretrain 归一化控制)— 落 `data/`(gitignored)
- [ ] **转换产物 freeze** — 写 `DATA_FREEZE.txt`(转换仓库 commit + info pkl 的 sha256 + devkit 版本 + map-expansion 版本)
- [ ] **统计栈**(eval 协议用)— `numpy`/`scipy`;scene 级 cluster bootstrap(B=2000,配对 Δ-CI)
- [ ] **评估器验证前置 gate** — wrapped evaluator 先复现官方 nuScenes metrics(计数全等、浮点 ≤ 1e-6),再启用自定义 bin

### 1.4 Pilot-D 审计(只读,不训练,但在关键路径)

- [ ] **ZOD / Zenseact Open Dataset SDK** — **可得性核查 = R1 硬 gate**(本轮内,carry-forward):
      devkit + 3D 标注 loader 在本环境可跑 + CC BY-SA 4.0 再分发合法
- [ ] **aiMotive 3D TL/Sign**(Kaggle)— gold 子集审计;须独立接地 gold(HD-map 资产 或 多视三角化),非单视重投影

### 1.5 部署轴(本轮仅 FP16,机会性,永不 gate 研究)

- [ ] **ONNX** 导出工具链(记 `deploy` 块状态枚举 + 阻塞算子)
- [ ] **TensorRT + JetPack** on AGX Orin(仅对通过的轨道跑;INT8 明确 R2+,本轮排除)

### 1.6 项目工具

- [ ] **uv**(Python ≥ 3.11)管项目级 deps;BEV stacks 按各仓路线装

---

## 二、论文阅读

> 读序提示:R1 **执行**只 A + C 是 blocker;B/D 影响规划,不影响 bake-off 本身。

### A. 核心 — 跑通四轨道 + eval 必读

- [ ] **Philion & Fidler, 2020, ECCV — "Lift, Splat, Shoot"**(BEVDet/BEVDepth 的 LSS view-transform 基础)
- [ ] **Huang et al., 2021 — "BEVDet"** + **Huang & Huang, 2022 — "BEVDet4D"**(时序;锚点轨道)
- [ ] **Li et al., 2023, AAAI — "BEVDepth"**(显式 depth 监督;BEVDet4D-Depth 所借机制)
- [ ] **Liu et al., 2022, ECCV — "PETR"** → **Wang et al., 2023, ICCV — "StreamPETR"**(object-centric 时序;轨道 2)
- [ ] **Lin et al., 2023 — "Sparse4D v2" + "Sparse4D v3"**(轨道 3,Pilot-A 载重)
- [ ] **Li et al., 2022, ECCV — "BEVFormer"**(轨道 4 压力参照;MSDeformAttn 部署风险背景)
- [ ] **Caesar et al., 2020, CVPR — "nuScenes"**(NDS/mAP/TP-error 定义;eval 须复现到 1e-6 —— 细读 metric 节)

### B. 方向塑形 — 现在读(gate R2 / paper portfolio)

- [ ] **Jiang et al., 2024, AAAI — "Far3D"**(R1 排除(无 nuScenes config),R2 长距 query baseline;16-工时 spike 前读)
- [ ] ⚠️ **CoIn3D, CVPR 2026**(config-invariant MC3D,focal-aware;**A1 头号 baseline**)— arXiv `2603.05042` 未来日期,**核实存在再引**
- [ ] **LRS4Fusion, ICCV 2025**(长距稀疏 camera-LiDAR,250m;**B1 头号 baseline**,代码状态待查)
- [ ] **D 方向 context→检测 baseline**(D 贡献须打赢):**BEVMap (WACV 2024)** / **SOGDet (AAAI 2024)** / **GraphRelate3D (2024)**
- [ ] **Alibeigi et al., 2023, ICCV — "Zenseact Open Dataset (ZOD)"**(细读 3D 交通要素标注节;Pilot-D 依此)

### C. 方法论 — 冻结 eval/Pilot 协议前读

- [ ] **远场/距离分层评估实践** — 无单一权威论文,以 nuScenes eval 定义(A.7)+ 长距数据集(ZOD,R2 时 AV2/TruckScenes)eval 节为锚,落地 B0–B3 分箱 + per-(class×bin) floor
- [ ] **cluster/block-bootstrap 参考** — 为 scene 级配对 Δ-CI 背书(有效 N = #scenes 非 #frames);标准聚类 bootstrap 处理即可

### D. 终局背景 — R1 略读即可

- [ ] **Liu et al., 2023, ICRA — "BEVFusion" (MIT-HAN-Lab)**(camera+LiDAR 融合终局;§一.4(c) BEVFusion 可扩展性 tie-break 的对象)

---

> **verify-before-cite 提醒**(计划 carry-forward):CoIn3D / TruckDrive / FishBEVOD / AsyncBEV 携未来日期 arXiv ID;
> 每条作 `phase_1.md` claim 支撑前逐条 verify,unverified 不得引用。
