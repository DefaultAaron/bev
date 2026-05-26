# 论文组合(validated)— paper portfolio v2

> 综合六轮研究 + 锁定性质(**research-first,发论文第一;部署 test-when-feasible**)。
> 本版**已据 gap_validation(空白验证)+ extension_gaps(扩展挖掘+验证)重做** —— 旧 P0/P1/P3/P4(以"异构相机/长距"为 headline)已作废,因 CoIn3D(CVPR'26)/TruckDrive/FishBEVOD 等 2026 论文吃掉那层 novelty。新组合 = **在被接受的 2026 baseline 之上、经三方 falsification 验证仍开放的窄扩展**。
> **状态:待新一轮 codex-plan-conflictor 评审(旧 AGREED 为 validation 前,已失效)。** 资产清单见 `assets_reference.md`。

---

## 1. Camera-first / fusion-later —— 仍成立(已并入 P-method)

合理:P-method 的相机分支用 **LiDAR 监督**(非融合输入,守 anti-stereo);**B1 把 camera-LiDAR 融合以 range-adaptive handoff 形式拉进同一篇**(融合证据不全推迟,这是 gap_validation 的修正);完整多模态融合放更后。结论:**camera-input + LiDAR-supervision → tele/LiDAR range-handoff → (后续)full fusion**。

## 2. 验证后的贡献组合(每项含验证裁定 + 强制 falsification 消融)

> 验证来源:`extension_gaps/synthesis.md`(三方 falsification)。每项标注验证裁定 + 必做消融(这是"validated properly"的落地:无消融通过则不成立)。

### P-method(旗舰)= **A1 primary,B1 conditional axis**(codex v2 修订)
> codex:A1 与 B1 机制/baseline/数据/失败模式不同,B1 仅 PARTIALLY-OPEN 且依赖 TruckDrive → **不可与 A1 并列co-anchor**。旗舰须能**仅凭 A1 成立**;B1 作为可选 "range-adaptive fusion 轴/模块"。
- **A1(核心,必成)**:overlap-aware wide+tele BEV 检测(近-wide/远-tele 互补,duplicate handling),LiDAR 监督。**验证:CONFIRMED-OPEN(3/3)**。extends CoIn3D/FishBEVOD。
  - **强制消融**:**equal-FLOP / equal-resolution / crop-from-wide / duplicated-front / camera-drop** 反事实(证 tele≠更多像素)+ per-class & per-range AP/NDS + overlap-only + overlap 区 duplicate/FP 硬阈值。**中心比较 = Far3D/Sparse4D query-长距**(隔离 tele 增益来自焦距几何 vs query/range 建模)。
  - **机制角度(codex 建议,提升 novelty)**:把 **wide+tele overlap 的 duplicate/FP 失败模式** 做成独特诊断(比聚合 AP/NDS 更有辨识度);用 **光学 downsample/crop/refocalize** 先回答机制问题(快、避 E1 神经渲染 confound)。
- **B1(条件轴)**:tele 驱动 range-adaptive camera-LiDAR handoff(LiDAR 稀疏时 tele 供语义)。**验证:PARTIALLY-OPEN**(LRS4Fusion 250m)。**硬前置:无 250-400m 公开可复现 benchmark(TruckDrive)→ B1 不做 headline,降为 appendix/消融,且 title/abstract 不得宣称 400m(claim 降级规则)。** 有则报全部长距 bins、跑赢 LRS4Fusion、动态 handoff vs 静态 BEV-grid 权重。
- **venue 现实(codex)**:CoIn3D/FishBEVOD/TruckDrive/LRS4Fusion 后 novelty margin 薄 → **top-CV 仅当 Pilot-A 揭示机制级新意 + 跨数据集泛化**;否则 **RA-L/WACV/BMVC/workshop**(见 §7b 降级路径)。部署 tie-break 选 BEVDet/BEVFusion 系。

### P-context(高价值/高风险)= D1/D2 —— **gated by Pilot-D**
- **陈述**:**因果/相关性 grounded 的交通要素 STATE context**(3D 灯/标志框 + 状态 + 车道相关性 + 可见性)接进 BEV,**证明提升 3D 物体检测**(尤其被信号/标志/车道管辖的、静止/遮挡目标)。D2 = 只有因果相关要素才该有用、拒斥 spurious context(falsifiable context benchmark + counterfactual)。
- **extends**:BEVMap / SOGDet / GraphRelate3D + aiMotive(标签)。
- **验证裁定**:**CONFIRMED-OPEN(3/3)** —— 但"开放可能因为不 work"(交通 state 或许助 planning 多于 detection)。
- **强制消融**:static-map-only / occupancy-only / 要素几何-无-state / **shuffled-state** / **irrelevant-lights** / **oracle-vs-predicted** 要素;距离+逐类分层;预登记并允许报告 null/类别特异。
- **venue**:存活则 CVPR/ICCV/ECCV;否则 workshop/null-result 或并入 P-method 一节。

### P-benchmark(互补/moat,real-rig 推迟时的可发布交付)= E1
- **陈述**:异构 **wide+tele** NVS/重模拟 benchmark + **held-out 真实相机保真协议** + **下游 BEV 检测保真**(远小目标),展示 PSNR/SSIM/LPIPS 与检测有用性背离。
- **extends**:NeuRAD/SplatAD/EUVS/WayveScenes101/Geo-EVS。
- **验证裁定**:**CONFIRMED-OPEN(窄)** —— 通用 NVS benchmark 已被 Geo-EVS/WayveScenes101/XLD 占;存活点 = **narrow-FOV tele + 远小目标的下游检测保真**(非像素指标)。
- **强制要求**:held-out 真实相机;real-vs-rendered 检测 delta 分距离/类别;tele 外推保真专测。
- **venue**:NeurIPS D&B / CVPR dataset track。

**折叠(不单独成篇)**:A2 calib-uncertainty / A3 LiDAR-supervised-config-invariant → P-method 的鲁棒性/监督章节;C2 ray-adapter → 增量;D3 joint-benchmark → 与 D 合;E2 fidelity-aware-aug → 与 E1 合;F2 label-uncertainty → D 的基础设施;量化/部署 → 附录(硬封顶);占用(FlashOcc)→ R2+ 扩展。

### 方法轴候选(R2+):SSM / Mamba — 工具,非 headline(2026-05-26 加入,codex 5 轮对抗,见 §6)

> 来源:三方研究(CC ∥ codex-researcher ∥ gemini-researcher,3/3 收敛)。问题 = 能否用 Mamba(Mamba-3,最新论文)替换 BEV 检测的 transformer + 是否带来贡献。

- **裁定(3/3)**:**作为 headline,通用"Mamba 替换 BEV transformer"已 CLOSED/拥挤** —— MambaBEV(2410.12673)/MamBEV(ICLR'25,2503.13858)/BEVMamba(T-ITS'25)/MambaOcc(2408.11464)/MambaDETR(2411.13628)/Voxel Mamba(NeurIPS'24 Spotlight,2406.10700)/LION(NeurIPS'24,2407.18232)/MambaFusion(**命名冲突:2602.08126 vs 2507.04369,两篇不同,引用前须区分**)已占据。**Mamba-3 = LLM/序列建模论文(Lahoti 等,ICLR 2026,arXiv:2603.15569;指数-梯形离散化 + 复值 state + MIMO),非视觉/BEV 论文,其增益是 LLM 解码/状态追踪,未在检测上验证。**
- **准入(仅作 A1/B1 内部的效率/序列建模工具轴,永不单独成篇、永不 R1 轨道)**:(a) A1 —— 异构重叠 wide+tele token 的**线性复杂度、几何条件化**融合(tele 高分辨率使 token 数爆炸,二次注意力受损);(b) B1 —— 长距/长历史时序 BEV(SSM 线性扩展胜注意力显存墙)。两者均为**既有开放贡献内部的机制**,非贡献本身。
- **禁止**:不得把 Mamba 作 Sparse4D/StreamPETR **稀疏 object-query 注意力**或 **deformable 注意力**的 drop-in 替换(置换不变 vs 因果序列偏置,ill-posed);BEVFormer **空间 cross-attention** 替换仅当"几何感知桥"本身即贡献时。
- **核心技术风险 = scan-order/序列化**(1D 因果递归 vs 非因果 2D/3D token);文献无共识(raster / 4-way / Hilbert-Z / 自适应重排 / 3D 因子化)。**禁止宣称"Mamba 序无关"。**

**强制范围 + 证伪门(codex 5 轮对抗硬化;数值 [临时] 按 #freeze 在 R2 pilot 冻结)**:
- **硬范围**:进主论文仅当提升 A1/B1 **预登记 mechanism-local claim**,且**无独立 headline、无独立 title/abstract claim、≤1 张紧凑消融表**;否则降 appendix/backlog。**A1 必须零-Mamba 仍成立。**
- **算力预算定义(决定可纳性)**:同 backbone + 同 input privilege(各臂 tele crop/分辨率/aug/时序历史一致)+ 同时序窗(除非它即变量)+ 同训练计划 + 参数 ±5% + 训练 GPU-hours ±10%;**固定硬件/精度/batch/dataloader/warmup**,报 FLOPs(非决定性)+ 峰值显存 + 训练步 wall-clock + eval 吞吐(均带 CI)+ token 数 + time-to-target + 固定-GPU-预算下最佳指标 + 固定分辨率最大可行 batch。
- **两类 baseline(必比)**:(a) **必跑集(适配 R2 单人算力)** = **LiDAR 锚点**(强制:**fusion baseline** BEVFusion/TransFusion **与** **LiDAR-depth 监督 baseline** BEVDepth 式,**两者分立不可互换**,协议须声明哪个是机制-匹配锚 —— LiDAR-监督相机 BEV → depth 锚;full fusion → fusion 锚)+ 项目自身 A1/B1 transformer baseline + 1 个 SSM-positioning baseline + 1 个非-SSM 效率 baseline(SOLOFusion 式时序 / deformable 时序);(b) 其余 SSM-BEV + 效率论文 = **citation-only**(官方数,显式标非匹配)。**每锚点/贡献附 train/inference 模态表**(camera-only 推理 / LiDAR-监督训练-相机推理 / camera+LiDAR 推理融合)以隔离"LiDAR 监督机制" vs "传感器融合信息优势"。
- **无 strawman SSM**:须取 ≥2 独立 SSM-BEV 候选,跑最强 mmdet3d-兼容者 **或**出**剔除表**(每候选附**可复现安装尝试 + license/依赖证据**,非断言);"兼容"= 按 OSS 门 #OSS 在项目 venv 装成且不 fork 核心训练码。
- **几何契约(A1)**:训练前声明 (a) 条件化输入(rays/extrinsics/FOV-overlap mask/depth)(b) 期望不变性 (c) overlap/duplicate 处理 (d) 标定依赖。**3 臂消融**:去条件化 + **物理可信、按标定误差模式预登记**的错标定扰动 + 匹配参数的非几何条件化对照;"几何条件化"成立仅当错标定/去几何臂退化 **而** 非几何对照不恢复增益;配 ≥1 held-out 几何/相机配置压力测试。
- **no-regression 两层**:(a) **硬-论文-有效门**(检测行为:mAP / 长距 bin / 稀有-安全攸关类,用继承的 scene 级 cluster bootstrap)——**安全攸关/长距 hard-fail 不可被 research-first 例外覆盖**,且预登记最小有意义效应量(防显著但 trivial 增益换退化);(b) **报告-权衡门**(延迟/显存:报告非 pass/fail,永不否决研究结果)。
- **R1→R2 桥(泛化到所有 R2 机制,非仅 SSM)**:每个消耗非平凡预算的机制须锚到 (a) 具体 R1 失败模式 **或** (b) R1 结构上无法测的预登记 R2-only 机制(hetero overlap 几何/长距/LiDAR 监督),锚型显式标注;未锚机制剔除。"非平凡预算" = 任何影响架构选择/实验 claim/消融设计、或超出固定小 smoke 交付物者。
- **效率纪律**:SSM 全部归因时间(setup/debug/失败安装/baseline 适配/阅读)计入 `[临时]` 上限(R2 算力 % + dev-days);超 → 自动 backlog。**B1 数据门 + LiDAR-fusion 可行性 + hetero-rig eval 协议须先 resolve(=显式 pass/fail/defer + 书面后果)**,在此之前 SSM 仅 paper-reading + config-smoke(`[临时]` 上限日 + 固定小交付),且**其阅读结论不得在门关闭前改变 R2 主架构选型**。
- **冻结纪律(#freeze,使"延迟"安全)**:所有延迟数值(效率上限 % / no-regression 余量 / TRT drift 阈 / batch-分辨率 / 最小效应量 / bootstrap CI 百分位)须**在查看任何 R2 候选方法结果证据之前**(含主表/部分指标/用于比较的 log/定性输出/消融摘要/reviewer 摘要;仅预登记 pilot/EDA 可入)按 freeze-hash 冻结,附预登记方向性 + 指标层级 + 例外标准 + 一行依据(机制同 round_1_plan §A.6/§二)。
- **部署 = 描述性**:enum {not-attempted / PyTorch-only / ONNX-blocked(具名阻塞算子)/ TRT-plugin-required(具名插件)/ TRT-validated(Orin 上 engine build + 固定形状 + 数值 drift ≤[临时] + warmup/repeat 测延迟)};仅当两法在主论文指标上**统计打平**才影响选型(同 round_1_plan §一.4 研究-vs-工程排名分离);**不得在评估 OSS/license/算力可行性前以部署排除任何研究相关 baseline**;算力不可行须区分全训/降规诊断训/冻结-backbone 探针/citation-only —— 单纯不可部署不能移除论文关键比较项。无插件实现,除非 A1/B1 主结果已内部接受。
- **R1 不可变**:R1 模型清单 + 决策规则 + 解读标准不可变(仅允许书面事实更正);后续论文可作 context 引用,**不得回溯改变 R1 选型逻辑**。
- **Mamba-3 特性 claim**:复值 state / MIMO 须各自对 Mamba-2 消融,否则不 claim。**SSM 阴性 → 安静 backlog,不抢发弱"Mamba-BEV"。**

## 3. 被接受的既有研究 → baseline / 部署(用户指示)
- 检测 baseline:BEVDet/BEVDepth/**BEVFusion**(Orin 安全)+ BEVFormer(仅 baseline,部署有险);StreamPETR/Far3D/Sparse4D。
- hetero baseline(A1 必比):CoIn3D、Perspective-Invariant 3D Det、Perspective Rendering、FishBEVOD。
- context baseline(D 必比):BEVMap、SOGDet、GraphRelate3D。
- 长距 baseline(B1 必比):LRS4Fusion、SparseFusion、SpotNet、Far3D。
- NVS 工具+benchmark(E1 必比):NeuRAD/SplatAD/Geo-EVS;WayveScenes101/EUVS/XLD。
- **SSM 方法轴(R2+,见 §2 末)双类 baseline**:(a) SSM-positioning(必跑 1 + citation 其余)= MambaBEV / MamBEV / BEVMamba / Voxel Mamba / MambaFusion(2602.08126 与 2507.04369 须区分)/ LION;(b) 非-SSM 效率/时序 = 线性注意力 / deformable 时序 / BEVDet4D·BEVDepth 时序 / SOLOFusion / Sparse4D 时序 query 传播 / FlashAttention 式 / 简单时序集成。SSM 轴须打赢或显式定位于**两类**。
- 标签/数据:aiMotive(精度待验)、ZOD(245m 3D 标志、CC BY-SA)、TruckDrive(400m,可得性待查)、AV2、nuScenes/Waymo。详见 `assets_reference.md`。

## 4. 优先级 + pre-commit pilots(冻结通过标准)

**novelty-priority ≠ execution-priority(codex v2 显式分离)**:
- **novelty 序**:D(CONFIRMED-OPEN 3/3,最高新意)> A1(CONFIRMED-OPEN,资产最贴)> E1(窄开放,fallback moat)> B1(PARTIALLY-OPEN)。
- **execution 序(风险/可行)**:A1(最稳,资产最贴)≥ E1(real-rig 推迟时的 moat)> D(最高风险,可能不 work)> B1(依赖 TruckDrive)。
- → **先做 A1(execution 主线)+ Pilot-D 并行探 D(novelty 主线)**;E1 作 real-rig 推迟时的并行 moat;B1 仅 TruckDrive 可得时激活。

**Pilot-A(冻结通过标准,预登记,compute/res 在 sensor+model 双层匹配)**:☐ 远距目标 AP/NDS lift ≥ 预登记阈(在目标 bin 上 mechanism-local,非聚合 NDS)☐ 每 bin 类别数下限满足(防稀有类/稀有 bin 刷分)☐ overlap 区 duplicate/FP ≤ 硬上限 ☐ 常见近/中距类**无统计显著退化** ☐ 跑赢 Far3D/Sparse4D query-长距 中心比较。阴性 → A1 退为"异构 rig 鲁棒性/分析"小贡献(**非退守 B1**)。

**Pilot-D(先 data-validity 门,后 model 门)**:① **data-validity(训练前)**:aiMotive/ZOD 3D 要素精度审计 + 按 range/class 覆盖审计(LiDAR/manual 子集);② **model**:**same-backbone / same-compute / same-map-occupancy-access** 协议下,context 在 §2 全部硬消融(shuffled-state/irrelevant-lights/geometry-only/map-only/occupancy-only)下超过 BEVMap/SOGDet;**oracle 要素与 predicted 要素分别立论**(oracle 过、predicted 不过 ≠ 成立)。阴性 → 报 null 或降级。

- 最小可行:**A1 单独**(B1 失则仍成篇)或 **E1**。任一阳性解锁对应论文。

## 5. 决策规则(收紧,堵可游戏化漏洞 —— 沿用 §5b)
- 不抢发弱版本;PI 签字 checklist(见 §5b);融合-gap 解释规则;部署附录硬封顶。

## 5b. 可量化验收门槛(operational thresholds — 临时,pilot 后冻结;PI 签字)
- **公开可复现**:≥1 源端到端全公开可再分发(ZOD CC BY-SA 候选)+ 确定性脚本 + eval 无私有资产可跑;含 NC 源仅发标注层+脚本,用户自取上游;合并/派生再分发合法性单独确认。
- **统计严谨(codex v2,适用所有门)**:重采样单位 = **scene/sequence-level**(非 frame,避时序相关低估方差);**baseline 选择规则预登记**(最强 more-pixels 基线须同 backbone/同算力/同输入特权,调参预算记录);增益须 **mechanism-local**(目标 bin/class 上成立),不得用聚合 NDS 充数;每 bin/class **最小样本量**预设。
- **P-method / A1 机制门**:相对预登记的最强 "more-pixels" 基线 **≥1.0 NDS 且统计显著(scene-level CI 不重叠)**、**跨 ≥2 源或 1 源+足量 held-out 真实切片(预设 scene/frame/object 下限,小切片不算)**、长距 bin 提升且近场跌幅 ≤0.5、含 uncertainty calibration;crop/refocalize/late-concat 无法复现的跨相机分配行为。
- **B1 长距门**:报全部距离 bin;跑赢 LRS4Fusion 式稀疏融合;**TruckDrive 不可得 → B1 降为 appendix,title/abstract 不得宣称 400m**(退守 AV2 150m+ZOD 245m+aiMotive 200m 的口径)。
- **P-context / D 门**:增益须在 §2 全部硬消融下存活,oracle 与 predicted 分别立论;否则报 null 或降级。
- **P-benchmark / E1 门 + 可行性审计(前置,codex v2)**:投 D&B 前先审计 **足量真实 held-out tele 视图 + license-clean 再分发 + 跨 ≥2 个检测器的稳定 delta**;通过后:held-out 真实相机;下游检测 real-vs-rendered 每距离 bin NDS 退化 ≤2.0/mAP ≤3.0、长距/稀有类 ≤5.0;label gold 子集预登记冻结 ≥500 帧/bin(稀有类加逐类下限)。审计不过 → E1 仅作内部工具,不投 D&B。
- **aiMotive 标签**:依赖前独立验证精度(gemini 无法佐证);F2 配套不确定性。
- **SSM/Mamba 方法轴门(R2+)**:增益用与 A1 同一 scene 级 cluster bootstrap + 匹配算力 baseline + mechanism-local 规则衡量(继承本节);匹配预算 + scan-order ≥3 预登记序 + no-regression 两层 + LiDAR 锚分立 + 模态表 + 几何 3 臂消融见 §2 末;部署 enum 描述性、不 gate 研究;所有 [临时] 数值按 #freeze 在查看任何 R2 候选结果证据前冻结(freeze-hash)。

## 7b. venue 现实 + 降级阶梯(codex v2:novelty margin 薄,须有明确降级路径)
- **top-CV(CVPR/ICCV/ECCV)**:仅当 Pilot-A/B 揭示**机制级新意 + 跨数据集泛化**(非单数据集工程)。
- **次级(RA-L / WACV / BMVC / CVPR-WAD workshop)**:严谨的经验扩展、单数据集机制、或 B1-appendix 形态。
- **dataset track(NeurIPS D&B)**:E1 通过可行性审计时。
- **null / 降级**:Pilot 阴性 → 报告 null-result(本身可发 workshop)或并入相邻论文一节。**默认不抢发弱版本(PI 签字 checklist)。**

## 6. 评审/验证轨迹
- **codex-plan-conflictor**:r1 REVISE(scope/coherence)→ r2 REVISE(门槛可游戏化)→ **r3 AGREED**(§5b 操作门充分)。**注:该 AGREED 针对 validation 前的 P0/P1 组合,已被下列两轮推翻其 novelty 前提。**
- **gap_validation 轮(falsification)**:G5 CLOSED(CoIn3D)、G1 窄开放、G4 严重侵蚀(TruckDrive)、**G2/G3 唯一稳健开放(高风险)**;ZOD 3D 条件式、aiMotive 精度未独立佐证、NVS 外推超分风险(EUVS 实证)、派生 license 不干净。
- **extension_gaps 轮(build-on-baselines + 验证)**:产出本组合的 4 个经验证扩展(A1/B1/D1-D2/E1),各带强制消融。
- **v2 codex-plan-conflictor r1 — VERDICT: REVISE**(全 ACCEPT-WITH-AMENDMENT,无致命缺陷)。已采纳:A1-primary/B1-conditional(+无-400m claim 降级规则);novelty-vs-execution 优先级分离;冻结 Pilot-A/Pilot-D 通过标准(+ Pilot-D data-validity 前置门、oracle-vs-predicted 分立);§5b 统计严谨(scene-level 重采样、baseline 预登记、mechanism-local 增益、最小样本量);E1 可行性审计前置;§7b venue 降级阶梯;折入 codex 备选(Far3D/Sparse4D 中心比较、光学-refocalize 先答机制、overlap-duplicate 失败模式角度、Waymo-signs-only 作 D pre-pilot)。
- **v2 codex-plan-conflictor r2 — VERDICT: AGREED**(APPROVE-AS-IS)。r1 objections 全部闭合(4/4 ACCEPT);残留 = pilot 标定 / PI scoping / 数据可得性,非 strategy 不一致。**v2 组合获 codex 认可。对抗环 2 轮收敛。**
- **r2 非阻塞备注(留 protocol-freeze / pilot 时处理)**:① D 增补 comparator —— UniAD/VAD 端到端(交通 state 或经 planning-相关中间表示更显著)、Occ3D/occupancy-supervised context、Waymo signs/lights 子集作外部泛化 stress test;② protocol 须**先冻结** registered bins / overlap masks / 失败模式(看结果前);③ 加**稀有/安全攸关类**退化守护(不被常见类聚合掩盖);④ 小 held-out 真实切片的 CI 不稳 → 定"sufficient"下限;⑤ E1 跨检测器须含对 NVS 伪影敏感的家族;⑥ Far3D/Sparse4D 比较公平性(同几何/分辨率预算调参)。
- **隐藏风险(carry-forward)**:A1 机制或被 annotation/calibration/image-quality 伪影解释(非 overlap-reasoning)—— Pilot-A 反事实是关键防线;D 的 traffic-state 标签噪声可能压过因果效应;E1 视觉保真 ≠ 下游保真(尤其远距稀有类)。
- **下一步(用户启动时)**:据本 v2(AGREED)写 R1 计划;计划前排 Pilot-A / Pilot-D(含 data-validity 审计),§5b 数值用 pilot 冻结为预承诺决策规则。
- **SSM/Mamba 方法轴对抗轨迹(2026-05-26,新加 §2 末 + §3 + §5b)**:三方研究(CC ∥ codex ∥ gemini,3/3 收敛:headline-closed,仅作 A1/B1 工具开放)→ **codex-plan-conflictor 5 轮对抗(r1–r5)**。**全程 5 轮均 ACCEPT-WITH-AMENDMENT、无致命缺陷、"strategy broadly coherent";所有 amendment 已采纳**(硬范围 / 匹配预算 / 双类 baseline + LiDAR 锚分立 + 模态表 / no-strawman 剔除表 / 几何 3 臂 / no-regression 两层 + 安全 hard-fail 不可覆盖 / R1→R2 双锚泛化 / 效率上限 + pre-B1 限界 / #freeze 反 post-hoc 广义触发 / 部署描述性 + 不预排除 / R1 不可变 / 引用 3-checkpoint + 命名冲突)。**verdict 标签在 r5(cap)仍 REVISE —— 非实质分歧,而是 conflictor 持续产出更细 loophole(收益递减,残留均为 R2 pilot 数值冻结,受 #freeze 治理)。按 5 轮 cap 规则升级 PI 裁定(见 §7⑥)。**

## 7. 留用户决策
① 接受 v2 组合(P-method=A1+B1 合并、P-context=D gated、P-benchmark=E1)?② 篇数野心(P-method+E1 先行 vs 含 D)?③ TruckDrive 可得性核查谁做;④ venue 周期对齐;⑤ §5b 数值 pilot 后冻结。
⑥ **SSM/Mamba 方法轴 PI 裁定(5 轮 cap 升级)—— 已决(2026-05-26):PI 选 (a) 接受现写入**。§2-末工具轴定位 + 全部硬化门为准;残留 [临时] 数值按 #freeze 在 R2 pilot 冻结。对抗环 5 轮实质收敛(全 ACCEPT-WITH-AMENDMENT、无致命、amendment 全采纳),verdict 标签因 conflictor 收益递减式 loophole 挖掘停在 REVISE,非实质分歧。**R1 不受影响(SSM 非 R1 轨道)。** 落地前置:引用 MambaFusion 须区分 2602.08126 vs 2507.04369。
