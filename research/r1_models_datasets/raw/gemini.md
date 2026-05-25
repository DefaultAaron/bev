# Gemini research stream (gemini-3.1-pro-preview) — verbatim

> Independent stream for the 3-way protocol. Returned 2026-05-25. Verbatim — integration + conflict-flagging happens in `synthesis.md`, not here.

## Findings

**Model Evaluation (Camera-Only R1 & Fusion Endgame)**
*   **LSS / Depth-lift (BEVDet / BEVDepth):** The most mature for Orin deployment due to BEVPoolv2 TensorRT optimization. BEVDepth (ResNet-50, 256x704) yields ~47.0% NDS / ~35.0% mAP on nuScenes Val. Highly 24GB VRAM-friendly (batch size 8 fits). Both are MIT-licensed and heavily supported in mmdet3d. Directly extensible to the BEVFusion endgame.
*   **Query-based Camera (StreamPETR, Sparse4D v3):** SOTA efficiency. StreamPETR (ResNet-50) achieves 54.6% NDS / 44.9% mAP on nuScenes Val at ~31.7 FPS (RTX 3090), while Sparse4D v3 (ResNet-50) hits 56.3% NDS / 46.4% mAP. Both fit on 24GB GPUs (batch size 1-2 per GPU). Both use Apache 2.0. However, fusing sparse queries with dense LiDAR in the R2+ endgame introduces severe architectural friction compared to LSS.
*   **Dense BEV Transformer (BEVFormer):** BEVFormer-tiny fits 24GB VRAM but underperforms LSS models at that scale. Base/v2 require >24GB. Crucially, the MSDeformAttn operation requires custom TensorRT plugins that are historically brittle on Jetson Orin. Apache 2.0 license.
*   **Temporal / Long-horizon (SOLOFusion):** Uses long/short-term history to boost NDS but requires high VRAM to store feature buffers. StreamPETR's query-propagation is significantly more VRAM-friendly for 24GB constraints.
*   **Camera+LiDAR Fusion (BEVFusion):** MIT BEVFusion (MIT license) achieves 71.4% NDS / 68.5% mAP (nuScenes Test). It explicitly supports TensorRT on Orin via its optimized LSS kernel. The PKU/ADLab implementation (mmdet3d native) is also strong but historically tangled with GPL-infected submodules—MIT's version passes the permissive gate flawlessly.
*   **3D Occupancy (SurroundOcc, FlashOcc):** SurroundOcc (MIT license) hits 20.3 mIoU (nuScenes SSC) but relies on heavy 3D convolutions that bottleneck Orin. FlashOcc (Apache 2.0) bypasses 3D convs entirely by using a 2D BEV channel-to-height multiplexer, making it the only currently viable occupancy architecture for Orin RT inference.
*   **Long-range (Far3D, LRS4Fusion):** Far3D extends query-based detection to 150m+ (highly relevant for high-speed front tele-cameras). Code is available, but Orin TensorRT deployment is entirely unproven and lacks mmdet3d maturity.

**Dataset Evaluation (nuScenes, R2+, Real-Rig Alignment)**
*   **nuScenes (R1 baseline):** 6 cameras (360°), 1 LiDAR (32-beam). 1000 20s scenes. License: CC BY-NC-SA 4.0 (Non-commercial). Fully integrated into mmdet3d. Does not match the Mingtai 5-camera heterogeneous FOV (2 front, 1 rear, 2 side), but is the standard proving ground.
*   **Waymo Open Dataset (WOD):** 5 cameras, 5 LiDARs. Front-heavy FOV aligns better with Mingtai's rig. Massive scale. License: Strictly non-commercial. Supported by mmdet3d, but the `tfrecord` conversion pipeline is extremely heavy.
*   **Argoverse 2 (AV2):** 7 cameras, 2 LiDARs. High-speed, long-range highway bias. CC BY-NC-SA 4.0. Supported in mmdet3d.
*   **Occ3D (nuScenes/Waymo):** Adds dense voxel ground truth to standard datasets. Supported by mmdet3d occupancy branches. Essential if 3D occupancy becomes an R2+ requirement.
*   **ONCE:** 1M scenes collected in China (highway/urban). 7 cameras, 1 LiDAR. Best geographical match for a Chinese operational domain. Non-commercial license. mmdet3d support requires custom dataset wrappers.
*   **KITTI / SemanticKITTI:** Outdated single-camera forward-facing paradigm. Not useful for multi-camera BEV baselining.

## Sources
*   "StreamPETR: Exploring Object-Centric Temporal Modeling for Efficient Multi-View 3D Object Detection" — Wang et al., 2023 (ICCV, GitHub: exiawsh/StreamPETR).
*   "Sparse4D v3: Advancing End-to-End 3D Detection and Tracking" — Lin et al., 2023 (GitHub: HorizonRobotics/Sparse4D).
*   "BEVFusion: Multi-Task Multi-Sensor Fusion with Unified Bird's-Eye View Representation" — Liu et al., 2022 (ICRA, MIT, GitHub: mit-han-lab/bevfusion).
*   "BEVDepth: Acquisition of Reliable Depth for Multi-view 3D Object Detection" — Li et al., 2022 (AAAI, GitHub: Megvii-BaseDetection/BEVDepth).
*   "SurroundOcc: Multi-Camera 3D Occupancy Prediction for Autonomous Driving" — Wei et al., 2023 (ICCV, GitHub: weiyithu/SurroundOcc).
*   "FlashOCC: Fast and Memory-Efficient Occupancy Prediction via Channel-to-Height Multiplexing" — Yu et al., 2023 (GitHub: Megvii-BaseDetection/FlashOCC).
*   "Occ3D: A Large-Scale 3D Occupancy Prediction Benchmark for Autonomous Driving" — Tian et al., 2023 (GitHub: Tsinghua-MARS-Lab/Occ3D).

## Open questions / contested points
*   **Query vs. Dense for LiDAR Fusion:** StreamPETR and Sparse4D are SOTA for camera-only memory and latency, but integrating sparse 3D queries with dense LiDAR point clouds efficiently on TensorRT is heavily contested. MIT BEVFusion proves dense LSS grids fuse easily with LiDAR, strongly favoring BEVDet/BEVDepth as the R1 foundation if the Final goal (fusion) is non-negotiable.
*   **TensorRT Plugin Stability vs. Performance:** Papers often report latency (e.g., BEVFormer) based on theoretical FLOPs or PyTorch profiling. Official repos and issue trackers repeatedly demonstrate that MSDeformAttn plugins frequently break across TRT versions on Orin, contradicting paper-claimed deployment readiness. BEVPoolv2 (BEVDepth/BEVFusion) is the only consensus-stable Orin plugin.
*   **Occupancy Feasibility on Edge Devices:** While FlashOcc claims to solve the 3D convolution VRAM/latency bottleneck for occupancy, community reproductions note that replacing 3D convs with 2D channel-reshaping sacrifices fine vertical detail in long-tail cases (e.g., hanging branches, thin poles). Its true mIoU fidelity in a production environment vs. an academic benchmark remains debated.
