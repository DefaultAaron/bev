# Gemini extension-gap stream (gemini-3.1-pro-preview) — verbatim

> Build-on-baselines + validate each. Returned 2026-05-25. Verbatim — integration in `synthesis.md`. Note: more optimistic than CC on E (tele-specific NVS) and B (range-adaptive handoff).

## Findings

**A. CoIn3D (CVPR 2026)**
*   **Limitation:** Solves cross-configuration generalization via Spatial-aware Feature Modulation (focal, depth, Plücker coordinates) and Novel View Synthesis (NVS) augmentation. However, it assumes perfect test-time calibration and treats multi-camera setups as independent views rather than exploiting intra-rig wide+tele semantic handoff.
*   **Extension:** Intra-rig heterogeneous wide+tele semantic handoff (near-wide/far-tele) explicitly designed without stereo triangulation (adhering to anti-stereo constraints).
*   **Alignment:** Real heterogeneous rig (wide-H120 + tele-H60).
*   **Validation:** PARTIALLY-CLOSED. MIC-BEV addresses focal-aware aggregation for roadside infrastructure, but vehicle-centric BEV with overlapping mixed-focal fields remains open.
*   **Credibility & Feasibility:** Top-tier publishable; feasible on open data by synthetic cropping/resampling of high-res datasets (e.g., Argoverse 2) to simulate a wide+tele rig.

**B. TruckDrive (2026)**
*   **Limitation:** Exposes a severe drop in baseline detection performance (31-99% degradation beyond 150m) but does not propose a multi-modal architectural fix for the sparse-LiDAR regime at range.
*   **Extension:** Range-adaptive Camera-LiDAR handoff detector, dynamically up-weighting tele-camera visual features in regions (>150m) where LiDAR point density falls below a critical threshold.
*   **Alignment:** Long-range matters & real rig (LiDAR + cameras).
*   **Validation:** CONFIRMED-OPEN. Most fusion architectures (e.g., BEVFusion) apply static fusion weights across the BEV grid, failing to adaptively hand off trust to cameras at extreme ranges.
*   **Credibility & Feasibility:** Highly publishable (ICCV/ECCV). Feasible via multi-dataset merging or utilizing TruckDrive/Argoverse 2.

**C. Mixed Pinhole+Fisheye BEV (ICRA 2026)**
*   **Limitation:** Focuses on standardizing distortion models and intrinsics across different lens types, but does not explore detection range complementarity.
*   **Extension:** Calibration-uncertainty robust fusion for mixed-focal rigs.
*   **Alignment:** Real heterogeneous rig.
*   **Validation:** ALREADY-DONE. The intrinsic/extrinsic domain gap is heavily saturated by CoIn3D and recent robust-BEV works.

**D. BEVMap (WACV 2024) / SOGDet**
*   **Limitation:** Proves that static map and occupancy context improves BEVDet object detection (NDS +0.018, 0.377 -> 0.395 on nuScenes), but entirely ignores dynamic traffic rules and states.
*   **Extension:** Dynamic traffic-element STATE context improving dynamic object detection (e.g., using a red light state + 3D position to constrain the velocity predictions and recall of crossing vehicles).
*   **Alignment:** 3D traffic-element (light/sign) context.
*   **Validation:** CONFIRMED-OPEN. While OpenLane-V2 links topology, using dynamic semantic state as an active spatial prior to improve the detection metrics of *other* objects is a highly distinct, unexplored feedback loop.
*   **Credibility & Feasibility:** High-risk, high-reward (CVPR). Feasible by joining aiMotive labels with nuScenes/ZOD.

**E. NeuRAD / Street Gaussians / SplatAD (2024-2025)**
*   **Limitation:** State-of-the-art for interpolation (SplatAD achieves real-time rendering), but extrapolation degrades severely into "floater" artifacts (3DGS) or geometric distortion (NeuRAD).
*   **Extension:** Sensor-realistic wide+tele NVS extrapolation benchmark with a strict held-out real-camera fidelity protocol (specifically measuring tele-extrapolation fidelity for far, small objects).
*   **Alignment:** Open-data benchmark buildable (neural re-sim).
*   **Validation:** CONFIRMED-OPEN. Current 2026 extrapolation fixes (e.g., HUGSIM, Geo-EVS) focus on lateral lane shifts and wide-baseline 360° rigs (like GigaTraj), neglecting the specific fidelity of narrow-FOV telephoto extrapolation.
*   **Credibility & Feasibility:** High publishability as a benchmark paper. Feasible using existing NVS frameworks.

**F. aiMotive auto-3D-traffic-element labels (2024)**
*   **Limitation:** Demonstrates automated annotation up to 200m using RGB+GNSS, but stops at dataset creation.
*   **Extension:** Lift into a BEV-grounded detection-time context.
*   **Alignment:** 3D traffic-element context.
*   **Validation:** PARTIALLY-CLOSED. Topologically associating signs to lanes is largely solved, but using it as a direct BEV detection prior (as proposed in D) is open.

**Ranked CONFIRMED-OPEN Extensions:**
1. **Dynamic traffic-element state context improving 3D detection (Extension D):** Highest publishability, leverages unique aiMotive/ZOD asset combinations, deeply aligned with the project's contextual goals.
2. **Range-adaptive Camera-LiDAR handoff >150m (Extension B):** Very strong alignment with long-range + heterogeneous rig, directly addresses a quantified failure mode in recent literature.
3. **Sensor-realistic wide+tele NVS extrapolation benchmark (Extension E):** Excellent alternative track, highly feasible with open data, capitalizes on the current limitations of 3DGS/NeuRAD.

## Sources
CoIn3D — Kwong et al., 2026 (CVPR, arXiv:2603.05042)
TruckDrive — (arXiv:2603.02413, 2026)
MIC-BEV: Multi-Camera Infrastructure-Based 3D Object Detection — (arXiv 2510.24688, 2024/2025)
BEVMap — WACV 2024
SplatAD — 2025
NeuRAD — 2024
HUGSIM / Geo-EVS: Extrapolation in Neural View Synthesis — 2026
Accurate Automatic 3D Annotation of Traffic Lights and Signs — Kunsági-Máté et al. / aiMotive, 2024 (arXiv:2409.12620)
RoScenes: A Large-scale Roadside 3D Object Detection Dataset — 2024

## Open questions / contested points
*   **Extrapolation limits in NVS:** There is a contested boundary on whether 3D Gaussian Splatting can ever robustly handle unobserved telephoto extrapolation without hallucinating geometry, compared to NeRF-based feature grids like NeuRAD.
*   **Late vs. Early Fusion for Long-Range:** The literature disagrees on the optimal stage for range-adaptive handoff. TruckDrive baselines imply early feature-level fusion fails at range, but it remains an open question whether a late-fusion gating mechanism or dynamic spatial weighting (like an expanded SFM) is the superior architectural choice.
*   **Utility of Static vs. Dynamic Context:** BEVMap establishes that static context (lanes/drivable area) improves detection (NDS +0.018), but the degree to which *dynamic* state (a red light) provides actionable gradient signal to a standard 3D bounding box loss is unproven and highly risky. It may require novel loss formulations linking object velocity to traffic state.
