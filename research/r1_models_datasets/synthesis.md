# 综合 — BEV 项目「有价值的模型与数据集」三方研究整合

> 本文整合三路独立研究流(`raw/cc.md` ∥ `raw/gemini.md` ∥ `raw/codex.md`)与 wizoom 案例项目
> §1「远瞳」长距感知节的参照信号。中立、可溯源,作为 R1 计划与选型(E3 → C1)的输入材料。
>
> **可信度分层**:[A] 同行评审(具名 venue);[Pp] 预印本;[C] 公司/实验室报告;[Repo] 官方仓库实测。
> 未核实项标 `[待核]`。**所有 license 标注一律视为"声明、待 E3 `oss-tool-vetter` 实测确认",非已决。**
> **所有 nuScenes 数字注明 val / test,并提示其受 backbone / 分辨率 / 预训练 / CBGS / TTA / 外部数据影响而不可直接横比。**

---

## 1. 模型(按 family,服务两轴评分:训练可行性 / 部署可行性 + 融合可扩展性)

### 1.1 LSS / depth-lift(BEV 稠密栅格,融合原生)— R1 部署锚点

| 模型 | nuScenes | license(待 E3) | 4090 可行性 | Orin/TRT 部署 | 融合可扩展性 |
|---|---|---|---|---|---|
| **BEVDet4D-Depth** R50 256×704 | **52.3 NDS val**(BEVPoolv2)[Repo] | **Apache-2.0**(cc/codex)⚠️见冲突#1 | 强(R50 友好) | **最成熟**:BEVPoolv2 first-party TRT;社区 C++ 移植 **FP16 ~27–29 ms AGX Orin**[Repo] | **原生**(稠密 BEV → BEVFusion 相机分支) |
| **BEVDepth** R50 256×704 | ~47.0 NDS / ~35.0 mAP val(gemini);60.9 NDS test 多帧(codex) | MIT(三方一致,Megvii-BaseDetection) | 强(bs8 可塞 24GB) | paper voxel-pooling 导出不干净;思想经 BEVDet4D-Depth 消费 | 原生 |
| BEVStereo / FB-BEV | FB-BEV 62.4 NDS test(codex) | **FB-BEV/FB-OCC = NVIDIA Source Code License-NC ❌ 不过 permissive 门禁**(codex,sharp) | 中 | FB 系与 occupancy 同源 | 原生但 license 阻断采用 |

**三方共识**:LSS/depth-lift 是**最可部署、且与 BEVFusion 终局最对齐**的相机分支。若"最终融合"不可妥协,BEVDet4D-Depth 是 R1 最稳锚点。代价:BEV pooling 需自定义 CUDA/plugin,但有 Autoware BEVDet node + NVIDIA/MIT 先例,优于从零造核。

### 1.2 query-based(稀疏,低显存,精度领先)— R1 精度对照

| 模型 | nuScenes | license(待 E3) | 4090 | Orin/TRT | 融合可扩展性 |
|---|---|---|---|---|---|
| **StreamPETR** R50-428q | **54.6 NDS / 44.9 mAP val**,31.7 FPS(3090),~26h 训练;Large 67.6 NDS test [Repo] | Apache-2.0(三方一致) | **最友好**(8×2080Ti 训练,显存最低) | 可导出但官方 Orin 证据较弱(codex) | **中**:稀疏 query 与稠密 LiDAR 融合摩擦大 |
| **Sparse4D v3** R50 | 56.1–56.3 NDS / 46.4–46.9 mAP val;71.9 NDS best test [Repo] | **HorizonRobotics 仓 = MIT**;旧 linxuewu 仓待核(codex)⚠️见冲突#2 | 中(bs1-2/卡) | **加分项:NVIDIA TAO/VSS 已文档化 Sparse4D→DeepStream/TRT**(codex,contrarian) | 中(稀疏) |
| SparseBEV | 67.5 NDS test(1600q→62.7) | 待核(MCG-NJU) | 中 | 工程可导出,Orin 证据弱 | 中 |
| PETR / PETRv2 | 50.4/44.1 ; 58.2/49.0(test)(codex) | Apache-2.0 | 强 | DETR3D 系 | 中;baseline/消融用 |
| **Far3D**(长距) | 63.5 mAP / 68.7 NDS 相机-only;AV2 长距 31.6 mAP / 23.9 CDS(codex)[待核高值] | 待核(Megvii) | 中 | **未验证、mmdet3d 成熟度低** | 中;**truck/highway 高相关** |

**三方共识**:query 系是 R1 精度/效率上限对照,StreamPETR 最 4090-友好;但稀疏输出**非 BEVFusion 原生**,作为 Final 融合主干会引入架构摩擦。Far3D 是长距相机检测的关键候选,与 wizoom 的卡车长距叙事直接对应,但部署不成熟。

### 1.3 dense BEV transformer — 天花板/压力参照(非部署锚)

- **BEVFormer / BEVFormerV2**:56.9 NDS 相机-only;BEVFormerV2-t1-base R50 = 42.6 NDS / 35.1 mAP @ **23,952 MB 显存(已贴 24GB 上限)**(codex)。base/v2 **不可单 4090 训练**,仅 tiny/small。部署需 **MSDeformAttn 自定义 TRT plugin**;TuringMotors / DerryHub 第三方仓证明可行但是工程负担,非免费导出。Apache-2.0。→ **天花板/压力参照,不做锚点。**

### 1.4 temporal / long-horizon
- **SOLOFusion** 61.9 NDS / 54.0 mAP test;长时序上下文价值高,但显存高(需缓存 feature buffer),部署不如 BEVDet/StreamPETR 友好。VideoBEV 同类。→ 参照,非首部署。

### 1.5 相机+LiDAR 融合(Final 终局)
- **BEVFusion (MIT-HAN-Lab)** = OSS-first 工程信号最强:Apache-2.0,已并入 mmdet3d;**CUDA-BEVFusion FP16+INT8 = 67.66 mAP / 70.81 NDS @ 25 FPS Jetson Orin**(NVIDIA)[Repo]。gemini 报 71.4 NDS / 68.5 mAP test。→ **Final 目标类 + 反向论证选 LSS 相机分支去风险。**
- **BEVFusion (ADLab/PKU)** Apache-2.0,mmdet3d 系,但依赖老化 + gemini 提示历史上含 GPL 子模块纠葛(⚠️见冲突#3)。
- **CMT** 74.1 NDS 单模型;**SparseFusion** 72.0/73.8 test(训练显存 45→29GB,仍 >24GB);**IS-Fusion** 73.0/75.2(TTA 76.5/77.4)= leaderboard 级,非 Orin 干净基线。TransFusion / DeepInteraction / ObjectFusion = 融合对照。→ **全部 R2+/Final 研究参照,非 R1 锚点。**

### 1.6 3D occupancy(邻接;wizoom 重度依赖)
- 基准 **Occ3D-nuScenes**(6 cam+LiDAR+radar 稠密体素,mIoU/RayIoU)。**FB-OCC** 54.19 mIoU(CVPR'23 occ 挑战赛冠军)但 **NC license ❌**。**SurroundOcc** 20.3 mIoU(SSC,MIT)但重 3D 卷积、Orin 瓶颈。**FlashOcc**(Apache-2.0)用 2D channel-to-height 绕开 3D 卷积,仓内含 MMDeploy/TRT 测试 → **唯一 Orin-RT 可行的 occupancy 架构**(gemini/codex 一致)。TPVFormer/OccFormer/PanoOcc 在 mmdet3d projects。
- **定位**:occupancy 是 **R2+/Final 扩展,不是 R1 检测交付**。选 LSS/BEV-grid backbone 可保留 occupancy 门(FB-BEV↔FB-OCC 同源)。→ 写入 carry-forward,不纳入 R1 范围。

### 1.7 长距 / 卡车
- **LRS4Fusion**(ICCV 2025,Princeton):250m 稀疏 camera-LiDAR 融合,+26.6% mAP / −30.5% Chamfer;但**官方代码 "coming soon" = 不可运行 OSS**。→ 仅作"稀疏长距表示"的设计信号引用,不采用。
- wizoom §1 量化边界:**>100 km/h 需感知 ≥250m**(LRS4Fusion);稠密 BEV grid 拉远会吃光算力或抹掉小目标 → 长距终局可能必须走稀疏表示。

---

## 2. 数据集(license 是最大战略阻断点)

| 数据集 | 传感器 | 规模 | license(待 E3) | 标注 | mmdet3d 转换器 | 相关性 |
|---|---|---|---|---|---|---|
| **nuScenes** | 6 cam(360°)+1 LiDAR(32线)+5 radar | 1000 场景/23 类@2Hz | **CC BY-NC-SA 4.0**(可单独购商用) | 3D box/track/map/lidarseg | **一级原生** | **R1 标准擂台**;nuScenes-mini=smoke;nuImages=预训练(公平性源) |
| Waymo Open | 5 cam(前向重)+5 LiDAR | 2030 segments | **严格非商用** | 2D/3D box/track/seg | 支持(tfrecord 转换重) | FOV 比 nuScenes 更贴 Mingtai 前向;鲁棒性研究 |
| Argoverse 2 | 7 ring cam+2 stereo+2 LiDAR(32线) | 1000 场景/4.2h/26 类 | **CC BY-NC-SA 4.0** | 3D cuboid/HD map/pose | **非核心**(OpenPCDet 更强) | 长距+地图丰富;Far3D 在此报 AV2 长距 |
| ONCE | 7 cam(360°)+1 LiDAR | 1M LiDAR/7M img/144h | 非商用 | 15k 标注/5 类(无 track) | 核心支持弱(OpenPCDet) | **中国域**自/半监督预训练 |
| KITTI / KITTI-360 | 前向 stereo(+fisheye) | 7481/7518;320k img | CC BY-NC-SA | 3D box/语义 | KITTI 原生 | 仅 calib sanity / 单目基线 |
| Lyft L5 | 7 cam+≤3 LiDAR | nuScenes 格式 | 镜像报 CC BY-SA 4.0(待核原始 Kaggle 条款) | 3D box | 支持 | 老化,低优先 |
| **Occ3D-nuS/Waymo** | 继承基数据集 | 体素 occupancy | 代码/标签 **MIT**,但受底层 nuScenes/Waymo 商用阻断 | occupancy | occ 分支 | R2+ occupancy 必需 |
| OpenOccupancy / nuScenes-Occupancy | — | — | CC BY-NC-SA 4.0 | occupancy | — | LiDAR occ 参照 |
| SemanticKITTI | KITTI odom 360 LiDAR | — | CC BY-NC-SA 3.0 | LiDAR 语义/SSC | — | LiDAR occ/seg only |

**codex 额外发掘(real-rig / 商用 / 卡车域,三方仅 codex 覆盖)**:
- **PandaSet** ⭐:6 cam + 1×360机械LiDAR + 1×前向长距LiDAR,48k img,3D box+seg,**no-cost 商用 / CC-BY-4.0 风格条款 → 罕见的商用干净**(待 E3 确认)。**唯一过商用门禁的 nuScenes 近替**(但非擂台横比标准)。
- **MAN TruckScenes** ⭐:**最卡车相关公开集** — 747 场景,4 cam + 6 LiDAR + 6 radar + 360° 4D radar,nuScenes-like 格式;license/部署工具待核。
- **DAIR-V2X**:北京车路协同 camera+LiDAR,72,890 帧/15 类;非 ego 5-cam 直配。
- **SUScape**:1×128线 LiDAR + camera-LiDAR 标定;license/转换器待核。
- **Zenseact Open**:codex 提示比 nuScenes 更宽松(待核)。

**横切现实**:主流 AV 擂台(nuScenes/Waymo/AV2/ONCE/KITTI-360/OpenOccupancy/SemanticKITTI)**全部非商用或 NC 衍生**。R1 研究擂台无碍;**R2+ 产品化只有项目自采 5-cam+LiDAR 是商用干净路径**(PandaSet 是唯一公开商用近替)。→ 强化:nuScenes 是**训练/方法论载体,非可部署数据源**。

---

## 3. 三方共识(consensus — 可直接进计划假设)

1. **BEVDet4D-Depth = R1 最稳部署锚点**,因稠密 BEV 输出 + BEVPoolv2 唯一 Orin 共识稳定 plugin + 与 BEVFusion 终局原生对齐。
2. **StreamPETR = 精度/效率对照首选**,4090 最友好;但稀疏 query 复杂化 LSS 融合终局。
3. **BEVFormer = 天花板/压力参照**,base 不可单 4090,MSDeformAttn 部署负担。
4. **MIT-HAN-Lab BEVFusion = Final 终局首原型**(Apache + CUDA-BEVFusion 25 FPS Orin 已证)。
5. **paper 数字不可横比**:外部数据 / nuImages 预训练 / CBGS / future frames / TTA / 分辨率 / backbone 都显著移动 NDS/mAP。**决策规则只能评可复现的官方 config + 显式标注外部数据**(= C1 REVISE #2)。
6. **license 双层**:代码 permissive ≠ nuScenes/Waymo 训练权重可商用;两者分开判。
7. **必须有预打分部署 smoke test**:把训练 config 实导出 TRT 到目标 JetPack,记 latency/mem/unsupported-ops/精度 delta(= C1 REVISE #4)。
8. **异构 5-cam rig 打破多数相机-only 论文假设**(nuScenes 6 均匀环视 vs 前宽+前长焦重叠/后/双侧);query 系对缺失/不均视图更自然,LSS 系需 camera masking / FOV 加权 / BEV 覆盖验证。
9. **FlashOcc = 唯一 Orin-RT 可行 occupancy**;occupancy 整体属 R2+。

## 4. 分歧 / 待解(disagreements — 必须由 E3 或决策关闭)

- **冲突#1 — BEVDet license**:cc/codex 称 BEVDet 代码 **Apache-2.0**;gemini 称 BEVDet/BEVDepth **均 MIT**。BEVDepth(Megvii-BaseDetection)三方倾向 MIT。→ **E3 实测 BEVDet 仓 SPDX。**(不影响"可采用",两者都 permissive;但需记准。)
- **冲突#2 — Sparse4D 官方仓与 license**:cc 搜到 `linxuewu/Sparse4D`;gemini/codex 指 **`HorizonRobotics/Sparse4D` = MIT** 为现行官方,旧 linxuewu 待核。→ **E3 确认采用 HorizonRobotics 仓 + license。**
- **冲突#3 — ADLab/PKU BEVFusion 洁净度**:codex 称 Apache-2.0;gemini 称历史上纠葛 GPL 子模块。MIT-HAN-Lab 版三方一致 permissive。→ **若用 PKU 版,E3 查子模块;否则默认 MIT-HAN-Lab 版。**
- **Far3D 数字**:codex 报 68.7 NDS 相机-only 偏高,疑大 backbone/长距设定。→ 计划引用前核 config。
- **R1 边界**:是否为 wizoom 式 occupancy(FlashOcc)/ 长距(Far3D)预留探针位?三方均提"邻接、非 R1 交付"。→ **决策项(见 §6)。**

## 5. wizoom §1 参照信号(reference,非 nuScenes 擂台结论)

- wizoom 锚定的模型集与本研究高度重合:**BEVFormer/BEVFusion(融合范式)、Far3D(长距稀疏)、SurroundOcc/FB-OCC/Occ3D(occupancy)** — 印证本项目候选集方向正确。
- wizoom 的 ≥250m 长距硬边界 + 稠密 BEV grid 远距退化 + occupancy 补盲叙事,是 **R2+ 真实卡车域** 的设计信号,**不进 R1 范围**,但应写入 carry-forward 与 R2 framing。
- 方法论参照:wizoom synthesis 的"agreed facts / 显式冲突 / 未核标记 / 分层引用"格式已被本文采用。

## 6. 进入 R1 计划的建议(待 C1 对抗确认,非已决)

**R1 训练/评估候选(hard permissive-license 门禁下)**:
- 锚点:**BEVDet4D-Depth R50 256×704**
- 深度监督参照:**BEVDepth R50 256×704**
- 精度对照:**StreamPETR R50**
- contrarian 对照:**Sparse4D R50**(若 HorizonRobotics license + TAO/VSS 部署分支可接受)
- 压力参照:**BEVFormer-tiny/small**(仅天花板,不计部署主分)
- **排除采用**:FB-BEV/FB-OCC(NC license);所有 TTA/ensemble leaderboard config(不计部署分);CMT/SparseFusion/IS-Fusion(R2+/Final 参照)。

**数据**:R1 = nuScenes v1.0-trainval 官方 split,smoke = v1.0-mini。商用阻断记入 R2 风险。

**下一步**:据本综合写 `docs/planning/round_1_plan.md`(round template),把 §3 共识落成预承诺决策规则、§4 冲突派给 E3 `oss-tool-vetter`、纳入 r1-bakeoff-state 里 C1 已提的 5 条 REVISE,然后跑 E3 → C1 对抗环至 `VERDICT: AGREED`。

## 7. 结转(carry-forward)
- [ ] R2 truck/long-range:Far3D baseline + LRS4Fusion 设计信号 + MAN TruckScenes(待 license 核)作为卡车域数据候选。
- [ ] R2+ occupancy:FlashOcc(Apache,Orin-RT 可行)作为 occupancy 探针,Occ3D-nuScenes 为基准。
- [ ] 商用数据路径:PandaSet(待 E3 确认 CC-BY)为唯一公开商用近替;真实 5-cam+LiDAR 自采为最终路径(依赖 calibration R0.6(b) 旋转外参)。
- [ ] 异构 rig 适配:LSS 系需 camera masking/FOV 加权/BEV 覆盖验证;query 系缺失视图鲁棒性 — R2 验证项。
