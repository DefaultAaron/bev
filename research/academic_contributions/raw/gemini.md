# Gemini research stream (gemini-3.1-pro-preview) — verbatim

> Independent stream for the 3-way protocol. Returned 2026-05-25. Verbatim — integration + conflict-flagging happens in `synthesis.md`, not here.

## Findings

**Q1 — Far-view / long-range BEV:**
Long-range 3D detection (≥150m) is still a live and high-impact area, actively driven by Argoverse 2 (150m scope) and the recent MAN TruckScenes dataset (annotations >230m). However, dense BEV architectures (e.g., BEVDepth, BEVFusion) face an $O(N^2)$ or $O(N^3)$ memory blow-up. Expanding a standard 0.2m voxel grid from nuScenes' 50m to 150m increases the spatial grid size dramatically, strictly exceeding the 24GB VRAM of a single RTX 4090 during training. Consequently, the SOTA has shifted to sparse, query-based architectures. Far3D (AAAI 2024), built upon StreamPETR, uses perspective-aware sparse queries to achieve 31.6 mAP and 23.9 CDS on Argoverse 2, and 63.5 mAP / 68.7 NDS on nuScenes. While camera-only long-range is getting crowded, *efficient long-range camera-LiDAR fusion* remains an open niche. Many official repos lack robust, multi-modal fusion modules that don't exhaust memory. **Verdict:** Publishable, but borderline feasible on a single 4090 unless you strictly adopt a sparse query-based architecture; dense BEV grid fusion is computationally dead on arrival for 150m+ on 24GB VRAM.

**Q2 — Heterogeneous multi-camera-model + LiDAR fusion:**
This is an acutely understudied and highly tractable gap perfectly suited to your project assets. Current BEV literature overwhelmingly overfits to the nuScenes paradigm of homogeneous camera rigs. Standard LSS (Lift-Splat-Shoot) and deformable attention layers apply uniform depth binning and spatial query sampling across all frustums. On a mixed rig with overlapping wide (H120) and telephoto (H60) cameras, depth uncertainty profiles diverge massively: telephoto provides high-confidence long-range depth, while wide-angle dominates near-field context. Naive BEV pooling degrades when mixing these focal lengths natively (often forcing destructive downsampling or cropping to uniformize the inputs). Developing a "Focal-aware BEV Fusion" or "Heterogeneous Frustum Pooling" module that dynamically scales depth-binning resolution and query density based on intrinsic focal lengths is uniquely enabled by your hardware. **Verdict:** Highly publishable (CVPR/CoRL tier) and perfectly feasible on a 4090 + Orin, as it represents a smarter architectural routing of existing tensors rather than an increase in memory footprint.

**Q3 — Broader open research gaps (Ranked by Publishability × Feasibility):**
1. **Deployment-accuracy gap (Quantization/PTQ-robust BEV):** Extreme publishability, ultimate feasibility. BEV architectures—especially transformer-based models and LSS-splatting grids—suffer massive performance cliffs (often 5-10% NDS drops) under TensorRT INT8 Post-Training Quantization (PTQ) due to severe activation outliers in view-transformer layers. Solving this via Quantization-Aware Training (QAT) tailored for heterogeneous multi-sensor fusion directly fulfills the Orin deployment mandate while yielding a top-tier systems/ML paper.
2. **Heterogeneous-sensor architecture:** As detailed in Q2, solving the mixed-focal / mixed-FOV overlap problem breaks the homogeneous-sensor assumption limiting current academic benchmarks.
3. **Calibration-error robust fusion:** Given your extrinsics are pending and likely noisy, learning to tolerate translation/rotation noise during camera-LiDAR fusion is highly practical. However, this is becoming crowded by recent robustness benchmarks (nuScenes-C, RoboBEV), making it harder to clear a top venue without a highly novel cross-modal attention mechanism.

## Sources

Far3D: Expanding the Horizon for Surround-View 3D Object Detection — Megvii, 2024 (AAAI / GitHub: Megvii-BaseDetection/Far3D)
MAN TruckScenes: A multimodal dataset for autonomous trucking in diverse conditions — TUM/MAN, 2024 (NeurIPS / aws-open-data)
StreamPETR: Exploring Object-Centric Temporal Modeling for Efficient Multi-View 3D Object Detection — Wang et al., 2023 (ICCV / GitHub: exiawsh/StreamPETR)
BEVFusion: Multi-Task Multi-Sensor Fusion with Unified Bird's-Eye View Representation — Liu et al., MIT, 2023 (ICRA / GitHub: mit-han-lab/bevfusion)
RoboBEV: Towards Robust Sensor Fusion in Bird's Eye View Representation — Xie et al., 2023 (CVPR / GitHub: ADLab-AutoDrive/RoboBEV)

## Open questions / contested points

*   **Sparse vs. Dense at the Edge:** While sparse query architectures (Far3D, StreamPETR) report excellent theoretical MACs/FLOPs, their actual deployment latency on Jetson AGX Orin is heavily contested. Papers claim real-time speed, but repo issues consistently highlight that TensorRT highly optimizes dense CNNs (BEVFusion) while the sparse gather/scatter operations and multi-head attention in query-based transformers often suffer from severe memory-bandwidth bottlenecks on embedded edge GPUs.
*   **The PTQ Performance Cliff:** Papers routinely report FP32/FP16 numbers, but community discussions across major repositories (mmdetection3d, BEVDet) reveal severe struggles replicating those numbers when quantizing to INT8 for actual Orin deployment.
*   **Overlapping FOV Utility:** Whether physically overlapping wide/telephoto cameras strictly require complex early feature-level fusion, or if late-fusion / NMS of independent object frustums is sufficient, remains empirically unresolved outside of proprietary industry stacks (like Waymo or Tesla). Academics lack the rigs to definitively test this.
