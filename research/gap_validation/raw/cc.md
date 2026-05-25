# CC validation stream — falsifying the determined gaps

Main-session (Claude) independent stream, **falsification-biased** (try to break each gap). Web-grounded May 2026. Verdicts: CONFIRMED-OPEN / PARTIALLY-CLOSED / ALREADY-DONE.

## ⚠️ Headline: G1/G5 are PARTIALLY-CLOSED — a real recent threat surfaced

**CoIn3D (arXiv 2603.05042, Xi'an Jiaotong/HKUST(GZ)/Amazon) is real and directly contests the "heterogeneous camera" framing.** It is *"Configuration-Invariant Multi-Camera 3D Object Detection"*: generalizes MC3D across **different intrinsics, extrinsics, and array layouts** via **Spatial-aware Feature Modulation (explicitly integrating focal length, ground depth, ground gradient, Plücker coords)** + **Camera-aware Data Augmentation (training-free dynamic novel-view synthesis)**; evaluated on nuScenes/Waymo/Lyft under BEVDepth/BEVFormer/PETR. Companion: **"Perspective Debiasing" (arXiv 2310.11346)** for generalizable MC3D; **"Multi-Camera Calibration-Free BEV" (2210.17252)**.

**Implication:** "we handle heterogeneous / mixed-focal / arbitrary-config cameras" is **NO LONGER a clean novel headline** — CoIn3D owns focal-length-aware, config-invariant MC3D. The project must **re-sharpen** the differentiation:
- CoIn3D = **cross-configuration GENERALIZATION/transfer** (train on source rig, generalize to unseen target rig). It does NOT exploit an **overlapping wide+tele pair *within one rig simultaneously* for complementary near-context + far-detection**.
- Our defensible residual: **intra-rig overlapping wide+tele complementarity → emergent long-range**, **LiDAR-supervised**, **+ 3D traffic-element context**. NOT "generic heterogeneity."
- Verdict G1/G5: **PARTIALLY-CLOSED.** The pure "heterogeneous camera BEV" gap is closing fast; survive only by the overlap+tele-long-range+LiDAR-context specificity.

## Per-claim verdicts

**G1 (ego overlapping wide+tele BEV 3D detection):** PARTIALLY-CLOSED. No paper found doing *overlapping wide+tele within one rig*, but CoIn3D/Perspective-Debiasing cover focal-aware/config-invariant MC3D. Standard multi-cam BEV (RetentiveBEV/LST-BEV/BEV-CAM3D, 2025) is homogeneous-rig. → narrow the claim to overlap-exploitation + long-range.

**G2/G3 (traffic semantics → measurably improve BEV 3D OBJECT detection):** PARTIALLY-OPEN (thin margin). "Context improves 3D detection" already exists via **SOGDet (semantic-occupancy-guided multi-view 3D detection, arXiv 2308.13794)** and **Foundation-Model-Guided BEV Maps for detection/tracking (arXiv 2510.10287, 2025)**. I did NOT find traffic-light/sign-**state**-as-detection-prior improving NDS/mAP. → the *traffic-element-specific* detection-gain is open, but must beat/differentiate from occupancy- and map-guided context (else "incremental over SOGDet"). Reinforces codex's "P3 conditional, prove distinct gain."

**G4 (long-range: camera-only crowded, open niche = camera-LiDAR long-range fusion + range-adaptive):** NOT re-checked this round (prior rounds: Far3D/LRS4Fusion). Deferred to codex/gemini streams.

**G5 (heterogeneous-camera-model BEV understudied):** PARTIALLY-CLOSED (see CoIn3D above). The "homogeneous-rig assumption" is now being actively attacked by the config-generalization line.

**C1 (neural re-sim renders novel intrinsics/poses; tele = super-resolution-prior limitation):** CONFIRMED capability — NeuRAD/UniSim/3DGS render novel views; **CoIn3D itself uses "training-free dynamic novel-view image synthesis" for camera augmentation** (so novel-view-synth-for-config-change is already an accepted tool — partially anticipates our P0 synthesis idea, both validating feasibility AND reducing its novelty as a standalone method). Limitation (extrapolation/super-res) consistent with prior rounds; needs the held-out validation we specified.

**C2 (aiMotive auto-3D TL/sign to 200m):** prior-confirmed (2409.12620); not re-run this round.

**D1 (ZOD):** CONFIRMED + better than assumed. 9-DOF 3D boxes (center xyz + dims lwh + orientation quaternion) **to 245 m**; **446k traffic-sign instances across 156 classes**; **CC BY-SA 4.0 — explicitly the ONLY AD dataset under permissive CC BY-SA, allowing commercial AND non-commercial use.** Nuance to still audit: 9-DOF boxes are for objects "present in the point cloud" — so 3D-ness requires LiDAR visibility; whether *traffic lights specifically* (vs signs) get 9-DOF 3D, and whether all 156 sign classes are 3D vs some image-level, needs precise SDK audit (codex's D1 concern partly stands).

**D3 (derivative-benchmark release precedent):** CONFIRMED — OpenLane-V2 is CC BY-NC-SA 4.0 (code Apache); Occ3D/nuScenes-Occupancy are released NC derivatives. Releasing a derivative annotation layer is accepted practice.

**D4 (future-dated IDs):** CoIn3D (2603.05042) = **REAL and encroaching** (see headline). Others (TruckDrive 2603.02413, AsyncBEV 2601.12994, mixed-pinhole/fisheye 2603.27818) not individually re-verified this round — flagged for codex/gemini; the mixed-pinhole/fisheye benchmark is ANOTHER heterogeneous-camera-BEV entrant to check.

## Sources
- CoIn3D: Revisiting Configuration-Invariant Multi-Camera 3D Object Detection — Kuang et al., 2026 (arXiv 2603.05042)
- Towards Generalizable Multi-Camera 3D Object Detection via Perspective Debiasing — 2023 (arXiv 2310.11346)
- Multi-Camera Calibration Free BEV Representation for 3D Object Detection — 2022 (arXiv 2210.17252)
- SOGDet: Semantic-Occupancy Guided Multi-view 3D Object Detection — 2023 (arXiv 2308.13794)
- Bridging Perspectives: Foundation Model Guided BEV Maps for 3D Detection and Tracking — 2025 (arXiv 2510.10287)
- Zenseact Open Dataset (ZOD) — Alibeigi et al., ICCV 2023 (arXiv 2305.02008; zod.zenseact.com/annotations; CC BY-SA 4.0)
- OpenLane-V2 — NeurIPS D&B 2023 (CC BY-NC-SA 4.0)

## Open questions / contested points
1. **G1/G5 differentiation is now load-bearing** — CoIn3D forces the project off "heterogeneous cameras" as a headline onto "intra-rig overlapping wide+tele → emergent long-range + LiDAR-supervised + 3D context." Need codex/gemini to confirm no paper does the *overlapping-pair-for-long-range* specific thing.
2. **G3 margin vs SOGDet / map-guided detection** — is traffic-element context a strong enough distinct signal, or incremental over occupancy/map context? This is the P3 existential question.
3. **Our P0 benchmark's novel-view synthesis** is partially anticipated by CoIn3D's CDA — the benchmark must be the contribution (released data + protocol), not the synthesis technique.
4. **ZOD sign/light 3D granularity** — precise SDK audit still needed (which classes/instances are 9-DOF 3D vs 2D).
