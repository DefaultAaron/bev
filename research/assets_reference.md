# 资产清单 — 从六轮研究提取的有价值 模型/数据集/工具

> 跨六轮研究(`r1_models_datasets` / `academic_contributions` / `contextual_bev_integration` / `dataset_backup_plan` / `gap_validation` / `extension_gaps`)整合的可用资产目录。
> **角色标注**:`R1-base`=R1 检测 baseline;`hetero-base`=异构/配置泛化 baseline(A1 必比);`ctx-base`=context baseline(D 必比);`LR-base`=长距 baseline(B 必比);`fuse`=融合;`occ`=占用;`nvs`=神经重模拟工具/benchmark;`label`=标注工具;`data`=数据集。
> license 现非门禁(research-stage);部署仅 test-when-feasible(BEVDet/BEVFusion 系 Orin 安全,BEVFormer 系有险)。

## 1. 模型 — 相机 BEV 检测(R1-base)

| 模型 | nuScenes | license | 部署 | 备注 |
|---|---|---|---|---|
| BEVDet4D-Depth | 52.3 NDS val | Apache-2.0 | **安全**(BEVPoolv2,Orin ~27-29ms FP16) | LSS,融合原生,R1 锚 |
| BEVDepth | ~47 NDS/35 mAP val(R50) | MIT | paper voxel-pool 导出难 | 深度监督参照 |
| StreamPETR | 54.6 NDS/44.9 mAP val;67.6 test(L) | Apache-2.0 | query,Orin 证据弱 | 低显存精度对照 |
| Sparse4D v3 | 56.1 NDS/46.9 mAP val;71.9 test | MIT(HorizonRobotics) | NVIDIA TAO/VSS TRT 路径 | contrarian |
| SparseBEV | 67.5 NDS test | 待核 | — | 稀疏 |
| PETR/PETRv2 | 58.2 NDS test(v2) | Apache-2.0 | — | baseline/消融 |
| Far3D | 68.7 NDS/63.5 mAP cam-only;AV2 150m | 待核(Megvii) | 不成熟 | **长距 query,LR-base** |
| BEVFormer/v2 | 56.9 NDS | Apache-2.0 | **有险**(MSDeformAttn 插件) | 天花板/压力;base 非 24GB |
| SOLOFusion | 61.9 NDS/54.0 mAP test | 待核 | 高显存 | 时序参照 |
| FB-BEV | 62.4 NDS test | NVIDIA NC(现可用) | — | forward-backward LSS |

## 2. 模型 — 异构/配置泛化(hetero-base,A1 必比)

| 模型 | venue | 角色 |
|---|---|---|
| **CoIn3D** | CVPR 2026 | config-invariant MC3D,focal-aware 调制;A1 的头号对照(它做跨配置泛化,非 intra-rig wide+tele 互补) |
| Perspective-Invariant 3D Det | ICCV 2025 | 视角不变检测 |
| Perspective Rendering (generalizable MC3D) | AAAI 2025 | 透视渲染泛化 |
| FishBEVOD / Mixed Pinhole+Fisheye BEV | ICRA 2026 | 混合相机型号(pinhole+fisheye,非 wide+tele) |
| Multi-Camera Calibration-Free BEV (CFT) | 2022 | 不依赖内外参 |
| PolarFormer / PolarBEVDet / F2BEV | — | 极坐标/fisheye BEV |

## 3. 模型 — 相机+LiDAR 融合(fuse)

| 模型 | nuScenes | 备注 |
|---|---|---|
| **BEVFusion (MIT)** | 70.81 NDS | Apache,**CUDA-BEVFusion 25 FPS Orin INT8**,融合终局锚 |
| BEVFusion (PKU/ADLab) | — | Apache,鲁棒融合 |
| CMT | 74.1 NDS 单模型 | query 融合 |
| SparseFusion | 73.8 NDS test | 训练显存 45→29GB;**长距版 LR-base** |
| IS-Fusion | 75.2 NDS | instance-scene,leaderboard 级 |
| TransFusion / DeepInteraction / ObjectFusion | — | 融合对照 |
| GraphBEV / UncertainBEV / VIMI | — | **标定噪声鲁棒融合**(A2 消融对照) |
| **LRS4Fusion** | +26.6% mAP,250m | **ICCV 2025,长距稀疏 camera-LiDAR,B1 头号对照**(代码状态待查) |
| SpotNet | — | image-centric LiDAR-anchored 长距(LR-base) |
| AsyncBEV | — | 异步 camera-LiDAR 融合(2026) |

## 4. 模型 — context / map / occupancy

| 模型 | venue | 角色 |
|---|---|---|
| **BEVMap** | WACV 2024 | **map context → 检测 NDS 0.377→0.395;D 的头号必比** |
| **SOGDet** | AAAI 2024 | **occupancy-guided 检测;D 必比** |
| GraphRelate3D | 2024 | **inter-object 关系图 → 检测;D 必比** |
| OpenLane-V2 + TopoNet/TopoMLP/TopoLogic/Topo2D/TopoMaskV2/T2SG | NeurIPS'23 + | 车道拓扑 + 交通要素(**2D**);ctx-base |
| MapTR / MapTRv2 | ICLR'23/IJCV'24 | 在线 HD-map(68.7 map mAP) |
| SMERF / P-MapNet / TopoSD / SEPT / MapEX | ICRA/RA-L/'24-25 | SD/HD-map 先验 conditioning |
| FlashOcc / SurroundOcc / FB-OCC / TPVFormer / OccFormer / PanoOcc | occ | **FlashOcc=Orin-RT 可行 occupancy**;FB-OCC 54.19 mIoU |

## 5. 工具 — NVS / 重模拟(nvs,E1 工具+对照)

| 工具/benchmark | venue | 角色 |
|---|---|---|
| NeuRAD | CVPR 2024 | camera+LiDAR 神经渲染,多数据集开箱 |
| UniSim | CVPR 2023 | 闭环传感器仿真 |
| Street Gaussians / OmniRe / S3Gaussian / DrivingGaussian | ECCV'24/ICLR'25 | 3DGS 街景重建(OmniRe ~34.6 PSNR) |
| **SplatAD** | CVPR 2025 | 原生 3DGS LiDAR,比 NeuRAD 快 10× |
| UniGaussian | 2024 | **多相机型号重建**(对口异构) |
| Geo-EVS / HUGSIM | 2026 | 外推视合成,跨异构车"共享相机空间"(E1 必比) |
| **WayveScenes101 / EUVS / XLD / Para-Lane** | '24-25 | NVS benchmark(held-out off-axis);E1 协议必比 |
| Uni3D / Uni3DETR / Detection Hub | CVPR/NeurIPS'23 | 多数据集 merge(Uni3D:朴素 merge 66/36→统一 74/42 AP3D) |

## 6. 数据集(data)

| 数据集 | 传感器 | 距离 | license | 3D 交通要素 | 角色 |
|---|---|---|---|---|---|
| **nuScenes**(+mini/nuImages) | 6 cam 360°+LiDAR+5radar | ~50m | CC BY-NC-SA | ✗(灯=地图元素) | R1 标准;mmdet3d 原生 |
| Waymo Open | 5 cam+5 LiDAR | — | non-commercial | 3D **标志**框(无灯) | 规模/泛化 |
| Argoverse 2 | 7 ring+2 stereo+2 LiDAR | 150m | CC BY-NC-SA | ✗(灯在 HD-map) | 长距;OpenLane-V2 基 |
| **ZOD (Zenseact)** | 1×120° 3848×2168 + 3 LiDAR | **245m** | **CC BY-SA 4.0(商用 OK)** | **9-DOF 条件式**(LiDAR 可见才 3D)、156 标志类/446k | **最干净 + 长距 3D 标志;D/E 关键** |
| **TruckDrive** | 11×8MP varying focal + 长距 LiDAR/radar | **400m** | 待查 | — | 长距,B1 关键(**可得性存疑**) |
| MAN TruckScenes | 4 cam/6 LiDAR/6 radar | 230m+ | 待核 | — | 卡车域长距 |
| ONCE | 7 cam+LiDAR | — | non-commercial | — | 中国域预训练 |
| PandaSet | 6 cam+2 LiDAR | — | **CC-BY(商用)** | — | 商用近替 |
| DAIR-V2X | 车路协同 cam+LiDAR | — | — | — | 中国 V2X |
| **OpenLane-V2** | (基于 AV2/nuScenes) | — | CC BY-NC-SA | **2D 要素**+lane 拓扑 | ctx 基准 |
| **aiMotive 3D TL/Sign** | RGB+GNSS/INS | **200m** | 待核(NC?) | **3D 灯/标志**(~320k 灯/550k 标志,0.2-0.3m,**精度待独立验**) | **D 的 3D 要素标签源** |
| DTLD/DriveU | 2MP cam | — | — | 23万 **2D** 灯 | lift-to-3D 原料 |
| Occ3D / OpenOccupancy / nuScenes-Occupancy | — | — | NC 继承 | — | occupancy 基准 |
| KITTI-360 / SemanticKITTI / Lyft L5 | — | — | NC | — | legacy/参照 |

## 7. 提取要点(用于计划)
- **R1 检测 bake-off 候选**:BEVDet4D-Depth(锚/部署安全)、BEVDepth、StreamPETR、Far3D(长距)、Sparse4D、BEVFormer-small(压力);融合终局 BEVFusion(MIT)。
- **数据主力**:nuScenes(R1 标准)+ **ZOD**(长距 3D 标志、商用干净)+ AV2(长距+OpenLane-V2)+ aiMotive(3D 要素标签)+ TruckDrive(若可得,400m);合成异构用 nuScenes/AV2 crop/refocalize + neural-resim。
- **必比 baseline(决定 novelty)**:A1→CoIn3D/FishBEVOD;B1→LRS4Fusion/SparseFusion;D→BEVMap/SOGDet/GraphRelate3D;E1→WayveScenes101/EUVS/Geo-EVS。
- **部署 tie-break**:BEVDet/BEVFusion 系优先(Orin 路径成熟)。
- 详见各轮 `synthesis.md`;贡献验证状态见 `extension_gaps/synthesis.md` + `paper_portfolio.md`。
