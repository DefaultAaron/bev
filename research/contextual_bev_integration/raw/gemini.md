# Gemini research stream (gemini-3.1-pro-preview) — verbatim

> Independent stream for the 3-way protocol. Returned 2026-05-25. Verbatim — integration + conflict-flagging happens in `synthesis.md`, not here. Feasibility framing relaxed (research-stage, not 4090/Orin-gated).

## Findings
- **Online HD-Map Construction:** MapTRv2 (ResNet-50) achieves 68.7 map mAP on the standard nuScenes validation set at 14.1 FPS. StreamMapNet prioritizes temporal stability and evaluates on a stricter geographically disjoint split to prevent spatial overfitting, reporting ~34.1 map mAP.
- **Map Priors for BEV:** MapEX (CVPR 2024) injects existing semantic map priors into the detection pipeline via "EX Queries" (non-learnable tokens), boosting MapTRv2 performance by 38% under noisy map conditions.
- **Lane Topology & Continuity:** LaneGAP (ECCV 2024) introduces "path-wise" modeling to output continuous lane graphs natively. This resolves the broken fragments common in pixel-wise (HDMapNet) and piece-wise (MapTR) methods.
- **Traffic Element Topology:** The CVPR 2023 OpenLane-V2 Topology Challenge winning model (MFV) achieved an overall OpenLane-V2 Score (OLS) of 0.55, with a 0.80 DET_t (traffic element detection) and a 0.33 TOP_lt (lane-traffic topology) using a decoupled late-fusion approach (YOLOv8 + PETRv2 + MLP).
- **Contribution Gap (Contextual BEV Fusion):** Current end-to-end models (e.g., UniAD, VAD) primarily treat traffic lights as global, non-spatial scalar conditions for the downstream *motion planner*. There is a genuine gap in spatially grounding traffic semantics directly into the BEV feature grid to improve *3D object detection* (e.g., utilizing a detected red light as a spatial prior to better detect stopped, occluded vehicles).
- **Synergy & Heterogeneous Rig:** Spatially grounding semantic context perfectly supports the project's heterogeneous rig thesis. The telephoto (H60) lens provides early, long-range detection of traffic lights and signs. Fusing these distant contextual semantics into the BEV space to condition long-range 3D detection forms a strong, unified thesis. This is highly publishable (e.g., CVPR/ICCV) as a combined architecture-and-dataset paper, since standard benchmarks like nuScenes lack the telephoto capabilities required to evaluate long-range semantic grounding.

## Sources
- MapTRv2: An End-to-End Framework for Online Vectorized HD Map Construction — Liao et al., 2023 (arXiv / GitHub)
- StreamMapNet: Streaming Mapping Network for Vectorized Online HD Map Construction — Yuan et al., 2024 (WACV 2024)
- Mind the map! Accounting for existing map information when estimating online HDMaps from sensors (MapEX) — CVPR 2024
- Lane Graph as Path: Continuity-preserving Path-wise Modeling for Online Lane Graph Construction (LaneGAP) — ECCV 2024
- MFV: 1st Place Solution for CVPR 2023 OpenLane Topology Challenge — CVPR 2023 Autonomous Driving Challenge Leaderboard
- OpenLane-V2: A Topology Reasoning Benchmark for Unified 3D HD Map Learning and Trajectory Prediction — Wang et al., 2023 (NeurIPS 2023)
- UniAD: Planning-oriented Autonomous Driving — Hu et al., 2023 (CVPR 2023)

## Open questions / contested points
- **Early Feature Fusion vs. Late Assignment:** It is highly contested whether early spatial fusion of traffic semantics into BEV grids yields better detection/topology metrics than the dominant, computationally cheaper late-fusion paradigm (detecting lanes and signs independently and associating them via MLP, as done in top OpenLane-V2 models).
- **Geographic Memorization vs. Generalization:** The massive gap between standard nuScenes map mAP (60%+) and geographically disjoint evaluation splits (~34%) indicates that many BEV map models heavily memorize intersection layouts, questioning how well they truly generalize semantic priors to novel roads.
- **Perception vs. Planning Benefits:** It remains an open question whether injecting traffic light state directly into the BEV perception grid genuinely improves core 3D object detection metrics (NDS/mAP) or if the performance gains from semantic priors are exclusively realized in downstream motion planning.
