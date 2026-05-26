# 第 1 轮 — 相机-only BEV 3D 检测 bake-off + 合成异构探针(Pilot-A)+ Pilot-D 数据有效性审计

> 本文件由 `docs/templates/round_template.md` 复制填写,**所有标题保留**;留空处写 `n/a`。
> 计划阶段(本文件)冻结**范围 + 预承诺决策规则 + 轨道 + 评估/统计协议**;`决策应用`/`评估矩阵结果`/`BEV 评审覆盖`
> 在 `docs/reports/phase_1.md` 报告阶段填写。战略入口 = `research/paper_portfolio.md`(v2,codex-AGREED)。
>
> **状态**:草稿,待 C1 `codex-plan-conflictor` 迭代对抗至 `VERDICT: AGREED` 后方可执行。
> **注**:本文件始终是**第 1 轮(R1)**计划;文中提到的 C1"r1/r2"指对抗评审的轮次,与项目轮次编号无关。

---

## 范围(Scope)

- **任务**:nuScenes 上的**相机-only BEV 3D 检测多模型 bake-off**,叠加两条平行子任务:
  (1)**合成角分辨率探针 = Pilot-A**(从 nuScenes CAM_FRONT 光学 crop/downsample 出 **source-wide 臂**(全 FOV)
  与 **center-narrow 臂**(中心裁切、角采样更密)前向对,检验"center-narrow 是否在同算力下跑赢 source-wide crop 的远场目标,
  增益是否机制级"。**注:nuScenes CAM_FRONT 有效 HFOV ≈ 70°(从 intrinsics 计算并 log),无法合成真实 H120 wide;
  "H120/H60"仅作目标-rig 类比,非测得的合成 FOV**);(2)**Pilot-D 数据有效性审计**(只读,**不训练**:审计 ZOD/aiMotive 3D 交通要素标签
  的精度与按距离/类别覆盖,产出 D 方向的 go/no-go)。
- **数据集快照**:nuScenes **v1.0-trainval**,官方 700/150 train/val split。
  - vertical-slice 先行:**v1.0-mini** 跑通转换 + 训练 wrapper + eval 管线 + SEED/metrics 落盘后,再上 trainval。
  - 转换产物 freeze:写 `DATA_FREEZE.txt`(转换仓库 commit + info pkl 的 sha256 + nuScenes-devkit 版本 +
    map-expansion 版本);**§1 EDA 全部检查通过前不开训**。
- **参与模型(bake-off 轨道)** —— **NDS 用 repo-verified R50 数(非历史笔记中的虚高值)**:
  | 轨道 | 角色 | repo(pin 待 vertical-slice 锁定) | repo-reported R50 val |
  |---|---|---|---|
  | **BEVDet4D-Depth R50**(CBGS) | LSS/dense 锚点 + 主部署候选 | `HuangJunJie2017/BEVDet` `dev3.0`,Apache-2.0 | 48.3 NDS / 36.1 mAP |
  | **StreamPETR R50**(900q) | sparse-query 精度参照 | `exiawsh/StreamPETR`,Apache-2.0 | 53.7 NDS / 43.2 mAP |
  | **Sparse4Dv3 R50** | **长距 query 中心比较(Pilot-A 载重)** | `HorizonRobotics/Sparse4D` `v3.0`,MIT | 56.4 NDS / 46.5 mAP |
  | **BEVFormer-tiny** | dense-transformer 天花板/压力参照(**非部署候选**) | `fundamentalvision/BEVFormer`,Apache-2.0 | 35.4 NDS(small 47.9,租卡时可加) |
  > 每轨道独立 venv(四套 mmcv/mmdet/mmdet3d pin 互不相容);**共享层 = nuScenes 转换 + eval/metrics.json 管线**,**不**尝试单一共享训练环境。
  > **环境验收 gate(分配训练资源前必过)** `[FROZEN]`:独立 venv **不**自动解决 CUDA/PyTorch/mmcv-full/编译器/驱动/自定义 CUDA 算子
  > (BEVPool、MSDeformAttn 等)的互斥 —— 每轨道须先填**环境验收表**:精确 CUDA / torch / torchvision / mmcv / mmdet / mmdet3d /
  > 编译器版本 + **自定义算子 build 状态** + **一条命令的 eval smoke 通过**;未过此表的轨道不进入训练排程(记入 `docs/ops/`)。
- **本轮排除**(写清以防范围漂移):
  - **不做 LiDAR 融合**(R1 = 纯相机 baseline;"camera-input + LiDAR-supervision" 的 A1 形态属 R2+)。
  - **不做真实 rig 适配**(依赖 calibration R0.6(b) 旋转外参,仍 pending)。
  - **不调 BEV grid 范围/分辨率**(用各 repo 默认,保 paradigm 可比性)。
  - **不做 INT8**(本轮部署轴仅 FP16)。
  - **不做 E1 NVS benchmark**(推迟到后续轮)。
  - **不训练 D context 模型**(本轮 D 仅做只读数据有效性审计 Pilot-D)。
  - **不把 Far3D 作为 R1 nuScenes 轨道**:Far3D 仓库明确不含 nuScenes config(仅 VoV-99/Argoverse2),
    无法作 nuScenes 中心比较 → **Sparse4Dv3 R50 替代该角色**;Far3D 顺延 R2(AV2/ZOD 长距,其原生 config 所在)。
- **dev 算力**:默认单 **RTX 4090 D 24GB**;BEVFormer-small/base 与多轨道并行需要时**租多卡,记录 GPU-hours**。
  BEVFormer-base(峰值 ~28.5GB)**不可单 4090 训**,仅租卡;本轮默认只跑 tiny。

## 预承诺决策规则(Pre-committed decision rules)

> **关键**:本节训练开始前写完并提交。训练完成后**只允许应用、不允许修改**;唯一修改路径 = 开下一轮。
> 标 `[FROZEN]` 现在即固定;标 `[临时]` 须在 **Pilot smoke 数据上冻结、且在查看完整结果之前**(见 §A.6 freeze hash)。

### 一、bake-off 主规则(按优先级)

1. **精度主阈值(绝对 + 相对双判)** `[FROZEN]`:**候选基线**(BEVDet4D-Depth / StreamPETR / Sparse4Dv3)合格 =
   nuScenes val **NDS ≥ 0.40** **且**复现 NDS 落在 repo-verified 同-backbone/同-config 数的**预声明容差**(`[临时]` 例 −2 NDS)内。
   - **BEVFormer-tiny/small = 压力参照,非候选基线** `[FROZEN]`:其 35.4/47.9 NDS 仅作 dense-transformer paradigm 参照,
     **豁免** NDS≥0.40 资格判定,**不参与入选基线评比**(防"低阈值误纳弱 ref")。
   - **硬排除带** `[FROZEN]`:复现 NDS **低于 repo-verified config > 4 NDS** → 该轨道**仅作可行性记录,不进研究排名**,
     除非全部候选在**同一缩短 schedule** 下重跑可比;−2~−4 区间须书面 cost/compute 解释。差距更大不得靠"写理由"放行。
   - **参照元组冻结** `[FROZEN]`:每轨道开训前冻结**精确 upstream commit + config 路径 + config hash + reference-metric 来源 + 本地 patch hash**
     (写入 freeze-hash 清单);复现容差**只对该冻结元组**生效,事后不得换 commit/config/预处理以挑有利参照数。
   - **smoke 门(非复现门,非选择门)** `[FROZEN]`:正式训练前的 smoke **只校验非选择性 plumbing**:trainer 退出码 0、
     loss 有限且 N 次迭代内下降、evaluator 产出 **schema 合法的 metrics**、至少一条非空 prediction/GT 匹配路径被执行;
     **明确:smoke 阶段不得用任何 NDS/AP 阈值 gate 轨道纳入**。完整复现目标只在跑完官方或明确缩短的复现 schedule 后核
     —— **不**用首-epoch/短-schedule 的不稳定 NDS 作 ±N 复现 gate。
2. **训练可行性门槛** `[阈值临时]`:须在单 4090 24GB 上以 **≤ X GPU-hours** 收敛到合格基线;否则标 **"需租卡"**(不淘汰,记成本)。
   BEVFormer-base 直接标"需租卡"。**"收敛"操作化** `[FROZEN]` = 在固定复现 schedule 下 **best val NDS by epoch** 达到 §一.1 合格线(绝对+相对双判);报告须给 **epoch 曲线 + final-epoch delta**(防噪声峰值充数)。
   - **定位**:X 是**资源预算标签,不是模型质量淘汰门**(质量判定归 §一.1);报告须给 **normalized GPU-hours/epoch + 投影全-schedule GPU-hours(含假设)**,
     因 vertical-slice plumbing 时间不能直接外推时序模型/CBGS 的全 schedule 收敛成本。
   - **反游戏化**:X 及其计算公式在 **vertical-slice 实测后、查看 trainval 结果之前**冻结(写入 freeze hash),**不得**为保留某偏好模型事后设定。
   - **成本上限**:单轨道租卡成本估算超过 `[临时]` 上限时,"需租卡"标记**触发 PI 决策**(继续 / 换 config / 弃轨道),不无限期搁置。
3. **部署可行性门槛(FP16-only,机会性记录,永不 gate 研究)** `[FROZEN]`:在各轨道 `metrics.json` 写
   `deploy` 块,记 **状态枚举 + 数值**,非 pass/fail:
   - ONNX 导出 `{success | success-with-workarounds | failed}` + 阻塞算子;
   - Orin(AGX Orin,FP16)TRT 构建 `{built | built-with-plugin | failed}` + 所需插件;
   - 估算 ms/帧(标注 **估算 vs 实测**;本轮允许估算);
   - 阻塞算子插件状态 `{available | authored | none}`。
   - 已知先验(待验证,非结论):BEVDet4D-Depth(BEVPoolv2)Orin-FP16 ~27–29ms = 安全;StreamPETR Orin 证据弱
     (有 NVIDIA DL4AGX 一方路径);BEVFormer(MSDeformAttn)= 有风险。
   - **INT8 本轮排除**,仅作入选基线的结转项。
4. **选型规则 —— 研究排名与工程排名分离** `[FROZEN]`(消解"部署 never-gate 却又决平局"的矛盾):
   - **研究排名(决定 A1 主 backbone / 入选基线)**:仅按 **精度 → 机制证据(§A)→ 向 R2 的可扩展性 → novelty**,
     **部署可行性不参与**;`deploy-blocked` 不影响研究排名。
   - **工程排名(决定 test-when-feasible 的部署候选)**:在研究排名之上**单独**计算。**平局定义 = headline NDS 点差 < 2 pp
     或 scene 级 CI 重叠**(仅点差小但 CI 重叠 = 统计不可分,同样进平局),依次 **(a) 部署可行性**(built > built-with-plugin > failed;
     built 内 ms/帧低者)> **(b) 许可证**(Apache/MIT > NC/GPL)> **(c) BEVFusion 融合终局可扩展性**。部署仅决**工程排名**平局,绝不回灌研究排名。
   - **(c) 可扩展性的可观测定义** `[FROZEN]`(防主观偏好):模块化相机 encoder、可导出 BEV 特征、已有融合分支或兼容
     mmdet3d 特征张量契约、license 兼容、依赖栈在维护 —— 按这些**可核验属性**打分,不凭印象。
   - **`deploy-blocked` 工程判定** `[FROZEN]`:连续两轮(本轮 + R2 探针)ONNX 或 TRT 构建 `failed` 且无 `available/authored`
     插件路径 → 标 "engineering-impractical",退出工程候选(**保留研究价值**)。
   - **paradigm 对冲规则** `[FROZEN]`:dense-LSS 锚点在 A1 目标远 bin 上被 sparse-query 轨道按**预登记 margin**
     (`[临时]` 例 Sparse4Dv3 ≥ +2 NDS on far bins,scene 级 CI 不重叠)超出 → **触发**结转的算力/分辨率/schedule 归一化复跑;
     **仅在归一化复跑确认该 margin 仍成立后**,sparse-query 升为 A1 主 backbone(接受 R2 融合摩擦)—— 不在未归一化的默认 config 差上直接提升。

### 二、评估 + 统计协议(冻结于训练前;数值见标注)

> 来源:A2 `data-scientist` R1 协议。`决策应用`是结果阶段,本节只冻结**怎么测、怎么判**。

- **距离分层 bin** `[结构 FROZEN;floor 临时]`(ego 径向 `r=√(x²+y²)`):
  **B0 0–20m(近)/ B1 20–30m(中)/ B2 30–40m(nuScenes 远场)/ B3 40–50m(超有效距离,探针-only)**。
  B2+B3 = **"nuScenes 远场"**(刻意**不**叫"长距")—— **明确:R1 任何结果都不能验证 100m+ / 400m 的长距 claim**
  (那属 R2 的 AV2 / ZOD / TruckDrive)。**B3 仅探针、永不进 headline NDS,且无论正负都报告**(防选择性叙事)。
  matched TP/FP/FN 随 **GT 的 bin**;未匹配 FP 按预测自身 range 入 bin `[FROZEN]`。
- **评估器验证(前置 gate)** `[FROZEN]`:自定义 bin / bootstrap 启用前,**先**让 wrapped evaluator 在不分 bin、不重采样下复现官方
  nuScenes metrics —— **计数/split 完全相等;浮点指标(NDS/mAP/TP-errors)绝对误差 ≤ 1e-6**,并 log 所有 delta(避"逐位"因库版本/浮点序
  误杀有效 wrapper)。并文档化 bootstrap 重复 scene 的表示方式 —— predictions **不得朴素拼接**而破坏 score-ranked PR 累积,
  须按官方 PR 累积语义在抽样多重集上正确重算。验证不过则不报任何分层/CI 数。
- **headline 指标口径** `[FROZEN]`:headline NDS/mAP 用**官方 per-class eval 半径**(标准类 50m,barrier/cone 30m),
  >40m 作**独立分层分析("beyond-spec / probe"),绝不并入 reported NDS**。per-bin 只报 AP + per-bin TP errors;
  **禁止 per-bin "NDS"**(NDS 是数据集级合成量)。
- **最小样本 floor —— "不可报告"规则** `[floor 临时,随 §1.2 EDA 冻结]`:per-cell(class×bin)GT < **150** `[临时]` → 该格记 "—"
  且不进任何均值/claim;per-bin 聚合 GT < **500** `[临时]`;弱类 {bicycle, motorcycle, pedestrian, traffic_cone, barrier}
  远 bin 若 EDA 显示达不到 floor → **现在即预声明该格不可报告**。CI 半宽 > **8 AP** `[临时]` → 记 "wide-CI / 仅指示",不作判定**且不得进入任何 claim 叙事**。
  **反游戏化** `[FROZEN]`:floor 在**查看任何结果之前**随 §1.2 EDA 计数冻结并写入 freeze hash;**结果出来后不得调整 floor 以增删任何 cell**
  (防"抬 floor 隐藏不利的弱类/远 bin"或"降 floor 救入有利格")。**报告须附"被排除 cell 表 + 各 cell 分母(GT 计数)",且作 headline context 呈现(非仅附录)**,防分层均值被静默挑拣抬高。
- **重采样/CI 单位 = scene(序列)级,非 frame** `[FROZEN,载重]`:同一 scene 内 2Hz 关键帧时序自相关
  (同物体/位姿/光照/遮挡复现),帧级重采样**低估方差**(有效样本 ≈ #scenes 而非 #frames),且时序模型
  (StreamPETR/Sparse4D)预测跨 scene 显式相关 → 必须 scene 级 cluster bootstrap。
- **bootstrap** `[FROZEN;B 临时]`:对 150 val scenes 做 cluster/block bootstrap,`B=2000` `[临时,≥1000]` 次,每次**有放回抽 150 scenes**,
  在抽样 scene 多重集上**从头重算**完整 nuScenes 指标(AP 对 match 非线性,不可对已算 per-frame AP 重采样);
  报 2.5/97.5 百分位 CI + bootstrap SE。**两臂比较 = 配对**(同一抽样多重集上同时评两模型,统计量 = 每复制的差 Δ);
  **显著性 = Δ 的 95% CI 不含 0**。bootstrap seed 记入 `metrics.json`。多重比较:预声明**单一主端点**作 headline 判定,
  其余 cell 作 secondary,按 Benjamini–Hochberg FDR `q=0.10` `[临时]` 控制、只报不作独立 gate。
- **eval 仅在 nuScenes 标注关键帧上**(sweep 无标注)`[FROZEN]`;沿用官方 GT 全集(含 `num_lidar_pts==0` 的框,不静默丢弃)`[FROZEN]`。

### 三、Pilot-A 通过标准(**合成角分辨率探针**)`[临时 — pilot 数据上冻结;详见 §A]`
**定位(FROZEN)**:Pilot-A 是**合成角分辨率/采样探针,不是真实 tele 光学测试** —— nuScenes CAM_FRONT 的中心裁切+上采
**无法**造出原传感器没有的真实 telephoto 信息(镜头 MTF、曝光、运动模糊、rolling shutter、真实 wide+tele 时序/overlap 均不在内)。
**问题(FROZEN)**:**center-narrow 臂**是否在**同算力 source-wide crop** 上跑赢 nuScenes 远场(B2/B3)目标,且增益**机制级**
(角采样分配效应,**非**"更多像素",且经 §A.2b 全部 parity 消融后存活)。**FOV 实情**:CAM_FRONT 有效 HFOV ≈ 70°,
"H120/H60"仅目标-rig 类比;探针只测"窄 FOV-高角密度 vs 全 FOV"。**许可 claim 上限**:PASS 仅许"角分辨率分配在同算力下贡献远场 AP",
**禁止**宣称真实 tele 光学或真实异构 rig 性能,直至在真实/光学保真数据上验证(R2+)。通过标准、反事实臂、parity 消融、机制-局部性
检验、overlap duplicate/FP 上限与近场不退化守护**全部见 §A,并在查看任何结果之前冻结(freeze hash)**。
**阴性 → A1 降为"异构 rig 鲁棒性/分析"小贡献(非退守 B1)**。

### 四、Pilot-D 数据有效性 gate `[方法 FROZEN;floor 临时;详见 §B]`
先 **data-validity 门(训练前、只读)**:审计 ZOD(SDK 可得性 = 硬 gating 风险;3D 为 LiDAR-visible 条件式,
须量化 2D-vs-3D 覆盖)与 aiMotive(无 LiDAR、精度未独立佐证,须 gold 子集抽检)。**PASS** = ≥1 源在足够 (class×bin)
格清过覆盖+精度 floor(ZOD 选用时 SDK 可得);**BLOCK** = ZOD-SDK 不可得且 aiMotive gold 抽检不过 → Pilot-D 阻塞,
报 null/infeasibility 并结转标签获取阻塞。**不在未审计标签上训练 D。**

## 训练轨道(Tracks)

| 轨道(model+size) | 启动脚本(待 D4 创建) | venv / 环境 | 备注 |
|---|---|---|---|
| **bevdet4d-depth-r50-cbgs** | `scripts/training/train_bevdet.sh` | `BEVDet/.venv`(dev3.0 fork pin) | LSS 锚点 + 主部署候选;vertical-slice 先行;config `bevdet4d-r50-depth-cbgs.py` |
| **streampetr-r50-900q** | `scripts/training/train_streampetr.sh` | `StreamPETR/.venv` | sparse-query 精度参照;config `stream_petr_r50_flash_704_bs2_seq_24e.py` |
| **sparse4dv3-r50** | `scripts/training/train_sparse4d.sh` | `Sparse4D/.venv`(v3.0) | **长距 query 中心比较 = Pilot-A 载重**;config `sparse4dv3_temporal_r50_1x8_bs6_256x704.py` |
| **bevformer-tiny** | `scripts/training/train_bevformer.sh` | `BEVFormer/.venv` | dense-transformer 压力参照,**不计入部署评分**;small 仅租卡时加;base 不上 4090 |

> **复现性硬约束**:每条轨道运行目录必有 `args.yaml`/resolved config + `SEED.txt`(训练 START 前预写,**resume 不重写**);
> 评估产出 `runs/<model>/<run_id>/metrics.json`(nuScenes NDS/mAP/TP-errors + 本轮新增 `deploy` 块 + 分层 bin + bootstrap CI + seed)。
> 训练 wrapper `exec` trainer(无 post-exec 行、无 `|| true` 掩盖)。脚本由 **D4 `script-maintainer`** 创建,经
> **B2 `code-reviewer` + C3 `codex-review-conflictor`** 双 AGREED 后方可跑(训练 wrapper / 数据转换属关键脚本)。

## 评估矩阵(Eval matrix)

> 计划阶段冻结**测什么**(下表维度);`是否完成` + 链接在 `phase_1.md` 报告阶段填。

| 维度 | 说明 | 是否完成 |
|---|---|---|
| 精度(nuScenes val) | NDS / mAP / per-class AP / mATE·mASE·mAOE·mAVE·mAAE;**+ 分层 per-(class×bin) AP + per-bin TP errors + scene 级 bootstrap CI** | 报告阶段 |
| 训练成本 | config 尺寸、收敛 epoch、峰值 VRAM、GPU-hours、是否 4090-feasible | 报告阶段 |
| 部署可行性(FP16) | ONNX 导出 / Orin TRT FP16 构建 / 估算 ms-帧 / 阻塞算子插件状态(`deploy` 块) | 报告阶段 |
| **Pilot-A** | 反事实臂结果 + 主端点 lift + Δ 的 scene 级 CI + 机制-局部性检验 + overlap duplicate/FP + 近场不退化(§A) | 报告阶段 |
| **Pilot-D 审计** | ZOD/aiMotive 覆盖+精度审计表 + 数据 gate 裁定(§B) | 报告阶段 |

特别关注弱类(nuScenes:bicycle / motorcycle / pedestrian / traffic_cone / barrier):报 per-class AP,
**远 bin 弱类格按 §1.2 EDA 预声明可报告性**(bicycle/motorcycle 的 B2/B3 极可能预声明不可报告)。

## 决策应用(Decision applied)

> **报告阶段(`phase_1.md`)填写**;本节计划阶段为 `n/a`。预置应填项:
> - 入选基线(model + config)+ 触发的规则(引用 §一/§A/§B 原文一句)。
> - 被淘汰/降级轨道 + 一句原因。
> - 若无轨道达标:明确写"无入选;触发回退路径 X"。
> - Pilot-A 裁定(A1 成立 / 降为鲁棒性分析);Pilot-D 裁定(D go / null / blocked)。

## BEV 评审覆盖(BEV review coverage)

> **报告阶段填写**;计划阶段 `n/a`。**coverage gate `check_bev_coverage.py` 自 run #1 生效**:
> 写 `phase_1.md` 前,所有已评估 `(model/run_id)` 的 `bev-reviewer` ledger 须全 `current`(无 `never`/`stale`);
> 否则按 CLAUDE.md 流程逐 run 决定 review-now/defer,或一次性 `runs/_review/.gate_override` + 记 `bypass_log.csv`。
> **额外(防消失)**:coverage gate 只查**已评估** run;报告须**另列"已尝试但未评分/中止的 run"**(失败/OOM/主动未评),附原因,避免这些 run 静默消失。

## 结转下一轮(Carry-forward to Round N+1)

> **不允许 "TBD"**;每条可执行、可量化,标注 **(责任人 / 产物路径 / 截止轮次 / 二值验收标准)**。

- [ ] **ZOD-SDK 可得性核查(Pilot-D 关键路径)**(责任人 A2+captain / 产物 `phase_1.md` 审计节 / 截止**本轮内** /
  验收 = 可得性结论 + 若可得则 2D/3D 覆盖表):确认 devkit/3D 标注 loader 在本环境可用 + CC BY-SA 4.0 再分发合法;
  不可得 → Pilot-D 阻塞,在 `phase_1.md` 明示(类比 B1 的 TruckDrive 风险)。
- [ ] **TruckDrive(400m,2603.02413)可得性核查(gates B1)**(责任人 captain / 产物 spike 备忘录 / 截止 R2 规划前 /
  验收 = 可得/不可得二值结论):不可得 → B1 永久降为 appendix、title/abstract 不得宣称 400m(退守 AV2 150m + ZOD 245m + aiMotive 200m 口径)。
- [ ] **Far3D 轻量可行性 spike**(责任人 E3+A1 / 产物 `research/` spike 备忘录 / 截止**本轮内** / 验收 = 一页结论 + 明确归类):
  核 (a) nuScenes config 可得性、(b) 转换工作量、(c) license/依赖。**停止条件(任一命中即判"工程成本高 → 顺延 R2(AV2/ZOD 原生 config),非科学排除")**:
  pin 环境后仍无可跑 nuScenes config 超 **16 工时** / 依赖冲突在 pin 环境下未解 / 缺必需标签。若发现低成本 nuScenes 路径 → 回补为 R1 第 5 轨道
  (**仅限 R1 训练 freeze 之前**;任一官方 trainval 轨道开训后 Far3D 即 R2-only,不再回补,防迟到的范围重开)。
- [ ] **修正 `research/assets_reference.md` 的虚高 NDS**(历史虚高值 52.3/54.6/47 等 → repo-verified R50)(责任人 D3 `doc-manager` /
  产物 `assets_reference.md` / 截止 R2 规划前 / 验收 = **assets 表与本计划轨道表 + 每轨道 freeze-hash 清单的 reference-metric source 完全一致**,不写死硬编码数)。
- [ ] **§5b / §A / §B 全部 `[临时]` 数值在 Pilot smoke 数据上冻结**为预承诺决策规则(责任人 captain+A2 / 产物 freeze-hash 清单文件 / 截止开训前 /
  验收 = 冻结清单 + hash 落盘,**每个冻结 margin/floor 附一行理由:"据 EDA/pilot 方差、在查看完整结果前选定,非据模型结果"**)。
- [ ] **E1 NVS benchmark 可行性 scoping**(责任人 captain / 产物 `research/` scoping 备忘录 / 截止 R2 规划前 / 验收 = NeuRAD/SplatAD 候选 + held-out 真实相机协议草案 + 跨 ≥2 检测器 delta 可行性判断)。
- [ ] **入选基线走完整 Orin 部署集成 + INT8**(责任人 A1+A4 / 产物 `runs/<model>/` deploy 报告 / 截止 R2+ / 验收 = INT8 PTQ/QAT 精度-延迟曲线 + Orin 实测 ms/帧)。本轮仅 FP16 feasibility 探针。
> **依赖追踪(非 carry-forward 动作,不适用 owner/验收 四元组)**:**R2 真实 5 相机 rig** 依赖 calibration **R0.6(b) 旋转外参**
> (当前 pending)+ 真实 rig 数据采集 —— 属外部依赖,R1 不可执行,仅追踪;解锁后再转为 R2 计划的 carry-forward 动作。
- [ ] **引用核验**(责任人 D2 `paper-researcher` / 产物 `phase_1.md` 引用表 / 截止报告前 / 验收 = 每条 ID 标 verified|unverified):
  `phase_1.md` 引用 CoIn3D(2603.05042)/TruckDrive(2603.02413)/FishBEVOD/LRS4Fusion 等 future-dated arXiv ID 前逐条 verify-before-cite;
  unverified 不得作 claim 支撑。
- [ ] **算力/分辨率/schedule 归一化复跑(混淆控制)**(责任人 A1+A2 / 产物 `runs/` + 归一化对比表 / 截止 R1 末或 R2 初 / 验收 = 对比表):
  R1 bake-off 用各 repo **默认 config**(分辨率/epoch/CBGS/aug 各异),故跨 paradigm 的 NDS 差**被输入尺寸/训练预算混淆**,
  只能作"paradigm 在各自推荐配置下的表现"陈述,**不能**直接归因到架构;入选 top-2 paradigm 须在 **同分辨率/同 schedule/同 aug** 下复跑一次以隔离架构效应。
- [ ] **候选扩展项(本轮排除,记录已考量)**:BEVDepth(显式 depth 监督隔离消融)、PETRv2/SOLOFusion(更强相机时序参照)、
  BEVFusion 相机分支(更贴融合终局)、test-dev 提交(防 val 过拟合)、CBGS vs 非-CBGS 控制 —— 择优在后续轮纳入,理由记 `phase_1.md`。

## 报告(Report)

- 计划文档:`docs/planning/round_1_plan.md`(本文件)。
- 阶段报告:`docs/reports/phase_1.md`(报告阶段创建,经 **C2 `codex-report-conflictor`** 迭代对抗至 AGREED 后提交)。
- 变更记录:在 `phase_1.md` "变更记录"章节追加,不覆盖历史。

## 团队签字(Team sign-off)

| 角色 | 必经环节 | 完成 |
|---|---|---|
| 计划 | C1 `codex-plan-conflictor` 迭代对抗至 `VERDICT: AGREED` | **Y(5 轮收敛,r5 AGREED;全程无 fatal,逐轮收紧)** |
| 选型 | E3 `oss-tool-vetter` 候选表(许可/部署/维护门禁)→ C1 | Y(本轮已出 4 轨道表;C1 复核中) |
| 训练/评估 | A1 `ml-engineer` 完成轨道;A2 `data-scientist` 解读指标(协议已出) | 执行阶段 |
| 关键代码 | 训练 wrapper/转换/导出脚本经 B2 `code-reviewer` + C3 `codex-review-conflictor` 双 AGREED | 执行阶段 |
| 评审覆盖 | D1 `bev-reviewer` ledger 全 `current` | 报告阶段 |
| 报告 | C2 `codex-report-conflictor` 迭代对抗至 `VERDICT: AGREED` | 报告阶段 |

---

## 附录 A —— Pilot-A 协议(**合成角分辨率探针**,冻结于查看结果之前)

> 防御 carry-forward 风险("A1 机制或被 annotation/calibration/image-quality 伪影、scale-prior、aug 分布、相机数差异等解释,
> 或只是更多像素")的核心防线。**重申**:本探针不验证真实 tele 光学;PASS 的 claim 上限见 §三。

- **A.1 合成 rig 构造** `[方法 FROZEN]`:从 nuScenes CAM_FRONT 光学合成前向对:
  **source-wide 臂** = 全 FOV(CAM_FRONT **有效 HFOV ≈ 70°,从 intrinsics 计算并 log**)下采样到模型输入分辨率;
  **center-narrow 臂** = CAM_FRONT 中心裁切到更窄 FOV 后重采到**同输入分辨率**(远/中心目标角采样密度更高)。
  **H120/H60 仅作目标-rig 类比,不作测得 FOV 标注**;所有 crop/裁切 **查看结果前注册**;共享 backbone/BEV grid/schedule/seed 集;记录精确 FOV 裁切因子 + 各臂有效 HFOV。
- **A.2 反事实臂(more-pixels 控制)** `[集合 FROZEN]`,在 **sensor 层与 model 层双层**算力/分辨率匹配:
  ① **center-narrow**(treatment);② equal-FLOP source-wide;③ equal-resolution source-wide;④ crop-from-wide(取 center-narrow 区域
  但用 source-wide 原生角采样,隔离"只看中心"vs"更高角分辨率");⑤ duplicated-front(两份 source-wide,控"更多前向 token/算力");
  ⑥ camera-drop(丢 center-narrow / 一路前向)。
  **comparator = ②③⑤ 中得分最高者**("取最强 more-pixels 基线"规则现在冻结,基线选择按 §5b 预登记)。
  **匹配口径(FROZEN,防"挑弱基线"漏洞)**:②③⑤ 须与 ① **同 backbone/同 BEV grid/同 schedule/同 aug**,
  算力/分辨率在 sensor 层与 model 层双层匹配且**数值记录于 plan freeze**。
  **随机性公平(FROZEN)**:各臂记录 model-init / dataloader-order / augmentation / bootstrap 的全部 RNG seed;任一 job 中途重启走了不同随机路径
  → **该臂按相同 seed 集重跑**(同 seed 不足以保证 dataloader/分布式确定性)。
  **调参预算(FROZEN,任何 Pilot-A 训练前冻结)**:= 各臂相同的**精确 trial 数 + 允许调超参清单**,附表(每超参:**默认值 / 搜索值 / shared 还是 arm-specific**),
  防"排除某臂关键超参"或"非对称改某臂默认"。
- **A.2b parity 消融(机制语言的前置条件)** `[集合 FROZEN]`:仅当以下 parity 消融证明 center-narrow 增益**不能**被这些混淆解释时,
  方可使用"机制级"措辞 —— ⑦ **calibration 扰动**(对 center-narrow 臂注入标定噪声,验增益非裁切引入的标定伪影);
  ⑧ **augmentation parity**(各臂同一 aug 分布,排除 crop 改变 aug 统计);⑨ **object-scale 分布 parity**(对齐各臂训练见到的目标尺度先验);
  ⑩ **camera-count parity**(排除增益来自前向相机/ token 数变化,与 ⑤⑥ 联合);⑪ **single-camera center-crop 基线**(单相机中心裁切,
  隔离"中心 FOV 类别/位置偏置")。任一 parity 消融显示增益主要由该混淆解释 → **机制 claim FAIL**(即使聚合 lift 为正)。
- **A.3 主端点(单一,预声明)** `[结构 FROZEN;阈值临时]`:**center-narrow 对最强同算力 more-pixels 基线,在 B2(30–40m)bin、
  过 §floor 的标准类均值上的长距 AP lift**(B2 非 B3 作主端点,因 B3 多数类不达 floor;B3 作 confirmatory/secondary)。
- **A.4 lift 阈值 + 显著性** `[阈值临时]`:center-narrow 须在主端点上比最强基线高 **≥ 1.0 AP** `[临时,随 pilot 方差冻结]`,
  **且** Δ(center-narrow−最强基线)的配对 scene 级 bootstrap 95% CI **不含 0**。点 lift 达标但 CI 含 0 = **FAIL**(欠功效)。
  **机制-局部性(FROZEN)**:center-narrow 优势须**局限于远 bin 且体现 crop/refocalize/late-concat 无法复现的跨相机分配行为** ——
  操作化:检验交互 (Δ_far − Δ_near) 的配对 bootstrap CI 不含 0;若 lift 跨 bin 均匀 = 像素/算力效应,非机制级 → 机制 claim FAIL。
  **且**须先通过 §A.2b 全部 parity 消融(scale/aug/camera-count/calibration/center-crop)方可用"机制级"措辞。
- **A.5 overlap duplicate/FP 守护 + 近场不退化** `[守护 FROZEN;数值临时]`:**source-wide∩center-narrow 共享前向 FOV 区** duplicate/FP rate ≤ 硬上限 `[临时]`
  (并作预登记诊断图 —— "overlap duplicate/FP 失败模式"高辨识度角度);近场不退化用**一致口径**(因 per-bin NDS 被禁):
  常见近/中类(car/truck/bus/pedestrian)**B0/B1 per-class AP 对最强近场基线的退化 ≤ 非劣性 margin** `[临时]`
  (用**非劣性检验**,非仅"无统计显著退化"—— 后者会在低功效下放行真实损害),**且整体 headline NDS 退化 ≤ 0.5**(headline NDS 为数据集级,合规);
  额外报 {pedestrian, bicycle, motorcycle} B0/B1 per-class(防被 car 主导聚合掩盖)。
- **A.6 freeze ordering(元规则)** `[FROZEN]`:bin 边界、floor、反事实臂集 + **A.2b parity 消融集** + 最强基线选择规则
  **+ comparator 匹配口径数值**、单一主端点、lift 阈值 + 显著性 + 机制-局部性检验、overlap 上限 + 近场守护 + overlap masks、
  失败模式诊断清单 —— **全部在评估任一 Pilot-A 模型之前注册并记 freeze hash**;结果后不得增改任何 bin/mask/基线/端点/消融(要改 = 开 R2)。
- **A.7 中心比较 vs Far3D/Sparse4D** `[FROZEN]`:在同 B2/B3、同算力、记录调参预算下,以 **Sparse4Dv3(R1 nuScenes 可跑;Far3D 顺延 R2)**
  作 query 长距中心比较。PASS 仅许 claim "center-narrow **合成角分辨率分配**贡献了同算力 query 长距建模之外的远场 AP",非"center-narrow 打败 Far3D"。
  **禁用"焦距几何 / focal-length geometry"措辞**(合成裁切重采无真实光学几何),直至真实标定异构 rig 实验(R2+)。
  若 query 模型在 source-wide 前向上已在 CI 内追平 center-narrow 的 B2 → 该角分辨率 novelty **不成立**(→ A1 降为鲁棒性/分析,非退守 B1)。
- **A.8 阴性规则** `[FROZEN]`:Pilot-A 阴性(lift<阈值,或 CI 含 0,或非机制级,或破守护)→ A1 降为"异构 rig 鲁棒性/分析"小贡献,
  venue 按 §7b 降级,**不抢发弱 headline**(PI 签字 checklist)。

## 附录 B —— Pilot-D 数据有效性审计协议(只读,不训练)

- **B.1 ZOD 审计** `[FROZEN]`:**step 0 = SDK 可得性 + CC BY-SA 4.0 再分发合法性**(不可得 → Pilot-D 阻塞,作结转 blocker)。
  **条件式 3D 覆盖拆分**:ZOD 3D 框仅 LiDAR-visible,许多 sign/light 仅 2D —— 审计 SDK 量化 **2D-only / with-3D / 3D 覆盖率
  按 range bin**(至 245m);冻结 per-(class×bin) **最低 3D 覆盖率** `[临时]`,以下为"不可用监督源"。**几何精度抽检**:LiDAR-visible 3D
  作 reference-grade,但查 range/elevation 漂移、156 类标签一致性(是否需 taxonomy 合并)、陈旧/重复要素;每类抽 ≥200 `[临时]` 视+数抽检。
- **B.2 aiMotive 审计** `[方法 FROZEN;floor 临时]`:**精度未验且无 LiDAR**(2D+GNSS 自动派生,~0.2–0.3m 未独立佐证)→ 抽检前视为可疑。
  **gold 必须独立接地(FROZEN,关键修正)**:单视角人工重标/2D 重投影**不构成独立 gold**(只是把同一不确定几何换包装)。
  合格 gold 仅限:(a) **勘测/HD-map 资产位置**作参照,或 (b) **跨帧多视三角化**(用标定 ego pose / GNSS-INS 轨迹,对**静止**要素三角定位)。
  **两者皆不可得 → aiMotive 退出 3D 监督 claim**(仅作 weak/2D 先验,不进 D 的 3D 监督)。
  **gold 子集抽检**:**采样 floor ≥ 500 帧/bin** `[临时]` + 稀有要素类**加 per-class floor**;验收 = per-bin/per-class **3D 位置误差**
  (中位+90 分位)、朝向误差、要素存在 precision/recall;冻结**每 bin 最大可接受中位 3D 误差** `[临时,近严远松]` + **最低 presence-recall** `[临时]`。
  仅清过 floor 的格可作监督源;远 bin 不过 → D 用 aiMotive 的长距部分**不被许可**。同时定 oracle(高置信格)vs predicted(噪声格),
  供 Pilot-D 模型门 "oracle 与 predicted 分别立论"。
  **静止/动态分离(FROZEN)**:多视三角化 gold 仅支持**静止交通要素**(灯/标志/牌)的 3D claim;**动态目标**的 3D 监督须独立 depth/LiDAR/radar,
  否则**排除**。D 本身即针对静止交通要素 state,天然契合 —— 但审计须显式声明 gold 有效域 = 静止要素,不得外溢到动态目标监督。
- **B.3 Pilot-D 数据 gate 裁定** `[FROZEN]`:**PASS** = ≥1 源(ZOD/aiMotive)在足够 (class×bin) 格清过覆盖+精度 floor
  且(若选 ZOD)SDK 可得 → 进 Pilot-D 模型门;**BLOCK** = ZOD-SDK 不可得且 aiMotive gold 不过 → 报 null/infeasibility,结转标签获取阻塞,**不训练 D**。
  - **claim 范围绑定(FROZEN,防"窄切片证宽方向")**:PASS 时 D 的可立论范围**仅限通过审计的 (class×bin) 覆盖**;
    未审计/未达 floor 的类别或距离段**不得**被 D 的结论泛化覆盖,论文须显式声明 D 的有效域 = 审计域。

---

> **本轮两点须 PI/captain 在 freeze 前定**(A2 提出):① 所有 `[临时]` floor 须对实际 §1.2 EDA 计数确认/上调
> (尤其 bicycle/motorcycle 远 bin 极可能预声明不可报告);② **ZOD-SDK 可得性核查在 Pilot-D 关键路径上,本轮内指派**。
> **选型残留(C1 须知)**:本轮 `oss-tool-vetter` 为 CC-only + 对上游 repo 实时核验(未重跑全 3-way);
> Far3D-无-nuScenes-config 与 R50 数修正为 repo 实证,置信高,但 C1 应独立复核。
