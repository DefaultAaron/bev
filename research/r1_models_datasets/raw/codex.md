# Codex research stream (gpt-5.5, --effort high) — verbatim

> Independent stream for the 3-way protocol. Returned 2026-05-25. Verbatim — integration + conflict-flagging happens in `synthesis.md`, not here.

## Findings

R1 camera-only: BEVDet/BEVDet4D/BEVDepth remains the best deployable anchor, not the accuracy ceiling. BEVDet code is Apache-2.0 and BEVPoolv2 has a real TensorRT-oriented path; BEVPoolv2 reports BEVDet4D-R50-Depth-CBGS at 52.3 NDS on nuScenes val and 16.4 FPS in PyTorch, while the BEVDepth paper reports 60.9 NDS on nuScenes test for its stronger multi-frame setup (Huang/Huang, 2022, arXiv, "BEVPoolv2"; Li et al., 2022, arXiv, "BEVDepth"). A pragmatic 4090 setup should start with R50, 256x704; 512x1408/R101/V2-99 variants are benchmark configurations, not friendly single-24GB baselines.

BEVDet4D and BEVDepth extend naturally toward BEVFusion-class fusion because the camera stream already produces dense BEV tensors. The cost is depth/lift-specific kernel work: vanilla ONNX/TensorRT will not handle BEV pooling well without custom CUDA/plugin support. This is still preferable to inventing kernels from scratch because Autoware has a TensorRT BEVDet node and NVIDIA/MIT have BEVFusion deployment precedent.

BEVStereo and FB-BEV/FB-OCC are useful scientifically but weaker adoption candidates. BEVStereo depends on stereo/temporal depth assumptions that conflict with a strict anti-stereo real-rig rule. FB-BEV reports 62.4 NDS on nuScenes test and FB-OCC reports 54.19 mIoU for occupancy, but the official NVlabs repo is under NVIDIA Source Code License-NC, so it fails a hard permissive-license gate for product adoption.

Query-based camera models are the accuracy hedge, but not the easiest fusion endpoint. PETR/PETRv2 official repo is Apache-2.0, built on DETR3D/mmdet3d-era stacks; PETR reported 50.4 NDS / 44.1 mAP, PETRv2 reported 58.2 NDS / 49.0 mAP and stronger variants around 59.2 NDS / 51.2 mAP. StreamPETR is Apache-2.0 and reports R50-428q val 54.6 NDS / 44.9 mAP, 31.7 PyTorch FPS, 26 h training, while StreamPETR-Large reports 67.6 NDS / 62.0 mAP on nuScenes. Treat StreamPETR as a high-value R1 comparator, but not the shortest path to dense LiDAR fusion.

Far3D is the important long-range camera-only candidate: official Megvii repo reports 63.5 mAP / 68.7 NDS on nuScenes camera-only and 31.6 mAP / 23.9 CDS on Argoverse 2 long-range. It is relevant to trucks/highway more than city-only BEV bake-offs, but its deployment story is not as mature as BEVDet/BEVFusion.

SparseBEV and Sparse4D are the strongest sparse-query families. SparseBEV reports 67.5 NDS on nuScenes test; Sparse4Dv3 reports 46.9 mAP / 56.1 NDS with R50 and 71.9 NDS for its best test model. Sparse4D has a major deployment signal because NVIDIA TAO/VSS now documents Sparse4D deployment to DeepStream/TensorRT, so it is a contrarian candidate for Orin if the project can accept a sparse-query final architecture. HorizonRobotics Sparse4D is MIT; older linxuewu Sparse4D license should still be verified before adoption.

BEVFormer is a stress reference, not a deployment-first baseline. Official BEVFormer reports 56.9 NDS camera-only, and MMDetection3D supports BEVFormer-family projects indirectly, but BEVFormer's spatial cross-attention/MSDeformAttn path requires custom TensorRT work. The official repo lists an R50 BEVFormerV2-t1-base config at 42.6 NDS / 35.1 mAP with 23,952 MB memory, already right on the edge of a 24GB card. TuringMotors' BEVFormer TensorRT repo proves it can be done, but that is engineering work, not a free export path.

SOLOFusion and VideoBEV are good temporal references, but weak first deployments. SOLOFusion reports 61.9 NDS / 54.0 mAP on nuScenes test and is valuable for long temporal context, yet the official training/deployment path is less attractive than BEVDet/StreamPETR/Sparse4D for a 4090+Orin workflow.

Final fused detector: BEVFusion has the best OSS-first engineering signal. MIT-HAN-Lab BEVFusion is Apache-2.0, integrated into MMDetection3D, and NVIDIA CUDA-BEVFusion reports FP16+INT8 67.66 mAP / 70.81 NDS at 25 FPS on Jetson Orin. This is the strongest evidence that a camera+LiDAR BEV detector can survive TensorRT/Orin constraints. ADLab/PKU BEVFusion is also Apache-2.0 and mmdet3d-family, but check dependency age because many fusion repos pin old mmdet/mmcv/CUDA stacks.

TransFusion, DeepInteraction, CMT, SparseFusion, IS-Fusion, and ObjectFusion are valuable fusion comparators but not equal deployment candidates. TransFusion is mature and mmdet3d-adjacent; CMT reports 74.1 NDS single-model on nuScenes and is fast/robust on paper; SparseFusion reports 72.0 mAP / 73.8 NDS test and reduced training memory from 45GB to 29GB, still above a single 24GB card. IS-Fusion reports 73.0 mAP / 75.2 NDS, or 76.5 / 77.4 with TTA/ensemble; that is leaderboard-grade, not a clean Orin baseline. These are R2+/final research references after BEVFusion, not R1 anchors.

3D occupancy is adjacent, not a replacement for R1 detection. TPVFormer is in MMDetection3D projects; OccFormer is mmdetection3d-based; SurroundOcc, PanoOcc, FB-OCC, FlashOcc all matter for dense scene understanding. FlashOcc is the deployment-oriented one because its repo explicitly includes MMDeploy/TensorRT testing. FB-OCC is strong but NC-licensed via NVlabs. Occupancy grids are memory-heavy; on Orin they should be evaluated after a detector baseline is stable, or as a small-grid auxiliary head.

Long-range/truck: LRS4Fusion is the correct 2025 paper to cite, but not adopt yet. It targets 250 m sparse camera-LiDAR fusion for trucking/highway perception and reports 26.6% mAP improvement plus 30.5% Chamfer Distance reduction versus baselines, but the official repo currently says code coming soon. Treat as a design signal for sparse long-range representation, not runnable OSS.

Dataset gate: nuScenes is ideal for R1 comparability but not commercial training without Motional licensing. It has 6 cameras, 1 LiDAR, 5 radar, GPS/IMU, 1,000 scenes, 23 annotated object classes at 2 Hz, 3D boxes/tracking/maps/lidarseg/panoptic expansions, and MMDetection3D ready converters. License is CC BY-NC-SA 4.0 plus terms; commercial use requires a separate license. nuScenes-mini is only smoke-test/dev; nuImages is useful for camera pretraining and is also under Motional non-commercial terms.

Waymo Open Dataset is strong for scale and LiDAR-camera generalization but also non-commercial. It has 2,030 perception segments, 5 cameras, LiDAR, 2D/3D boxes/tracks/segmentation-style tasks, and MMDetection3D supports Waymo conversion. Its license is explicitly non-commercial. It is useful for robustness research, not for production weights unless legal clearance exists.

Argoverse 2 is valuable for long-range and map-rich evaluation, especially because Far3D reports AV2 long-range results. AV2 Sensor has 1,000 scenarios, 4.2 h, 7 ring cameras plus 2 stereo cameras, two 32-beam LiDARs, 3D cuboids for 26 categories, HD maps, and pose. License is CC BY-NC-SA 4.0. MMDetection3D does not ship AV2 as a core ready dataset like nuScenes/Waymo/KITTI/Lyft; OpenPCDet has stronger current AV2/ONCE support.

KITTI/KITTI-360 are poor R1 BEV bake-off targets but useful for calibration sanity and monocular/LiDAR baselines. KITTI 3D has 7,481 train / 7,518 test samples and MMDetection3D native support. KITTI-360 has 320k images, 100k laser scans, 73.7 km, front stereo plus side fisheyes, 2D/3D semantic/instance labels, and CC BY-NC-SA restrictions. Neither matches a 360 multi-camera BEV detector as well as nuScenes.

ONCE is useful for self/semi-supervised pretraining and China-domain diversity: 1M LiDAR frames, 7M camera images, 144 driving hours, 7 cameras with 360 FOV, 15k annotated scenes, 5 classes. Its terms are CC BY-NC-SA 4.0 / non-commercial. OpenPCDet supports it; MMDetection3D core support is not the strongest path.

Lyft L5 is nuScenes-format and MMDetection3D supports it; it has 7 cameras and up to 3 LiDARs, but the dataset is aging and the official Level 5 program/site availability has been unstable. License is reported as CC BY-SA 4.0 in dataset mirrors, but adoption should verify original Kaggle/Level5 terms before relying on commercial use.

Occupancy datasets: Occ3D-nuScenes/Occ3D-Waymo provide generated occupancy labels from nuScenes/Waymo; Occ3D code/generated labels are MIT, but the user must still accept underlying nuScenes/Waymo terms, so commercial use is blocked by the base datasets. OpenOccupancy / nuScenes-Occupancy is CC BY-NC-SA 4.0. SemanticKITTI is based on KITTI odometry, 360 LiDAR semantic labels, CC BY-NC-SA 3.0, useful for LiDAR occupancy/segmentation only.

China / real-rig-relevant datasets: DAIR-V2X is important for Beijing vehicle-infrastructure camera+LiDAR and highway/intersection cases: 72,890 LiDAR frames and 72,890 images, 15 classes, calibration/timestamps, vehicle-side and infrastructure-side sensors. It is not a drop-in ego 5-camera rig match. PandaSet is unusually attractive commercially: 6 cameras, one 360 mechanical LiDAR plus one forward long-range LiDAR, 48k camera images, 3D boxes and segmentation, released with no-cost commercial / CC-BY-4.0 style terms. SUScape is relevant because it has 1x128-channel LiDAR and camera-LiDAR calibration emphasis; verify license and converter maturity. MAN TruckScenes is the most truck-relevant public dataset: 747 scenes, four cameras, six LiDARs, six radars, 360 4D radar, 3D boxes, nuScenes-like format; license/commercial terms need verification before product use.

Practical shortlist under a hard permissive-license model gate: R1 train/eval BEVDet4D-Depth R50 256x704, BEVDepth R50 256x704, StreamPETR R50, Sparse4D R50 if license/deployment branch is acceptable, and BEVFormer-tiny/small only as stress reference. R2+/final prototype BEVFusion first, then CMT/SparseFusion/IS-Fusion as paper baselines. Exclude FB-BEV/FB-OCC from adoption because of NC license; exclude leaderboard-only TTA/ensemble configurations from deployment scoring; treat all nuScenes/Waymo/AV2/ONCE-derived weights as non-commercial unless a separate dataset license is secured.

## Sources

BEVDet4D: Exploit Temporal Cues in Multi-camera 3D Object Detection — Huang & Huang, 2022 (https://arxiv.org/abs/2203.17054)
BEVPoolv2: A Cutting-edge Implementation of BEVDet Toward Deployment — Huang & Huang, 2022 (https://arxiv.org/abs/2211.17111)
BEVDepth: Acquisition of Reliable Depth for Multi-view 3D Object Detection — Li et al., 2022 (https://arxiv.org/abs/2206.10092)
BEVDepth official code — Megvii-BaseDetection, repo (https://github.com/Megvii-BaseDetection/BEVDepth)
BEVDet official code/license — HuangJunJie2017, repo (https://github.com/HuangJunJie2017/BEVDet)
PETR / PETRv2 official code — Megvii Research, repo (https://github.com/megvii-research/PETR)
PETRv2: A Unified Framework for 3D Perception from Multi-Camera Images — Liu et al., ICCV 2023 (https://arxiv.org/abs/2206.01256)
StreamPETR official code — exiawsh, repo (https://github.com/exiawsh/StreamPETR)
BEVFormer official code — FundamentalVision, repo (https://github.com/fundamentalvision/BEVFormer)
BEVFormer TensorRT — TuringMotors, repo (https://github.com/turingmotors/BEVFormer_tensorrt)
Far3D official code — Megvii Research, repo (https://github.com/megvii-research/Far3D)
SparseBEV — Liu et al., ICCV 2023 (https://arxiv.org/abs/2308.09244)
Sparse4D v3 — Lin et al., 2023 (https://arxiv.org/abs/2311.11722)
Sparse4D official code — Horizon Robotics, repo (https://github.com/HorizonRobotics/Sparse4D)
SOLOFusion official code — Divadi, repo (https://github.com/Divadi/SOLOFusion)
BEVFusion — Liu et al., ICRA 2023 / MIT-HAN-Lab repo (https://github.com/mit-han-lab/bevfusion)
CUDA-BEVFusion — NVIDIA-AI-IOT (https://github.com/NVIDIA-AI-IOT/Lidar_AI_Solution/tree/master/CUDA-BEVFusion)
BEVFusion (robust) — ADLab-AutoDrive (https://github.com/ADLab-AutoDrive/BEVFusion)
TransFusion — Bai et al., CVPR 2022
DeepInteraction — Fudan-ZVG (https://github.com/fudan-zvg/DeepInteraction)
CMT — Yan et al., ICCV 2023 (https://github.com/junjie18/CMT)
SparseFusion — Xie et al., ICCV 2023 (https://github.com/yichen928/SparseFusion)
IS-Fusion — Yin et al., CVPR 2024 (https://arxiv.org/abs/2403.15241)
ObjectFusion — Cai et al., ICCV 2023
FB-BEV / FB-OCC official code and license — NVlabs (https://github.com/NVlabs/FB-BEV)
FB-BEV — Li et al., 2023 (https://arxiv.org/abs/2308.02236)
FB-OCC — Li et al., 2023 (https://arxiv.org/abs/2307.01492)
TPVFormer — wzzheng (https://github.com/wzzheng/TPVFormer)
OccFormer — zhangyp15 (https://github.com/zhangyp15/OccFormer)
FlashOcc — Yzichen (https://github.com/Yzichen/FlashOCC)
PanoOcc — Robertwyq (https://github.com/Robertwyq/PanoOcc)
Occ3D — Tian et al., NeurIPS D&B 2023 (https://github.com/Tsinghua-MARS-Lab/Occ3D)
OpenOccupancy / OccNet — OpenDriveLab (https://github.com/OpenDriveLab/OccNet)
LRS4Fusion — Palladin et al., ICCV 2025 (https://github.com/princeton-computational-imaging/LRS4Fusion)
MMDetection3D model zoo — OpenMMLab (https://mmdetection3d.readthedocs.io/en/stable/model_zoo.html)
nuScenes — Motional/nuTonomy (https://www.nuscenes.org/nuscenes ; /terms-of-use)
Waymo Open Dataset — Waymo (https://waymo.com/open/about/ ; /terms)
Argoverse 2 — Argo AI (https://www.argoverse.org/av2.html)
KITTI-360 — Autonomous Vision Group (https://www.cvlibs.net/datasets/kitti-360/)
ONCE — Mao et al., NeurIPS D&B 2021 (https://once-for-auto-driving.github.io/terms_of_use.html)
Lyft L5 — MMDetection3D docs
SemanticKITTI — Behley et al., ICCV 2019 (https://semantic-kitti.org/)
DAIR-V2X — AIR Tsinghua (https://air.tsinghua.edu.cn/DAIR-V2X/english/index.html)
PandaSet — Xiao et al., 2021 (https://arxiv.org/abs/2112.12610)
SUScape — SUSTech/Tongji/Sydney (https://suscape.net/)
MAN TruckScenes — MAN Truck & Bus, NeurIPS D&B 2024 (https://arxiv.org/abs/2407.07462)

## Open questions / contested points

Reported nuScenes numbers are often not comparable: external data, nuImages pretraining, CBGS, future frames, TTA, ensembles, image resolution, and backbone size can move NDS/mAP materially. R1 decision rules should score only reproducible official configs with explicit external-data flags.

Licenses need per-repo SPDX verification before vendoring. Several repos inherit OpenMMLab Apache files but include borrowed ops, pretrained backbones, or NC datasets/checkpoints. Code license permissive does not make nuScenes/Waymo-trained weights commercially usable.

TensorRT feasibility is moving. BEVFusion and BEVDet have concrete CUDA/TensorRT paths; Sparse4D has NVIDIA TAO/VSS support; BEVFormer has third-party TensorRT but custom MSDeformAttn burden. StreamPETR/Far3D/SparseBEV may be exportable with engineering, but official Orin-grade evidence is weaker.

mmdetection3d-family support is fragmented by version. Core MMDetection3D supports nuScenes, Waymo, KITTI, Lyft, BEVFusion, DETR3D, PETR, TPVFormer, but many SOTA repos pin old mmdet/mmcv/CUDA and are not cleanly portable to current PyTorch/JetPack stacks.

Dataset commercial use is the biggest strategic blocker. nuScenes, Waymo, Argoverse 2, ONCE, KITTI-360, OpenOccupancy, and SemanticKITTI are non-commercial or NC-derived. PandaSet and Zenseact Open Dataset look more permissive, but they are not direct nuScenes substitutes for R1 leaderboard comparability.

The heterogeneous 5-camera rig breaks assumptions in many camera-only papers. nuScenes has 6 uniform surround cameras; the real rig has overlapping front wide/tele, rear, and side cameras. Query-based methods may adapt more naturally to missing/uneven views, while LSS/depth-lift models may need careful camera masking, FOV weighting, and BEV coverage validation.

Truck/highway long-range remains under-served. LRS4Fusion and MAN TruckScenes are the right direction, but LRS4Fusion code is not yet available and MAN TruckScenes license/deployment tooling needs verification. Dense BEV grids scale poorly to 250 m; sparse representations are likely necessary for final highway perception.
