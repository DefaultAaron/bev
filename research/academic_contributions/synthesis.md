# 综合 — BEV 项目「学术贡献方向 + 研究空白」三方研究整合

> 整合 `raw/cc.md` ∥ `raw/gemini.md` ∥ `raw/codex.md` 三路独立流。回答用户两问(远距 BEV / 异构相机-LiDAR 融合的学术贡献与可行性)+ 识别可解决的研究空白。
> 前提:**license 门禁已撤**(纯研究阶段,NC 数据集/代码均可用);**双目标 = 可部署 Orin 模型 + 高水平论文**。
> 分层标记同前。`[未核]` = 待核;`[ID未核]` = arXiv ID 偏未来需核实。所有 nuScenes/AV2 数字注明来源与 split。

---

## 0. 头条结论:三方强一致(3/3 consensus)

**最佳可发表赌注 = 异构多相机型号(overlapping wide+tele,mixed focal/FOV/resolution)+ LiDAR 监督的 BEV 检测,在边缘部署约束下。** 三路独立流**全部把它排第一**,且独立给出几乎相同的机制设想。这是难得的强信号。

codex 的一句话定调被三方共识采纳:
> **不要包装成"一个更好的 BEV 检测器";要包装成"非均匀、重叠、混合焦距车载相机阵列下、LiDAR 监督、可边缘部署的相机-BEV 检测"。**

理由:几乎所有 camera-BEV 工作都过拟合到 nuScenes 范式(6 个同构同步相机、固定内外参、城区近距)。我们的真实 rig(前向 SG8S 宽 H120 + SG8S 长焦 H60 **重叠**、SG3S 侧、SG8S 后 + LiDAR GT)正好打在这个假设的盲区,且**别人没有这个 rig**。

## 1. Q1 答复 — 远距 BEV:还活着,但已不空,单独发不动顶会

**事实(三方一致)**:
- 长距(≥150m)被公认"相对近距欠探索",但**已非空白**:**Far3D**(AAAI 2024,建于 StreamPETR)直攻 AV2 150m,repo 报 **AV2 val 0.244 mAP / 0.181 CDS**(vs StreamPETR 0.203 / 0.146),nuScenes 63.5 mAP / 68.7 NDS;**LRS4Fusion**(ICCV 2025)稀疏 camera-LiDAR 推到 250m(+26.6% mAP / −30.5% Chamfer,**代码未放**);**TruckDrive 2026** 推到 400m + 混合焦距相机 `[ID未核]`。
- **算力是硬约束,且偏向稀疏/range-adaptive**:稠密 BEV grid 随面积爆炸 —— 100×100m@0.5m=40k cells,长距 350×200m@0.5m=**280k cells(~7× 面积)**,height/channel/temporal 之前就**严格超 4090 24GB 训练**(gemini:"dense BEV grid fusion 在 150m+ / 24GB 上 computationally dead on arrival")。
- 部署正面基线但不证明长距可行:CUDA-BEVFusion Orin **18 FPS FP16 / 25 FPS FP16+INT8**(R50, nuScenes 尺度);BEVDet TRT **~29ms FP16 / 21ms INT8 AGX Orin**;BEVFormer-base ~1.8 FPS RTX3090(注意力部署不友好)。

**裁决**:"我们做长距 BEV"**单独不太可能过 CVPR/ICCV/ECCV**(Far3D 等已占),除非配新数据集或新 compute/deploy 机制。可行 niche(4090+Orin)= **range-adaptive 稀疏融合**(近场 dense BEV + 远场 sparse query/ray + tele-biased 前向 ROI + LiDAR 校准的不确定性融合),eval 分 AV2 0-50/50-100/100-150m band + ZOD 245m + MAN TruckScenes 230m。**定位 ICRA/IROS/RA-L**;顶会需更强新意或公开 benchmark。

## 2. Q2 答复 — 异构相机:这是真空白,且可解

**为什么是真 gap(三方一致 + codex 最细)**:
- LSS 几何上**支持任意相机 rig**(per-camera frustum 反投影),所以混合 FOV **数学上不破坏** view transform —— 但**学到的 BEV 检测器把 camera-ID / 分辨率 / depth-bin / 物体尺度先验都绑死在单一 rig 上**。长焦与广角看同一前向扇区会产生:**重复假设 / 特征尺度不一致 / 非均匀深度不确定性 / 随距离变化的可信度仲裁** —— 这些没被解决。
- **最近邻先验工作(codex 挖得最全),无一正面解决"车载、重叠 wide+tele、混合焦距/分辨率、LiDAR GT 的 BEV 检测"**:**CoIn3D**(configuration-invariant 多相机 3D,2026 `[ID未核]`)、**MIC-BEV**(异构**基础设施**相机,2025)、**BEVSegFormer**(任意 rig 但**分割**,2022)、**MonoCInIS**(camera-independent **单目**,2021);另有 mixed pinhole+fisheye BEV benchmark(cc 找到,`[ID未核]`)。→ **ego 重叠 wide+tele 检测仍无人正面占据。**

**具体机制(三方独立收敛到同一设计)**:**"FOV / resolution / range-aware BEV fusion for overlapping multi-focal cameras"** —— 即 gemini 的 "Focal-aware BEV Fusion / Heterogeneous Frustum Pooling":per-camera frustum pooling 或 query 采样**以相机内参、pixel footprint、投影物体尺寸、距离不确定性、LiDAR-teacher 置信度为条件**,动态调 depth-bin 分辨率与 query 密度;**overlap-aware 前向扇区关联**让 wide / tele **竞争或互补而非盲平均**;叠加 camera-dropout + 标定噪声训练;模块保持 TRT 可导出。**关键:是对已有张量的更聪明路由,不增显存** → 4090+Orin 完全可行。

**实验路径**:先在 nuScenes/AV2 上**合成异构**(对相机 crop / 下采样 / 重置焦距)做受控验证,再上真实 5-cam rig 用 LiDAR 自动标注。报 NDS/mAP + 前向长距 AP + overlap 重复率 + 标定噪声敏感度 + per-camera ablation + Orin FPS/mem。

## 3. 统一论题(Q1×Q2 合流)— cc 提出、codex 独立印证

**长焦相机本身就是长距仪器。** 把两问合成**一篇**:*异构 wide+tele BEV 融合,用 tele 做远场、wide 做环视,LiDAR 监督,Orin 可部署*。这让长距**从 rig 涌现**而非暴力扩 grid(绕开 Q1 拥挤),用别人没有的资产,一篇连贯论文胜过两篇增量。**= 可发表性 × 可行性 × 资产独占性的最佳交点。**

## 4. 研究空白排序(merged,按 可发表性 × 我方资产可行性)

| # | 方向 | 可发表性 | 我方可行性 | 目标 venue | 备注 |
|---|---|---|---|---|---|
| 1 | **异构多相机型号 BEV 融合**(Q2) | 高 | 高 | ICRA/IROS/RA-L;放数据集可冲 CVPR/ICCV/ECCV/CoRL | 资产独占,三方一致第一 |
| 2 | **tele-exploited range-adaptive 长距融合**(Q1×Q2) | 中-高 | 中-高 | ICRA/IROS/RA-L | 与 #1 合流最强 |
| 3 | **量化感知 / PTQ-robust 异构 BEV**(部署-精度 gap) | 中(单独中,绑 #1 升高) | **极高** | ICRA/IROS/RA-L | gemini 排第一,codex/cc 较低 —— 见冲突 |
| 4 | LiDAR 自动标注 / label-efficient camera BEV | 中-高 | 高 | — | 我方 LiDAR=GT 使能;绑 #1 更佳 |
| 5 | 标定噪声 / dropout / 异步 鲁棒融合 | 中 | 高 | — | **已拥挤**(RoboBEV/MultiCorrupt/AsyncBEV/UniBEV),需测真实标定不确定性 + 协方差传播才有新意 |
| 6 | 真实 rig occupancy(FlashOcc 类) | 中 | 中-低 | — | occupancy GT 昂贵,第二篇,非现在 |

## 5. 分歧 / 张力(disagreements — 须决策或后续核实)

- **量化方向排名**:gemini 排 **#1**(view-transformer INT8 PTQ cliff 5-10% NDS,QAT 解 = 顶级 systems/ML 论文);codex 排**中-高,且"单独是工程论文,绑异构相机才上顶会"**;cc 排 #3。→ **整合裁决**:量化是**可行性最高**的方向,但**单独顶会天花板低**;最佳是作为 #1 的**部署轴**纳入(量化感知的异构 view-transform),而非独立论文。
- **稀疏 vs 稠密 在 Orin 上(真张力)**:gemini —— 稀疏 query(Far3D/StreamPETR)的 gather/scatter + MHA 在 Orin 有**显存带宽瓶颈**,TRT 更优化 dense CNN(BEVFusion);codex —— dense grid 在长距**面积爆炸**,必须稀疏。→ 二者皆真:**近场 dense + 远场 sparse 的混合**正是调和点,也强化 #2 的设计动机。**这条张力本身是论文的一个卖点。**
- **顶会天花板**:codex 明确 —— 私有 real-rig 结果支撑 ICRA/IROS/RA-L,**CVPR/ICCV/ECCV 几乎必须**(a)公开数据集 / benchmark,或(b)强合成 cross-rig 协议,或(c)能跨公开数据集干净迁移的方法;gemini 对 Q2 乐观给 CVPR/CoRL。→ **决策依赖:是否愿意发布一个真实异构 rig benchmark。** 这是顶会 vs 机器人会的分水岭。
- **长距模态**:Far3D(camera-only 稀疏可竞争)vs LRS4Fusion(稀疏 camera-LiDAR 才是实用长距)vs range-analysis(LiDAR 体素化本身应随距离变)—— 未定;我方有 LiDAR GT,倾向融合路线。

## 6. 支撑数据集(按方向)

- **异构/合成 cross-rig**:nuScenes / AV2 做 crop-downsample-refocalize 合成异构(受控);真实 5-cam rig(独占,需 LiDAR 自动标注 + 待定外参旋转)。
- **长距 eval**:**AV2**(150m,mmdet3d 非核心,OpenPCDet 更强)、**ZOD / Zenseact Open**(ICCV 2023,前向标注 **245m**)、**MAN TruckScenes**(**230m+**,4 cam/6 LiDAR/6 radar,nuScenes-like)、**TruckDrive**(400m,`[ID未核]`,可得性存疑)、AevaScenes。
- **鲁棒性**:nuScenes-C / RoboBEV、MultiCorrupt。
- 参考:Peri et al. 2023 "An Empirical Analysis of Range for 3D Object Detection"。

## 7. 对路线图 / 计划的影响

- **论文出自 R2+/真实 rig 阶段**(独占资产在那里);**R1 nuScenes 是方法学 + baseline + 合成异构受控实验的载体,不是论文主场**。
- **R1 的选型应服务这个终局**:倾向能做异构 frustum-pooling / query 路由 + 近 dense / 远 sparse 的主干 —— **LSS 系(BEVDet4D-Depth)与 query 系(StreamPETR/Far3D)各占机制一端**,R1 bake-off 正好对比"哪种范式更扛异构 rig"(这本身是论文的一个实证问题)。
- **依赖**:真实 rig BEV 与论文都卡在 **calibration R0.6(b) 旋转外参**;但"标定不确定性鲁棒 BEV"可把这一阻塞**反转成研究角度**(诚实、机会主义)。
- **anti-stereo 红线**:重叠 wide+tele **不是 stereo** —— 必须当作多分辨率语义融合 + LiDAR 监督深度,**不得偷偷做三角测距**。

## 8. 进入计划的开放决策(需用户拍板)
1. **论文野心 / venue 目标**:满足于 ICRA/IROS/RA-L(私有 rig 即可),还是冲 CVPR/ICCV/ECCV(**需发布真实异构 rig benchmark** 或强合成 cross-rig 协议)?—— 决定是否把"数据集/benchmark 发布"纳入计划。
2. **主论题确认**:采纳统一论题(异构 wide+tele + LiDAR 监督 + Orin 可部署,长距作为其涌现能力)为目标贡献?
3. **R1 范围**:R1 是否新增"合成异构受控实验"(在 nuScenes/AV2 上 crop/refocalize)作为论文的早期可行性探针,还是 R1 纯 baseline、异构留到 R2?
4. **量化轴**:是否从 R1 起就把 INT8 PTQ/QAT 精度-延迟作为评估维度(服务部署 + 备选论文轴)?

> 下一步:据本综合 + 上一轮模型/数据集综合,写 `docs/planning/round_1_plan.md`(把上述决策落成 scope + 预承诺决策规则),经 E3 `oss-tool-vetter` → C1 `codex-plan-conflictor` 对抗环至 `VERDICT: AGREED`。
