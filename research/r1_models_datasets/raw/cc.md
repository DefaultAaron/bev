# CC research stream — valuable models & datasets for the BEV project

Main-session (Claude) independent stream. Web-grounded May 2026. Numbers are nuScenes unless stated; "val" vs "test" called out. Licenses flagged for the E3 hard gate — treat any "Apache/MIT" here as *claim pending E3 live-verify*, not decided.

## Findings — camera-only BEV detection (R1 candidates)

**LSS / depth-lift family (BEV-grid, fusion-native):**
- **BEVDet / BEVDet4D / BEVDet4D-Depth** — Apache-2.0 (HuangJunJie2017/BEVDet). The deployment anchor: first-party **BEVPoolv2** kernel (arXiv 2211.17111) built explicitly for TensorRT. BEVDet4D-R50-Depth-CBGS ≈ **52.3 NDS val**, 16.4 FPS PyTorch; community TRT C++ ports (LCH1238/bevdet-tensorrt-cpp, autowarefoundation/bevdet_vendor) report **FP16 ~27–29 ms on AGX Orin** (real-time). This is the strongest training+deploy evidence of the whole set and the natural camera branch of a BEVFusion endgame.
- **BEVDepth** — MIT. Explicit LiDAR depth supervision; its paper voxel-pooling is not cleanly exportable — consume the depth-supervision *idea* via BEVDet4D-Depth rather than deploying BEVDepth itself.
- **BEVStereo / FB-BEV** — temporal-stereo / forward-backward LSS refinements; FB-BEV (NVIDIA) links to the FB-OCC occupancy line. Higher accuracy, heavier; secondary.

**Query-based family (sparse, low-VRAM, accuracy leaders):**
- **StreamPETR** — Apache-2.0 (exiawsh/StreamPETR). Object-centric temporal queries; **~67.6 NDS test** (V2-99), highest-accuracy / lowest-VRAM of the camera set, trains on 8×2080Ti — most 4090-friendly. Caveat: sparse-query output is **not a dense BEV grid**, so it complicates an LSS-based BEVFusion endgame (fusion-extensibility is medium, not native).
- **Sparse4D v1/v2/v3** — (linxuewu/Sparse4D, swc-17/Sparse4D-v2). v3 is a current SOTA: **mAP 0.682 / NDS 0.719 test** (EVA02 + future frames). End-to-end detection+tracking. License needs E3 check.
- **SparseBEV** (ICCV'23, MCG-NJU) — **67.5 NDS test / 55.8 NDS val**; 1600 queries → 62.7 NDS. Strong, sparse.
- **PETR / PETRv2 / DETR3D** — Apache-2.0 baselines / ablation references.
- **Far3D** — long-range sparse 3D (2D priors → sparse 3D queries); directly relevant to the truck/long-range angle wizoom anchors on. Worth a baseline slot for R2 highway domain.

**Dense BEV transformer:**
- **BEVFormer / BEVFormerv2** — Apache-2.0 (fundamentalvision/BEVFormer). Dense spatiotemporal BEV. **Base config is NOT 24GB-feasible**; tiny/small only on a 4090. Deploy needs **MSDeformAttn custom TRT plugins** (DerryHub/BEVFormer_tensorrt provides FP16/INT8 plugins, >4× speedup, but it's third-party glue, not first-party). Use as ceiling/stress reference, not the anchor.

**Recency note:** BEVNeXt (CVPR'24) revives dense BEV; RoPETR pushes StreamPETR-style to **70.86 NDS test** (ViT-L). These are accuracy ceilings, not 4090/Orin-friendly — context only.

## Findings — camera+LiDAR fusion (the Final endgame)

- **BEVFusion (MIT, mit-han-lab)** — ICRA'23, the reference. Unified BEV; both modalities → shared BEV grid. Built on MMDetection3D, has **CUDA-BEVFusion INT8 → ~25 FPS on Orin** (NVIDIA). This is the endgame target class and the reason an **LSS/BEV-grid camera branch (BEVDet-like) de-risks the path** more than a sparse-query branch.
- **BEVFusion (PKU/ADLab)** — NeurIPS'22, independent same-named work; robust-to-sensor-failure framing. mmdet3d ships a BEVFusion implementation.
- **TransFusion** — LiDAR-camera, TransFusion-L is the common LiDAR-only baseline.
- **CMT (Cross Modal Transformer)**, **DeepInteraction**, **SparseFusion**, **IS-Fusion**, **ObjectFusion** — fusion alternatives; CMT is query-based fusion (pairs conceptually with StreamPETR-style), the rest are BEV/instance fusion. Catalog for the fusion round; not R1.

## Findings — 3D occupancy (adjacent; wizoom anchors heavily here)

- **Occ3D-nuScenes** is the benchmark (6 cam + LiDAR + radar, dense voxel labels, mIoU/RayIoU).
- **FB-OCC** (NVIDIA) — won CVPR 2023 occupancy challenge, **54.19 mIoU**; forward-backward view transform, links to FB-BEV.
- **SurroundOcc, TPVFormer, OccFormer** — non-real-time dense occupancy.
- **FlashOcc** — efficiency-oriented (channel-to-height, avoids 3D conv) → more Orin-plausible.
- Relevance: occupancy is an R2+/Final *extension*, not an R1 detection deliverable, but choosing an LSS/BEV-grid backbone keeps the occupancy door open (FB-BEV↔FB-OCC share lineage). Worth noting in the plan's carry-forward, not scoping into R1.

## Findings — datasets

- **nuScenes** — **CC BY-NC-SA 4.0 (non-commercial)**; commercial license obtainable. 1000 scenes, 6 cam + 1 spinning LiDAR + 5 radar, 3D boxes + tracking + map. mmdet3d has first-class converter. **nuScenes-mini** (10 scenes) = the debug/smoke protocol. **nuImages** = 2D, useful for pretraining (the StreamPETR-fairness issue). *Non-commercial license is fine for R1 research/bake-off but is a flag for any productized real-rig use.*
- **Waymo Open Dataset** — custom **non-commercial** license; larger, 5 cam (front+sides, no full 360 like nuScenes), mid-range LiDAR. mmdet3d converter exists. License terms stricter than nuScenes.
- **Argoverse 2** — **CC BY-NC-SA 4.0 (non-commercial)**; 7 ring cams + 2 stereo + 2 LiDAR, long-range; sensor dataset + LiDAR dataset + map. Good geographic diversity.
- **KITTI / KITTI-360** — CC BY-NC-SA; small, front-camera-centric, legacy baseline only.
- **ONCE** (Huawei) — large unlabeled + small labeled; China-domain, relevant to the real-rig domain gap; license needs E3 verify (research-use terms). No tracking cuboids.
- **Lyft L5** — superseded by nuScenes-style tooling; low priority.
- **Occupancy datasets:** **Occ3D** (nuScenes/Waymo variants), **OpenOccupancy / nuScenes-Occupancy**, **SemanticKITTI** (LiDAR semantic seg / SSC). All inherit their base dataset's license (so Occ3D-nuScenes = non-commercial).

**Cross-cutting dataset reality:** every mainstream AV benchmark is **non-commercial**. For R1 (research bake-off) this is a non-issue; for the productized real-rig (R2+) the project's own 5-cam+LiDAR collection is the only commercially-clean path — reinforces that nuScenes is a *training/methodology* vehicle, not a deployable data source.

## Deployment reality (the axis papers hide)

- Camera BEV on Orin is **proven for LSS/BEVPool** (BEVDet ~27–29 ms FP16; CUDA-BEVFusion 25 FPS INT8).
- **MSDeformAttn (BEVFormer) and voxel-pooling (BEVDepth paper)** are the known export-pain ops — need custom plugins; treat any model depending on them as deployment-risk-flagged.
- A **pre-score deployment smoke test** (export the exact trained config to TRT on target JetPack, log latency/mem/unsupported-ops/accuracy-delta) is the only honest way to score the deploy axis — this is exactly C1's REVISE point #4 from the smoke test.

## Sources
- SparseBEV — Liu et al., ICCV 2023 (github.com/MCG-NJU/SparseBEV; arXiv 2308.09244)
- StreamPETR — Wang et al., ICCV 2023 (github.com/exiawsh/StreamPETR; arXiv 2303.11926)
- Sparse4D v3 — Lin et al., 2023 (arXiv 2311.11722; github.com/linxuewu/Sparse4D)
- BEVNeXt — Li et al., CVPR 2024 (openaccess.thecvf.com)
- RoPETR — 2025 (arXiv 2504.12643)
- BEVPoolv2 — Huang & Huang, 2022 (arXiv 2211.17111)
- BEVDet TRT on Orin — github.com/LCH1238/bevdet-tensorrt-cpp; github.com/autowarefoundation/bevdet_vendor
- BEVFormer TRT (INT8 + custom plugins) — github.com/DerryHub/BEVFormer_tensorrt
- BEVFusion (MIT) — Liu et al., ICRA 2023 (github.com/mit-han-lab/bevfusion; arXiv 2205.13542); CUDA-BEVFusion INT8 Orin
- BEVFusion (PKU) — Liang et al., NeurIPS 2022 (proceedings.neurips.cc 2022)
- FB-OCC — Li et al., 2023, CVPR'23 occupancy challenge winner (arXiv 2307.01492)
- Occ3D — Tian et al., 2023 (arXiv 2304.14365)
- nuScenes — Caesar et al., CVPR 2020 (nuscenes.org; CC BY-NC-SA 4.0)
- Argoverse 2 — Wilson et al., NeurIPS 2021 D&B (arXiv 2301.00493; CC BY-NC-SA 4.0)
- Waymo Open Dataset — waymo.com/open (custom non-commercial)

## Open questions / contested points
1. **Licenses are claims until E3 verifies** — esp. Sparse4D, SparseBEV, ONCE, FB-OCC weights. Hard gate is permissive-license-required; do not adopt on my say-so.
2. **Sparse-query vs BEV-grid for the fusion endgame** — StreamPETR/Sparse4D win R1 accuracy but their sparse output is not BEVFusion-native. Real tension: optimize R1 leaderboard (sparse) vs de-risk the Final fusion (LSS grid). The plan must state which axis dominates.
3. **Fair comparison** — pretraining (nuImages/COCO/DD3D depth-pretrain), image res, temporal frame count, CBGS, TTA differ across repos' headline numbers. Must normalize or the bake-off is meaningless (C1 REVISE #2).
4. **"Reproduces?"** — repo-issue reality vs paper tables, esp. Sparse4Dv3 (EVA02 backbone is not 4090-trainable) and BEVFormer-base (not 24GB).
5. **How far does R1 go toward occupancy/long-range?** wizoom leans on occupancy (FB-OCC) + long-range (Far3D, LRS4Fusion). Decide whether R1 stays pure detection or reserves a Far3D/occupancy probe slot for R2 framing.
