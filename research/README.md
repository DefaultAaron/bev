# Research — integrated findings (R1 pre-planning)

Index + integration of the **six** three-way parallel research rounds (`codex-researcher` ∥ `gemini-researcher` ∥ main-session CC, per the project protocol) run 2026-05-25 to scope the BEV project's models, datasets, academic direction, dataset-backup plan, gap-validation, and extension-gap mining **before** R1 planning. Each round folder has verbatim `raw/{cc,gemini,codex}.md` streams + a Chinese `synthesis.md`. **This is research material, not a plan — no planning has started.**

**Entry points:** consolidated asset catalog = `assets_reference.md`; the **codex-AGREED validated paper portfolio (v2)** = `paper_portfolio.md`. Rounds 5–6 (gap_validation, extension_gaps) supersede the headline-novelty assumptions of rounds 1–4 — read the portfolio v2 for the current contribution set.

## Locked framing changes (user, 2026-05-25)

These updates reshape how the findings below should be read:
1. **Dual goal:** not only an engineering-deployable BEV model on Jetson AGX Orin, but **also a high-level academic paper.**
2. **License/commercial gate DROPPED** — research-stage only. Non-commercial datasets (nuScenes/Waymo/AV2/ONCE) and NC code (FB-BEV/FB-OCC) are all fair game; license is no longer an adoption blocker.
3. **Hardware-feasibility gate RELAXED for experiments** — research/experiments are **not** gated on 4090-trainability or Orin/TensorRT deployability (multi-GPU rental, heavy backbones, multi-task models all allowed). **Deployment is verified only at the very end, on the result models that pass.**
4. **Venue ambition = top-CV (CVPR/ICCV/ECCV)** → a **released real-rig benchmark** is effectively required (all streams agree top venues need public data or a strong synthetic cross-rig protocol).
5. **Thesis = unified first, split into multiple papers if each clears the bar.**

## The three rounds

1. **`r1_models_datasets/`** — the model + dataset landscape. R1 camera-only bake-off candidates, fusion endgame, occupancy adjacency, dataset sensor/label/converter matrix. (License framing now relaxed per change #2 — FB-BEV/FB-OCC are back in; dataset NC terms no longer disqualify.)
2. **`academic_contributions/`** — where the publishable contribution is. **3/3 consensus:** heterogeneous overlapping wide+tele + LiDAR-supervised BEV fusion with emergent long-range. Answered the user's Q1 (long-range: live but crowded alone) + Q2 (heterogeneous: the real gap).
3. **`contextual_bev_integration/`** — fusing traffic-light/sign/contextual semantics into BEV. All three streams in (codex was backfilled after its round-3 transport failure and **refined the conclusion**): "3D traffic elements" alone is **not novel** (ZOD has 9-DOF 3D to 245 m / 446k signs; aiMotive to 200 m) and OpenLane-V2 topology is **crowded** (TopoMaskV2 OLS ~49.9). The genuinely open gap is the **integration** — 3D traffic elements + lane-topology grounding + object-level BEV 3D detection + heterogeneous wide+tele fusion as one benchmarked task, **plus proving the semantics improve BEV 3D detection** (not just topology/planning). Codex argues **split the papers** (context-benchmark first, then fold into the detector paper) — a tension with the "unified-first" choice, to settle at planning.
4. **`dataset_backup_plan/`** — building the benchmark from OPEN data when the real rig is deferred/unpublishable. **3/3 consensus** (codex backend recovered): viable via **neural re-simulation (NeuRAD/3DGS/UniGaussian) for the wide+tele rig + ZOD/aiMotive-auto-labeled 3D traffic elements + Uni3D-style merge**, released as a **derivative annotation layer** (precedented by Occ3D/OpenLane-V2). Make-or-break = a **held-out real-camera validation protocol** (a rendered tele is a super-resolution prior, not a measurement).
5. **`gap_validation/`** — falsification of rounds 1–4's gaps. **Result: most headline novelty was eroded by 2026 papers** — G5 (heterogeneous cameras) CLOSED by CoIn3D (CVPR'26), G4 (long-range) eroded by TruckDrive (400m), G1 narrowly open only; **only G2/G3 (traffic-element context → detection gain) survived as robustly open (but high-risk)**. Also: ZOD 3D boxes are conditional (LiDAR-visible only), aiMotive accuracy unverified, NVS tele = super-res risk (EUVS-confirmed).
6. **`extension_gaps/`** — "accept the encroaching works as baselines, mine validated extensions on top." Produced the 4 validated survivors now in portfolio v2: **A1** (overlap-aware wide+tele detection, CONFIRMED-OPEN), **B1** (range-adaptive tele long-range handoff, PARTIALLY-OPEN vs LRS4Fusion), **D1/D2** (causal traffic-element-state context → detection, CONFIRMED-OPEN/high-risk), **E1** (wide+tele NVS benchmark w/ downstream-detection fidelity, narrow-open) — each with mandatory falsification ablations.

## The integrated thesis

The three rounds converge on **one coherent program**:

> **BEV 3D detection under a real heterogeneous, overlapping wide(H120)+tele(H60) + LiDAR rig, where the tele camera drives emergent long-range perception AND reads distant traffic-elements that are grounded as metric 3D context in the BEV space — LiDAR-supervised, with a released real-rig benchmark.**

Why it holds together:
- The **tele camera is the shared mechanism**: long-range object detection *and* distant traffic-light/sign reading.
- **LiDAR GT** supplies both 3D detection labels and the missing **3D traffic-element labels** (no public dataset has long-range 3D light/sign annotations — arXiv 2409.12620).
- The **heterogeneous rig** is the asset almost no one else has and the exact blind spot of nuScenes-shaped homogeneous-rig literature.
- A **released benchmark** satisfies the top-CV requirement and is a paper in its own right.

**Paper portfolio (unified-first, splittable):**
- **Flagship — CVPR/ICCV/ECCV:** heterogeneous wide+tele + LiDAR BEV; evaluated on 3D detection **and** long-range 3D traffic-element/context grounding; **+ released real-rig benchmark.**
- **Spin-off A — CVPR / NeurIPS D&B:** the long-range 3D traffic-element + context benchmark as a standalone dataset paper.
- **Spin-off B — ICRA/IROS/RA-L:** SD-map-prior / context-conditioned BEV detection; or the quantization-aware deployment study (FP16/INT8 cliff on Orin).

**Benchmark is now rig-independent (round 4):** the real rig is deferred and may be unpublishable (policy), but the benchmark can be built entirely from **open data** — neural re-simulation (NeuRAD/3DGS/UniGaussian) for the wide+tele rig + ZOD/aiMotive-auto-labeled 3D traffic elements + Uni3D-merge — released as a derivative annotation layer. This **removes the real rig from the paper's critical path** and arguably yields a stronger framing: *a methodology to synthesize heterogeneous-rig + long-range 3D-context benchmarks from public logs.* The flagship no longer blocks on calibration R0.6(b) or data collection; it blocks instead on neural-resim fidelity validation + auto-label audit + per-source license gating.

## R1 bake-off candidates (camera-only, nuScenes)

Compete to answer "which paradigm best handles a heterogeneous rig + long range," not just leaderboard NDS:
- **LSS / dense, fusion-native:** BEVDet4D-Depth R50 (BEVPoolv2 deploy path), BEVDepth R50 (depth ref).
- **Query / sparse, long-range-capable:** StreamPETR R50, **Far3D** (long-range, tele-relevant), Sparse4D R50 (HorizonRobotics).
- **Dense transformer, stress ref:** BEVFormer-tiny/small.
- **Fusion endgame:** MIT-HAN-Lab BEVFusion. **Occupancy (later):** FlashOcc.
- Note: with feasibility relaxed (#3), heavy/multi-task backbones (UniAD-class) are now admissible for *experiments*; Orin/FP16 is checked only on final models.

## Datasets (consolidated)

| Dataset | Role | Sensors | Long-range | Notes |
|---|---|---|---|---|
| **nuScenes** (+map, nuImages) | R1 standard + synthetic-hetero base | 6 cam 360° + LiDAR + 5 radar | ~50 m | mmdet3d first-class; homogeneous cams |
| **Argoverse 2** | long-range + map + synthetic-hetero | 7 ring + 2 stereo + 2 LiDAR | 150 m | OpenLane-V2 base; OpenPCDet support |
| **OpenLane-V2** | traffic-element + lane topology | (on AV2/nuScenes) | — | the contextual incumbent (OLS) |
| **MAN TruckScenes** | truck long-range | 4 cam + 6 LiDAR + 6 radar | 230 m+ | nuScenes-like; truck domain |
| **ZOD (Zenseact)** | long-range front + **3D traffic elements** | 1×120° 3848×2168 + 3 LiDAR | 245 m | **9-DOF 3D signs (156 cls) + lights to 245 m**; **CC BY-SA 4.0 = cleanest to release**; audit 3D granularity |
| **aiMotive 3D TL/Sign** | 3D traffic-element labels + auto-label pipeline | RGB + GNSS/INS | 200 m | auto 3D boxes from 2D+GNSS, no LiDAR; 0.2–0.3 m; on Kaggle |
| **Occ3D / nuScenes-Occ** | occupancy (R2+) | — | — | FlashOcc benchmark |
| neural-resim (NeuRAD/3DGS) | synthesize wide+tele rig | re-render nuScenes/Waymo/AV2 logs | — | OmniRe ~34.6 PSNR; needs held-out validation |
| TruckDrive (400 m), AevaScenes | long-range refs | — | 400 m | accessibility unverified `[ID未核]` |

## Open decisions still pending (for when planning opens — NOT decided)

1. Confirm the unified thesis (above) as the target contribution.
2. Plan the **benchmark-release** deliverable (top-CV requires it) — now **open-data-based** (round 4): choose the composition (neural-resim track + auto-labeled 3D traffic elements + Uni3D-merge), define the held-out real-camera validation protocol, the auto-label audit/confidence tiers, and per-source license gating (ZOD cleanest). Real rig becomes an optional validation slice, not a dependency.
3. R1 scope: bake-off **+ synthetic-heterogeneity probe** (crop/downsample/re-focalize nuScenes/AV2) — user already chose this; pre-committed decision rules + numeric thresholds still to be set.
4. Define the **sibling traffic-light project integration contract** (image-space light/sign detection → BEV context front-end).
5. Dependencies to track: calibration **R0.6(b) extrinsic rotations** (blocks metric real-rig BEV), real-rig data collection.

## Status

Four research rounds done + integrated (all streams present — the round-3 codex stream was backfilled after its transport failure recovered, and sharpened the contextual conclusion); wizoom BEV reference inspected. **No R1 plan written yet** (user deferred planning). Verify-before-cite: a few future-dated arXiv IDs flagged in the syntheses (TruckDrive, CoIn3D, AsyncBEV, mixed-pinhole/fisheye benchmark); also audit ZOD 3D-sign annotation granularity and aiMotive dataset scope before claiming benchmark novelty. **Live tension for planning:** unified single paper (user's lean) vs split context-benchmark-first (codex's recommendation).
