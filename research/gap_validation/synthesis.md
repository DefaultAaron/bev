# 综合 — 研究空白验证(三方 falsification 整合)

> 整合 `raw/cc.md` ∥ `raw/gemini.md` ∥ `raw/codex.md`(三路 falsification-biased 验证,全部返回)。
> 目的:验证此前四轮"确定的研究空白/贡献"是否**真的成立**。**结论:多数 headline 空白已被 2026 论文显著侵蚀;只有一个差异化空白稳健成立(且有风险)。** 这是 codex-AGREED 论文组合的**重大反证**,须在计划前消化。

---

## 0. 头条:验证的净结论(三方一致方向)

| 空白 | CC | Gemini | Codex | **裁定** |
|---|---|---|---|---|
| **G1 异构 overlapping wide+tele 检测** | PARTIALLY-CLOSED | PARTIALLY-CLOSED | PARTIALLY-CLOSED | **仅"overlapping wide+tele 前向对"窄口径仍开放;"异构相机"宽口径已关** |
| **G2 3D 交通要素 grounding 提升 3D 检测** | PARTIALLY-OPEN(margin 薄) | CONFIRMED-OPEN | CONFIRMED-OPEN | **开放 —— 但"开放"可能因为它不 work** |
| **G3 交通语义提升 NDS/mAP** | PARTIALLY-OPEN | CONFIRMED-OPEN | CONFIRMED-OPEN | **唯一稳健差异化开放空白(高风险)** |
| **G4 长距 camera-LiDAR 融合** | 未查 | **ALREADY-DONE** | PARTIALLY-CLOSED | **严重侵蚀**(TruckDrive 400m);窄口径"efficient range-adaptive 融合"尚有余地 |
| **G5 异构相机型号 BEV** | PARTIALLY-CLOSED | **ALREADY-DONE** | PARTIALLY-CLOSED | **已关**(CoIn3D CVPR 2026) |

**一句话**:**"异构相机"和"长距"作为 headline 新意已不安全(CoIn3D / mixed pinhole-fisheye / TruckDrive 都是 2026 新作)。唯一稳健差异化的开放空白 = G2/G3:把 3D 交通要素 context grounding 进 BEV 并证明提升 3D 物体检测 —— 但它开放可能恰因为"未必能 work"(BEVMap 证明 *地图* context 能提升检测,交通要素特异性未证)。**

## 1. 侵蚀证据(2026 新作,D4 全部 real 且 encroach)

- **CoIn3D**(arXiv 2603.05042,**CVPR 2026**):config-invariant 多相机 3D 检测,显式处理不同内参/外参/布局,focal-length-aware 特征调制 + novel-view 增广,跨 BEVDepth/BEVFormer/PETR、nuScenes/Waymo/Lyft。→ **直接关掉 G5,广义侵蚀 G1。**
- **Benchmarking Multi-View BEV with Mixed Pinhole and Fisheye Cameras**(2603.27818,**ICRA 2026**):直接做混合相机型号 BEV 检测(但非 wide+tele overlap)。→ 侵蚀 G1/G5。
- **TruckDrive**(2603.02413,2026):**11×8MP 环视、varying focal length、长距多模态 3D 标签到 400m**,基准称现有模型 >150m 掉点 31-99%。→ 侵蚀 G1/G4/G5(varying focal + 长距)。
- **AsyncBEV**(2601.12994):异步 camera-LiDAR BEV 融合(非异构相机)。

## 2. 仍开放但有风险的核心(G2/G3)

- 三方**未找到**"把 3D 交通灯/标志 grounding 进 BEV 并测得 3D *物体*检测(NDS/mAP)增益"的论文。OpenLane-V2 只做拓扑;aiMotive/ZOD 只提供 3D 要素标签。
- **最近的反证 = BEVMap**(WACV 2024,codex):用 *HD-map* 特征(drivable area / stop line / crosswalk)提升 nuScenes 检测 —— BEVDet NDS **0.377→0.395**、BEVDepth(无 LiDAR 监督)**0.396→0.408**。**SOGDet**(occupancy-guided,CC 流)同理。→ **"context 提升检测"已被 *地图/occupancy* 证明;交通要素特异性是仅剩的差异化,但必须跑赢/区别于 map/occupancy context,否则"BEVMap/SOGDet 增量"。**
- **风险(gemini/codex)**:这是"证明阴性很脆弱"的空白 —— *缺证据 ≠ 能 work*。交通灯/标志能否在数学上提升物体检测 mAP(而非仅 routing/topology)是**开放理论问题**,实现后未必有正增益。投稿前须复检 2025-26 map-aware/scene-graph/VLM-AD BEV。

## 3. 能力/数据事实校验

- **C1 neural-resim**:capability **VERIFIED**(UniSim/NeuRAD/3DGS 渲染新视角);limitation **VERIFIED**(EUVS benchmark:NVS 过拟合训练视角、外推大幅退化;GGS:generalizable 3DGS 仅近源视角)。**"tele = 远处小目标超分先验"是可辩推断,非 primary-sourced 精确失败模式** → P0 的 held-out 真实相机验证是 make-or-break,且超分风险被 EUVS 实证支持。
- **C2 aiMotive**(2409.12620):codex **VERIFIED 论文声明**(到 200m、RGB 2D+GNSS/INS、无 LiDAR);gemini **无法独立佐证其精度**。→ **声明为真(论文存在),但其精度需独立复现后才可依赖**。可作 blueprint。
- **D1 ZOD**:三方一致 —— **conditional 9-DOF**(仅当目标在点云内才给 3D 框,否则仅 2D);156 sign 类、245m、**CC BY-SA 4.0(可商用)**。→ 不能假设所有灯/标志都有 3D 框;须 SDK 审计。
- **D2**:nuScenes 无 3D 灯/标志检测框;**Waymo 有 3D 标志框(无灯)**;AV2 仅地图几何;OpenLane-V2 2D。
- **D3**:派生层发布被接受(OpenLane-V2 CC BY-NC-SA、OpenOccupancy),但 **license 不统一/不干净**(Occ3D 称 MIT 层 + nuScenes NC-SA 上游)→ 当法律风险,显式保留上游条款,非"已解先例"。
- **部署**:TRT/Orin 当独立工程轨;deformable-attn/temporal/BEV-pooling/query-transformer 算子默认导出非平凡。

## 4. 分歧(disagreements)
- **G4/G5 严重度**:gemini = ALREADY-DONE;codex/CC = PARTIALLY-CLOSED。→ 取保守:**严重侵蚀,headline 不可用,仅作 setting/ablation**。
- **C2 aiMotive**:codex VERIFIED(声明)vs gemini 无法佐证(精度)。→ 论文真实、精度待独立验证。

## 5. 对策略的影响(重要 —— codex-AGREED 组合需反应)

验证**没有推翻** P0+P1 的可行性,但**抽掉了它们的 headline 新意**。诚实结论:

1. **不能再把"异构相机"或"长距"当 P1 的卖点** —— CoIn3D / mixed-pinhole-fisheye / TruckDrive 已占。它们降为 *setting + ablation*(我们的 rig 恰好异构),非 contribution。
2. **唯一稳健差异化 = G2/G3(交通要素 context → 检测增益)** —— 但高风险(未必 work,且须跑赢 BEVMap/SOGDet 的 map/occupancy context)。
3. **建议 re-framing(待用户 + codex)**:把贡献**重心从"异构 rig"移到 G2/G3 开放空白**,wide+tele rig 作为**使能仪器**(tele 读远处交通要素)而非 headline:
   > *"tele 读取的 3D 交通要素 context,经 overlapping wide+tele rig grounding 进 BEV,是否可测地提升 3D 物体检测?"*
   这一框架 **绕开 CoIn3D**(它是 config-generalization,不是 context-for-detection),落在仅剩的 confirmed-open 空白,且让 P1/P3 自然合并(此前的 split-vs-merge 张力因此倾向 **merge**:wide+tele 是 G2/G3 的载体)。
4. **P0 benchmark 风险升高**:ZOD 3D 是 conditional、aiMotive 精度待验、resim tele 超分风险被 EUVS 实证、派生 license 不干净 → §5b go/no-go 硬门比以往更关键;P0 可能须先做**可行性 pilot**(ZOD 3D 覆盖审计 + resim held-out 保真)再决定能否成篇。
5. **若 G2/G3 pilot 显示无检测增益** → 需要**真正的 pivot**(候选:efficient long-range range-adaptive camera-LiDAR 融合的窄口径,或彻底换题)。验证的价值正在于**计划前**暴露这一点。

## 6. 下一步建议
- 把本验证结论回灌 `paper_portfolio.md`(加 validation 警示),**重开一次 codex-plan-conflictor**:用 re-framed 论题(G2/G3 为核心、wide+tele 为载体)替代"异构相机为 headline"。
- 计划阶段先排 **两个低成本 pilot**:(a) ZOD SDK 审计 3D 灯/标志真实覆盖;(b) 小规模"交通要素 context 是否提升 nuScenes/ZOD 检测"可行性实验(对照 BEVMap)。pilot 阳性才正式立项 P0/P1。
- 留用户决策:接受 re-framing(G2/G3 核心 + merge P1/P3)?还是在 G2/G3 风险下另选题?
