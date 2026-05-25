# 综合 — 数据集/benchmark 备份方案:从开源数据 merge/synthesize(三方整合)

> 整合 `raw/cc.md` ∥ `raw/gemini.md` ∥ `raw/codex.md`(本轮 codex 后端恢复,三路齐全)。
> 背景:真实 rig 数据采集**无限期推迟,且即便采到也可能因政策/法规(中国 AD 数据安全/测绘)无法公开**。但 top-CV 路线**需要可发布 benchmark**。故须用**纯开源数据**经 merge/synthesis 造出目标 benchmark(异构 wide+tele + 长距 + 3D 交通要素),零依赖真实 rig。
> 框架:研究阶段,不以 4090/Orin 为门禁。分层/`[待核]` 标记同前。

---

## 0. 头条结论:备份方案可行,且可能比真实 rig 更强

三方一致:**用开源数据造可发布 benchmark 是可行且有先例的**,推荐组合 =
**(神经重模拟合成异构 wide+tele rig) + (ZOD 现有 + aiMotive 式自动标注的 3D 交通要素) + (Uni3D 式多源 merge 提供长距与域多样性)**,以**「派生标注层」(非原始数据二次打包)** 形式发布。

**意外上行**:备份把贡献从"真实 rig benchmark"**重构为"从公开数据合成 异构-rig + 长距 3D-context benchmark 的方法学"** —— **rig 无关、更可复用/可引用**,可能是比真实 rig **更强**的论文框架(也免疫政策风险)。

## 1. Q1 — merge 开源数据

- **Uni3D**(CVPR 2023):多源 3D 检测真正难点不是格式转换,而是**域 / LiDAR 密度·距离 / 类目 taxonomy / 评测口径**。证据:朴素 Waymo+nuScenes 直接 merge **66.23/36.50 AP3D**,Uni3D 统一后 **74.60/42.23**;跨域单源迁移更差(Waymo→nuScenes **17.31**)。**工程教训:发布 per-source 分数 + 源平衡宏平均,不要把异质藏进单一 pooled leaderboard。**
- **Detection Hub**(CVPR 2023,CLIP 语言嵌入统一冲突 taxonomy)、**Uni3DETR**(NeurIPS 2023,decoupled IoU 统一室内外尺度)、Uni2Det(2024)、Towards Universal LiDAR 3D(ICCV 2023)。
- **最强 merge 基底 = Waymo + Argoverse2 + ZOD(+ nuScenes 求社区熟悉度)**,非 nuScenes 单独。merge 给长距 + 域多样性;merge 是支撑层,**不能单独造出 wide+tele rig 或 3D 交通要素**。

## 2. Q2 — 合成异构 wide+tele rig(核心杠杆,按 保真度×可发布度 排序)

**(b) 神经重模拟 —— 唯一能支撑 top-CV「从公开 log 合成异构 rig」主张的路线,但风险最高。**
- **NeuRAD**(CVPR 2024):camera+LiDAR 显式传感器建模(rolling shutter / beam divergence / ray drop),多数据集开箱;**~24-26 PSNR(Waymo)**。**UniSim**(CVPR 2023)。
- **3DGS 系大幅提升保真**:Street Gaussians(ECCV 2024,~29.1 PSNR)、**OmniRe(ICLR 2025,~34.6 PSNR)**、DrivingGaussian、S3Gaussian、**SplatAD(CVPR 2025,原生 3DGS LiDAR,比 NeuRAD 快 10×)**。
- **UniGaussian**(2024,arXiv 2411.15355):*"从多相机型号重建驾驶场景"* —— 直接是异构相机型号问题的重建域版本,高度对口。
- **致命争议(codex,最尖锐)**:这些方法能渲染新内参/位姿,但**若原始 log 从未以足够角分辨率观测到远处小目标(灯/标志),就无法"变出"真实 tele 信息 —— 从稀疏 wide 渲染的 tele 本质是学到的超分先验,不是测量**。gemini 同向:3DGS 高 PSNR 多为内插,**窄 FOV tele 外推到训练 frustum 之外时结构保真急剧退化**。
- **⇒ 硬性要求:held-out 真实相机验证协议** —— 训练重建时留出一路真实(较窄)相机,用真内外参渲染该路,报图像指标 **+ 下游交通要素检测 real vs rendered**。无此协议,reviewer 会判"benchmark 在量渲染伪影而非感知"。

**(a) 图像级 re-focalization**:center-crop 匹配窄 FOV 内参,但**造不出真实 tele 分辨率/MTF/光学压缩/SNR/rolling-shutter/畸变**。ZOD 3848×2168 120° 相机裁 60° 适合**受控 ablation**,**但不得宣称等价真实 H60 tele**(除非有真实 wide/tele 配对验证)。= R1 已选的 synthetic-hetero 探针,定位"虚拟 FOV stress test"。

**(c) 全仿真(CARLA/AWSIM)**:可定义任意 wide+tele+LiDAR rig + 完美 3D 灯/标志标签 + 任意距离,但 sim-to-real 域差。**nuCarla**(2025)证明 CARLA 派生 BEV 数据集可发表。**定位:可控辅助 split / 预训练,非旗舰主张。**

## 3. Q3 — 3D 交通要素标签(最难,但已比预期可解)

**修正 round-3 的"无公开 3D 交通要素数据集"说法**(过强):
- **ZOD 是例外**:human-verified **9-DOF 3D 框,交通标志 156 类 + 灯,到 245m**,**CC BY-SA 4.0(最干净可发布)**。⚠️**冲突#1**:gemini 称"human-verified 9-DOF";codex 称需审计"是否每个 sign 实例都有 9-DOF 3D 框,抑或部分仅图像级"。→ **直接审计 ZOD 标注粒度。**
- **Waymo**:有 3D **标志**框,**无 3D 交通灯框**(灯在 2D/panoptic/semantic)。**AV2**:地图含 3D 车道/人行道几何,**无灯/标志物体几何**。**OpenLane-V2**:交通要素是 **2D 前视框** + 拓扑,车道才是 3D。
- **自动标注 = 关键使能 + 蓝图**:**aiMotive "Accurate Automatic 3D Annotation of Traffic Lights and Signs"**(arXiv 2409.12620,ECCV-W 2024,Kaggle 数据集):**仅用 RGB 2D 检测 + GNSS/INS(无需 LiDAR),多帧三角化出时序一致 3D 框,到 200m,均距误差 0.2-0.3m**。**DTLD/DriveU**(23万 2D 灯)= 可被抬升的原料;ATLAS(2025);Bosch/LISA/S2TLD/Mapillary。
- ⚠️**冲突#2(自动标注泛化)**:aiMotive 三角化**重依赖高精 GNSS/INS**;用于里程计噪声大的旧 log 可能 3D 框错位,过不了严格 3D 度量评测。→ 限用于高精位姿源,或加人工审计 gold 子集。

## 4. Q4 — 推荐组合 + reviewer 防御

**推荐(无真实 rig):派生「标注层」而非原始数据二次打包** —— 公开 log 为不可变源,发布:converter + split + 标定归一化 metadata + 虚拟相机定义 + **带不确定性的 3D 交通要素标注** + 评测代码。
- 核心源:ZOD / Waymo / AV2 / nuScenes,**逐源 license gate**。
- 标签:Waymo/ZOD 有效处取 3D 标志 + aiMotive 式三角化灯/标志 + **统计显著子集人工审计 + 置信度分层**(不假装伪标签都是 GT)。
- 传感器:真实源相机 + 虚拟 wide/tele split;神经重模拟单列为 **"rendered heterogeneous rig" track**。

**综合排序(保真×可发布×solo-dev 可行)**:
1. **混合(真实公开 merge + 自动标注 3D 交通要素 + 有限且经验证的 neural-resim track)** —— 若标签审计扎实,top-CV 故事最佳。
2. merge-only + 新 3D 交通要素标注 —— 更可行可辩,但异构 wide+tele 新意弱。
3. 图像 re-focalize —— 易复现,**必须称"虚拟裁剪/FOV"非真实 tele**。
4. neural-resim 优先 —— 新意最高,但 held-out 渲染 + 小目标几何失败则致命。
5. sim-only —— 辅助控制,主张弱。

**license 与发布(有先例、可行但需 gate)**:Occ3D-nuScenes/Waymo、OpenLane-V2(**CC BY-NC-SA 4.0**,代码 Apache)、nuScenes-Occupancy 都是**已发布的 NC 派生 benchmark**,NeurIPS/CVPR D&B 接受 = 我们的模板。**ZOD CC BY-SA 最干净**;含 Waymo(非商用+再分发受限)/AV2(NC-SA)派生标注的 benchmark 须**门控下载 / 要求用户按原条款自取上游数据**。ZOD 干净但**单独扛不起整个 benchmark**。

**须预防的致命 reviewer 异议**:① "tele 视图是假超分"② "伪 3D 灯不是 GT"③ "聚合分数掩盖源偏差"④ "license 不允许干净再分发"⑤ "渲染相机奖励渲染伪影"⑥ "灯/标志标签是地图先验非可观测传感器标注"。

## 5. 分歧 / 待核(disagreements)
- **#1 ZOD 3D 标注粒度**:gemini=human-verified 9-DOF 灯+标志到 245m;codex=需审计是否全部 9-DOF 或部分图像级。→ **直接查 ZOD docs。**(若属实,ZOD 几乎现成提供长距 3D 交通要素,大幅降风险。)
- **#2 neural-resim 保真是否够 top-CV**:三方都点 novel-view 外推退化;codex 最强否定(超分先验非测量)。→ **held-out 真实相机验证是 make-or-break,本身可能是一篇方法论贡献。**
- **#3 自动标注泛化**:依赖高精 GNSS;噪声位姿源会错位。→ 限高精源 + 人工 gold 子集。
- **#4 评测口径**:单一 pooled leaderboard vs per-source + 宏平均(Uni3D 证据偏后者)。
- **#5 Waymo 灯**:能否把 Waymo 新 semantic/panoptic 灯标签转成度量 3D 框未解(官方 3D 框只列标志)。

## 6. 对路线图/论题的影响(不进计划,仅记录)
- **解除真实 rig 对论文的硬依赖** —— top-CV benchmark 现可纯开源构建。真实 rig 退化为"若可得则加分的验证 slice / 落地目标",非论文前置。
- **论题可重构**(更强、政策免疫):*从公开 AD log 合成 异构 wide+tele + 长距 3D-context benchmark 的方法学(neural-resim + 自动 3D 标注 + 多源 merge),并给基线*。与 [[academic-direction]] 统一论题合并:benchmark 交付物现有**纯开源实现路径**。
- R1 的 synthetic-hetero 探针(图像 re-focalize)正确归位为"虚拟 FOV"受控实验;真实 tele 主张须靠 neural-resim + held-out 验证。
- 依赖链清理:旗舰论文**不再卡** calibration R0.6(b) / 真实采集;改卡 **neural-resim 保真验证 + 自动标注审计 + 逐源 license gate** 的工程量。
- anti-stereo 红线不变;feasibility 已放宽(实验可用重模型,仅最终部署模型过 Orin)。
