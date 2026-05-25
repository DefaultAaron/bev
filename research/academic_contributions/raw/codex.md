# Codex research stream (gpt-5.5, --effort high) — verbatim

> Independent stream for the 3-way protocol. Returned 2026-05-25. Verbatim — integration + conflict-flagging happens in `synthesis.md`, not here.

## Findings

1. Best publishable bet: heterogeneous multi-camera-model + LiDAR fusion, not generic long-range BEV. The project's real differentiator is the overlapping SG8S wide H120 + SG8S tele H60 front pair plus mixed side/rear cameras. Most camera-BEV work is still benchmark-shaped around fixed rigs such as nuScenes: 6 synchronized cameras, fixed camera IDs, fixed intrinsics/extrinsics, and short urban ranges. LSS says it supports arbitrary camera rigs by unprojecting per-camera frustums, so mixed FOV does not mathematically break the view transform. But practical BEV detectors learn camera-ID, resolution, depth-bin, and object-scale priors from one rig. A tele camera looking into the same front sector as a wide camera creates unresolved issues: duplicate hypotheses, inconsistent feature scale, nonuniform depth uncertainty, and range-dependent trust arbitration. That is a real paper gap.

2. Long-range BEV is live, but already no longer empty. Far3D directly targets 150 m AV2 camera-only detection and reports AV2 val 0.244 mAP / 0.181 CDS, versus StreamPETR 0.203 / 0.146 in its repo table. Its core tricks are 2D-prior 3D adaptive queries, perspective-aware aggregation, and range-modulated denoising. LRS4Fusion then pushes sparse camera-LiDAR fusion to 250 m and reports +26.6% mAP and -30.5% Chamfer Distance versus baselines. TruckDrive 2026 raises the bar further with 3D detection to 400 m and mixed-focal cameras. Contrarian verdict: "we do long-range BEV" alone is unlikely to clear CVPR/ICCV/ECCV unless paired with a new dataset or a clearly new compute/deployment mechanism.

3. The compute problem is severe and favors sparse/range-adaptive methods. A dense BEV grid scales with area: a nuScenes-like 100 m x 100 m grid at 0.5 m is 40k cells; LRS4Fusion's long-range ROI example, about 350 m x 200 m at the same resolution, is 280k cells before height/channels/temporal frames. That is roughly 7x BEV area before model width. On Orin, NVIDIA's CUDA-BEVFusion reports 18 FPS FP16 and 25 FPS FP16+INT8 for ResNet50 BEVFusion-Base on nuScenes-scale settings, while a BEVDet TensorRT implementation reports about 29 ms FP16 and 21 ms INT8 on AGX Orin. These are deployment-positive baselines, but they do not prove 150-250 m dense BEV is viable. BEVFormer-style attention is much less deployment-friendly: a TensorRT BEVFormer repo still reports BEVFormer-base around 1.8 FPS on RTX 3090 with high memory.

4. Long-range feasible niche on 4090 + Orin: range-adaptive sparse fusion, not leaderboard chasing. A realistic contribution is: near-field dense BEV, far-field sparse object/ray/query representation, tele-camera-biased front ROI, and uncertainty-aware fusion calibrated by LiDAR. Evaluate on AV2 0-50 / 50-100 / 100-150 m bands, ZOD up to 245 m for front-view long-range, MAN TruckScenes beyond 230 m, and optionally TruckDrive/AevaScenes if accessible. This could land at ICRA/IROS/RA-L; CVPR/ECCV requires stronger novelty or a public benchmark.

5. Heterogeneous-camera BEV is understudied but starting to move. Closest prior signals: CoIn3D targets configuration-invariant multi-camera 3D detection; MIC-BEV targets variable heterogeneous infrastructure cameras; BEVSegFormer explicitly says arbitrary camera rigs but for BEV segmentation; MonoCInIS studies camera-independent monocular 3D. None squarely answers ego-vehicle, overlapping wide+tele, mixed focal/resolution camera-BEV detection with LiDAR GT. That makes the project's rig unusually valuable.

6. Tractable hetero-rig paper contribution: "FOV/resolution/range-aware BEV fusion for overlapping multi-focal cameras." Concrete mechanism: per-camera frustum pooling or query sampling with camera intrinsics, pixel footprint, projected object size, range uncertainty, and LiDAR-teacher confidence as inputs; overlap-aware front-sector association so wide and tele features compete or complement instead of being blindly averaged; camera dropout and calibration-noise training; TensorRT-compatible modules. Experiments: synthetic heterogeneity on nuScenes/AV2 by cropping/downsampling/re-focalizing cameras, then real 5-camera rig with LiDAR-derived labels. Report NDS/mAP plus front-long-range AP, overlap duplicate rate, calibration-noise sensitivity, per-camera ablation, Orin FPS/memory. This is the most credible ICRA/IROS/RA-L paper path, and possibly CVPR/ECCV if the dataset/benchmark is released.

7. Calibration robustness is necessary but not enough by itself. Robust fusion benchmarks, MultiCorrupt, UncertainBEV, AsyncBEV, BEVFusion robustness, and UniBEV-style missing-modality work already crowd the "robust fusion" space. A plain random extrinsic-noise augmentation paper is incremental. A stronger version is measured real-rig calibration uncertainty: show how mixed focal length and overlapping FOV amplify rotation error at distance; propagate calibration covariance into BEV pooling/query weights; evaluate on real recalibration snapshots and synthetic perturbations.

8. Deployment-accuracy gap is a strong engineering paper, weaker top-CV unless tied to a new idea. BEVPoolv2 and CUDA-BEVFusion show that BEV deployment is publishable when the bottleneck is made explicit. The open niche is not "export to TensorRT"; it is quantization-aware view transform/fusion for heterogeneous cameras, where INT8/FP16 errors interact with depth distributions, camera-specific scaling, and BEV pooling indices. A paper with reproducible PyTorch -> ONNX -> TensorRT -> Orin numbers, accuracy deltas, memory, and failure cases is very useful for ICRA/IROS/RA-L.

9. Ranked project directions by publishability x feasibility:
Heterogeneous multi-camera-model BEV fusion: highest. Unique asset, feasible with 4090, real rig, LiDAR GT. Target ICRA/IROS/RA-L; top CV possible with public benchmark.
Deployment-aware hetero BEV / quantized view transform: high feasibility, medium-high publishability. Target ICRA/IROS/RA-L.
Long-range sparse tele+wide BEV fusion: medium-high publishability, medium feasibility. Needs AV2/ZOD/MAN/TruckDrive and careful non-leaderboard scope.
Calibration/asynchrony/dropout robustness on real heterogeneous rig: medium publishability, high feasibility if measured real errors are used.
LiDAR-auto-labeled camera BEV adaptation: medium. Practical and feasible, but crowded unless tied to hetero rig and low-label transfer.
Real-rig occupancy: lower near-term feasibility. Occ3D/FB-OCC make occupancy fashionable, but dense occupancy GT is expensive; without strong labels this risks becoming a weak nuScenes-only reproduction.

10. Bottom-line venue strategy: do not pitch "a better BEV detector." Pitch "camera-BEV detection under nonuniform, overlapping, mixed-focal automotive camera rigs, with LiDAR-supervised fusion and edge-deployable constraints." That is specific, undercovered, and aligned with the project's actual hardware.

## Sources

Far3D — Jiang et al., 2023/2024, AAAI (https://github.com/megvii-research/Far3D)
LRS4Fusion / Self-Supervised Sparse Sensor Fusion for Long Range Perception — Palladin et al., 2025 (https://arxiv.org/abs/2508.13995)
Argoverse 2 — Wilson et al., 2023, NeurIPS D&B (https://arxiv.org/abs/2301.00493); 3D det user guide (https://argoverse.github.io/user-guide/tasks/3d_object_detection.html)
An Empirical Analysis of Range for 3D Object Detection — Peri et al., 2023 (https://arxiv.org/abs/2308.04054)
MAN TruckScenes — Fent et al., 2024, NeurIPS D&B (https://arxiv.org/abs/2407.07462)
Zenseact Open Dataset (ZOD) — Alibeigi et al., 2023, ICCV (https://arxiv.org/abs/2305.02008); annotations (https://zod.zenseact.com/annotations/)
TruckDrive: Long-Range Autonomous Highway Driving Dataset — Ghilotti et al., 2026 (https://arxiv.org/abs/2603.02413) [future-dated ID — verify]
AevaScenes — Aeva (https://scenes.aeva.com/dataset/)
Lift, Splat, Shoot — Philion & Fidler, 2020, ECCV (https://github.com/nv-tlabs/lift-splat-shoot)
BEVDepth — Li et al., 2022 (https://arxiv.org/abs/2206.10092)
BEVFormer — Li et al., 2022, ECCV (https://arxiv.org/abs/2203.17270)
StreamPETR — Wang et al., 2023, ICCV (https://arxiv.org/abs/2303.11926)
BEVFusion (robust) — Liang et al., 2022, NeurIPS (https://github.com/ADLab-AutoDrive/BEVFusion)
BEVFusion (unified) — Liu et al., 2022/2023, ICRA (https://github.com/mit-han-lab/bevfusion)
CUDA-BEVFusion — NVIDIA-AI-IOT (https://github.com/NVIDIA-AI-IOT/Lidar_AI_Solution/tree/master/CUDA-BEVFusion)
bevdet-tensorrt-cpp — LCH1238 (https://github.com/LCH1238/bevdet-tensorrt-cpp)
BEVFormer_tensorrt — Turing Motors/DerryHub (https://github.com/turingmotors/BEVFormer_tensorrt)
BEVPoolv2 — Huang & Huang, 2022 (https://arxiv.org/abs/2211.17111)
CoIn3D: Revisiting Configuration-Invariant Multi-Camera 3D Object Detection — 2026 (https://arxiv.org/abs/2603.05042) [future-dated ID — verify]
MIC-BEV — Zhang et al., 2025 (https://arxiv.org/abs/2510.24688)
BEVSegFormer: BEV Semantic Segmentation From Arbitrary Camera Rigs — Peng et al., 2022 (https://arxiv.org/abs/2203.04050)
MonoCInIS: Camera Independent Monocular 3D Object Detection — Heylen et al., 2021, ICCVW
Benchmarking the Robustness of LiDAR-Camera Fusion for 3D Object Detection — Yu et al., 2023, CVPRW
MultiCorrupt — 2024 (https://arxiv.org/abs/2402.11677)
AsyncBEV: Cross-modal Flow Alignment in Asynchronous 3D Object Detection — 2026 (https://arxiv.org/abs/2601.12994) [future-dated ID — verify]
Occ3D — Tian et al., 2023, NeurIPS D&B
FB-OCC — Li et al./NVIDIA, 2023, CVPRW (https://arxiv.org/abs/2307.01492)

## Open questions / contested points

Whether TruckDrive and AevaScenes will become broadly usable academic benchmarks or remain less accessible than nuScenes/AV2/ZOD. Their ranges are exactly relevant, but accessibility and adoption determine citation value.

Whether "heterogeneous cameras" is enough for a top CV venue without releasing data. A private real-rig result can support ICRA/IROS/RA-L, but CVPR/ICCV/ECCV likely needs either public data, a strong synthetic cross-rig benchmark, or a method that transfers cleanly across public datasets.

Whether LSS-style "arbitrary camera rigs" already covers the hetero-rig claim. The careful position is: the geometry supports arbitrary intrinsics/extrinsics, but learned BEV detection under mixed focal length, mixed resolution, overlapping FOV, and deployment constraints is not solved.

Whether long-range should be camera-only, LiDAR-only, or fusion. Far3D shows camera-only sparse queries can compete on AV2; LRS4Fusion argues sparse camera-LiDAR temporal fusion is the practical long-range path; range-analysis papers argue LiDAR voxelization itself should change with distance.

Whether Orin deployment should be a paper contribution or an engineering appendix. It becomes publishable only if the deployment constraint changes the model design or exposes a reproducible accuracy-latency tradeoff that prior papers ignore.
