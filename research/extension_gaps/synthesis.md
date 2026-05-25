# 综合 — 扩展空白挖掘 + 验证(三方整合)

> 整合 `raw/{cc,gemini,codex}.md`(全部返回)。策略:**接受被证实存在的研究为 baseline/部署对象,在其之上挖下一层、与项目对齐、且经验证仍开放的扩展贡献**。每个扩展都已做 falsification 验证。论文发表仍是第一触发。

---

## 0. 头条:4 个经验证仍开放的扩展(三方收敛排序)

| # | 扩展 | extends | 三方验证 | 风险/关键 |
|---|---|---|---|---|
| **1** | **D1/D2 交通要素 state + 因果/相关性 context → 提升 3D 物体检测** | BEVMap/SOGDet + aiMotive | **CONFIRMED-OPEN(3/3)** | 最高价值/最高风险:增益可能在硬消融下消失;可能"只助 planning 不助 detection" |
| **2** | **A1 overlap-aware wide+tele BEV 检测**(近-wide/远-tele 互补,duplicate handling) | CoIn3D/FishBEVOD | **CONFIRMED-OPEN(codex)/窄开放(cc,gemini)** | 最佳资产对齐;须证明 tele 非"更多像素"(compute-confound) |
| **3** | **B1 range-adaptive tele 长距 camera-LiDAR handoff(150–400m)** | TruckDrive(vs LRS4Fusion) | **PARTIALLY-OPEN(3/3)** | LRS4Fusion 已到 250m;存活点 = varying-focal/tele + 250–400m + 动态 handoff;依赖 TruckDrive 可得性 |
| **4** | **E1 异构 wide+tele NVS benchmark + held-out 真实相机 + 下游检测保真** | NeuRAD/EUVS/WayveScenes101 | **CONFIRMED-OPEN(codex,gemini)/closed(cc)→裁定窄开放** | 通用 NVS benchmark 已被占;存活点 = "tele/远小目标的下游检测保真"非像素指标 |

**一句话**:原"异构相机/长距"headline 已被 2026 论文吃掉(见上轮 gap_validation);但**在这些新作之上仍有 4 个窄而可验证的开放扩展**。核心 = **以 tele 为关键、LiDAR 监督、把(因果相关的)交通要素 context 接进 BEV 检测**;wide+tele 与长距是载体/轴,benchmark(E1)是 real-rig 推迟下的可行 moat。

## 1. 被接受的既有研究 → baseline / 部署角色(用户指示)

- **检测主干 baseline**:BEVDet/BEVDepth(LSS,**部署安全**:Orin ~27ms FP16)、**BEVFusion**(融合,**部署安全**:CUDA-BEVFusion 25 FPS Orin)、StreamPETR/Far3D/Sparse4D(query/长距)、BEVFormer(**仅 baseline,部署有险** MSDeformAttn 插件)。
- **配置泛化 baseline(必比)**:**CoIn3D**(CVPR'26)、Perspective-Invariant 3D Det(ICCV'25)、Perspective Rendering(AAAI'25)、FishBEVOD(ICRA'26)、calibration-free CFT。
- **context baseline(D 必须跑赢)**:**BEVMap**(map,NDS 0.377→0.395)、**SOGDet**(occupancy)、GraphRelate3D(relational)。
- **长距 baseline(B 必须跑赢)**:**LRS4Fusion**(ICCV'25,250m,+26.6% mAP)、SparseFusion、SpotNet、Far3D。
- **NVS/sim 工具+baseline**:NeuRAD/SplatAD/Street Gaussians/Geo-EVS;benchmark WayveScenes101 / EUVS / XLD(E1 必比的协议)。
- **标签工具/数据**:aiMotive auto-3D(TL/sign 到 200m,0.2-0.3m,~320k 灯/550k 标志,**精度待独立验**);ZOD(9-DOF 条件式、245m、CC BY-SA)、TruckDrive(400m,可得性待查)、AV2/nuScenes/Waymo。
- **部署 tie-break(次级筛)**:同等可发表时优先 BEVDet/BEVFusion 系(Orin 路径成熟),避开 BEVFormer 系。

## 2. 每个扩展的强制 falsification 消融(验证要求落地)

- **D1/D2(交通 context)**:static-map-only / occupancy-only / 要素几何-无-state / **shuffled-state** / **irrelevant-lights** / **oracle-vs-predicted** 要素 —— 增益须在这些对照下存活;距离+逐类分层;允许并预登记"报告 null/类别特异"结果。D2 加 counterfactual 干预(只有因果相关要素才该有用)。
- **A1(wide+tele)**:**equal-FLOP / equal-resolution / crop-from-wide / camera-drop** 反事实 + per-range AP/NDS + overlap-only 评测 + duplicate/FP 分析 —— 证明 tele 是机制价值非更多像素。
- **B1(长距 handoff)**:报 **长距 AP bins(0-50/50-100/100-150/150-250/250-400)** 而非总 NDS;须跑赢 LRS4Fusion 式稀疏融合;LiDAR 密度阈值触发的动态 handoff vs BEVFusion 静态权重对照。
- **E1(NVS benchmark)**:held-out 真实相机;展示 **PSNR/SSIM/LPIPS 与下游检测有用性背离**(尤其 tele/远小目标);downstream BEV 检测 real-vs-rendered delta 分距离/类别。

## 3. 分歧裁定(disagreements)
- **E1 开放度**:cc=substantially-closed(Geo-EVS/WayveScenes101/XLD);gemini+codex=CONFIRMED-OPEN(它们是 lateral/360°/通用 NVS,**未做 narrow-FOV tele + 下游检测保真**)→ **裁定:窄开放**(精确框架 = wide+tele 焦距外推 + 远小目标下游检测保真)。
- **B1 开放度**:cc=surrounded;gemini=confirmed-open(静态融合权重不做动态 handoff);codex=partially-closed(LRS4Fusion 250m)→ **裁定:partially-open**(存活 = varying-focal/tele + 250-400m + 动态)。
- **A2 calib-uncertainty / A3 LiDAR-supervised / C2 ray-adapter / D3 joint-benchmark / E2 fidelity-aug / F2 label-uncertainty**:三方一致 **PARTIALLY-CLOSED 或仅 infra** → 不单独成篇,作为 #1-4 的章节/消融/基础设施。

## 4. 对论文组合的更新(替代 gap_validation 前的 P0/P1)

验证后的可行组合(research-first,real-rig 推迟,open-data):

- **P-method(旗舰,合并原 P1)= A1 + B1**:*overlap-aware wide+tele BEV 检测,tele 驱动 range-adaptive 长距 camera-LiDAR handoff,LiDAR 监督* —— 一篇,强制 compute-confound + 长距 bin 消融。venue CVPR/ICCV/ECCV;fallback ICCV/RA-L。
- **P-context(高价值/高风险)= D1/D2**:*因果相关的交通要素 state context 提升 3D 物体检测* —— **gated by Pilot-D**(见下);存活则 CVPR,否则降级 workshop/null-result 或并入 P-method 作一节。
- **P-benchmark(互补/moat)= E1**:*异构 wide+tele NVS + 下游检测保真 benchmark* —— real-rig 推迟时的可行可发布交付物。venue NeurIPS D&B / CVPR dataset。
- 此前的"split vs unified"在证据下倾向:**A1+B1 合并为方法旗舰;D 独立但 gated;E1 独立互补。**

**两个低成本 pilot(立项前必做,验证"是否 work")**:
- **Pilot-D**:在 nuScenes/ZOD + aiMotive 上,交通要素 state/relevance context 是否在硬消融(§2)下**超过 BEVMap/SOGDet** 的检测增益?null → 砍 D。
- **Pilot-A**:tele 在 compute-matched(crop-from-wide/camera-drop)下是否**仍有 per-range 增益**?若仅"更多像素" → A1 削弱,退守 B1。

## 5. 残留风险 / 开放点
- **TruckDrive 可得性** = B1 最强长距主张的关键依赖;不可得则 250-400m 主张无法公开验证(退守 AV2 150m + ZOD 245m + aiMotive 200m)。
- **D 的根本风险**:交通 state 可能助 planning 多于 detection;须接受可能 null。
- **A1 的 compute-confound**:tele 可能只是更多像素 —— 反事实是 make-or-break。
- **E1 的 NVS 保真**:tele 远小目标外推可能正是 NVS 失败处(EUVS 实证)→ benchmark 必须含真实 held-out。
- **aiMotive 精度**未独立佐证(gemini)→ 依赖前先验证;label-uncertainty(F2)作配套。
- 这些扩展把贡献从"全新空白"转为"在 2026 baseline 上的窄而可验证的增量+机制证明"——**与项目对齐(部分),但 novelty margin 薄,执行的消融严谨度决定成败。**

> 下一步:把本验证后的组合回灌 `paper_portfolio.md`,重开 codex-plan-conflictor;并在计划前排 Pilot-D / Pilot-A。
