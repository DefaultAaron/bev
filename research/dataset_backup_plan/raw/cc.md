# CC research stream — backup benchmark from open-source (merge / synthesis)

Main-session (Claude) independent stream. Web-grounded May 2026. Goal: build the heterogeneous wide+tele + long-range + 3D-traffic-element benchmark from PUBLIC data only, releasable + top-CV-credible, with NO dependence on the deferred/unpublishable real rig.

## Headline: the backup is viable — and stronger than expected

Three open-source levers compose into a defensible released benchmark, all precedented:
1. **Neural re-simulation** synthesizes the tele view + heterogeneous rig from existing logs.
2. **Automatic 3D annotation** mints the missing long-range 3D traffic-element labels from 2D + GNSS.
3. **Derived-benchmark release** (Occ3D / OpenLane-V2 model) is the accepted, precedented publishing path.

## Q1 — Merging open datasets

- **Uni3D** (CVPR 2023, arXiv 2303.06880) — the unified multi-dataset 3D detection baseline; handles **data-level** (different LiDAR types/acquisition) + **taxonomy-level** (class mapping) differences via correction + semantic coupling-recoupling. Validated on Waymo-nuScenes, nuScenes-KITTI, Waymo-KITTI consolidations; beats single-dataset detectors. **But it's LiDAR-centric (PV-RCNN/Voxel-RCNN)** — camera-BEV multi-dataset merge is less solved.
- Merge gains long-range + domain diversity (AV2 150 m + MAN TruckScenes 230 m + ZOD 245 m); merge costs = taxonomy harmonization, ego-frame/intrinsics normalization, eval-protocol unification.
- **Verdict:** merging alone gives long-range + diversity but **cannot create the overlapping wide+tele rig or 3D traffic-element labels** — it's a supporting layer, not the whole backup.

## Q2 — Synthesizing the heterogeneous wide+tele rig (the core lever)

Ranked by fidelity × release-credibility:

**(b) Neural sensor re-simulation — the strong, credible route.**
- **NeuRAD** (CVPR 2024, arXiv 2311.15260, Zenseact; neurad-studio) — neural rendering with **explicit camera + LiDAR sensor modeling (rolling shutter, beam divergence, ray dropping), works on nuScenes/Waymo/AV2/ZOD/PandaSet/Argoverse out of the box**, renders novel views beyond recorded sensors. → can re-render a **tele (narrow-FOV, zoomed) view** and novel rig layouts from existing logs, with geometry preserved (unlike image-crop).
- **UniSim** (CVPR 2023) — neural closed-loop multi-sensor simulator from logs.
- **3DGS family** — DriveStudio, OmniRe, Street Gaussians, S3Gaussian, HUGSIM (real-time closed-loop), TCLC-GS (tightly-coupled LiDAR-camera GS). Real-time photorealistic, editable.
- **UniGaussian** (arXiv 2411.15355) — *"Driving Scene Reconstruction from MULTIPLE CAMERA MODELS via Unified Gaussian Representations"* — **directly the heterogeneous-camera-model problem in the reconstruction domain**; strongly on-point for synthesizing a mixed wide+tele rig.
- **Limit:** novel-view *extrapolation* degrades far from the recorded trajectory; a synthesized tele is a re-rendered zoom (geometry good, but not true tele MTF/sensor noise). Reviewers will probe realism — must validate render fidelity (PSNR/depth) and show detection transfers.

**(a) Image-level re-focalization** — crop/resize/re-project surround cameras into a wide+tele pair. Cheapest; already chosen as the R1 *synthetic-hetero probe*. Honest limit: an upsampled center-crop ≠ true tele resolution; good for controlled ablation, weak as a headline benchmark.

**(c) Full simulation** — CARLA / AWSIM: fully controllable rig + traffic elements + arbitrary range, but sim-to-real gap. **nuCarla** (arXiv 2511.13744) — a nuScenes-style BEV dataset from CARLA — shows CARLA-derived BEV benchmarks ARE being published. Useful as a controllable complement / pre-training, not the sole headline.

## Q3 — 3D traffic-element labels from open sources (the hardest piece — now tractable)

**Refinement of the round-3 claim:** a public 3D TL/sign dataset DOES exist — **aiMotive 3D Traffic Light & Sign Dataset** (github.com/aimotive/aimotive_tl_ts_dataset). So the precise gap is not "no 3D TL data at all" but **"no LONG-RANGE 3D traffic-element data under a heterogeneous wide+tele rig, integrated into BEV detection."**

**The enabler — automatic 3D annotation:**
- **"Accurate Automatic 3D Annotation of Traffic Lights and Signs"** (arXiv 2409.12620, NeurIPS-adjacent) — produces temporally-consistent 3D boxes **to 0.2–0.3 m mean distance, up to 200 m away, from ONLY 2D images + GNSS/INS (no LiDAR required)**, lifting an off-the-shelf 2D detector's boxes; **publishes a generated dataset.** This is the tool to mint long-range 3D TL/sign labels on any 2D-annotated driving log.
- **DTLD / DriveU** — 230k 2D traffic lights, 11 German cities, 2 MP, 15 Hz, with state/type attributes → the raw material to lift to 3D.
- **ATLAS of Traffic Lights** (arXiv 2504.19722) — another reliable TL perception framework/dataset.
- Other 2D sources: Bosch Small TL, LISA, S2TLD, Mapillary Traffic Sign; HD-map / OSM signal positions as priors.
- **Verdict:** lifting 2D TL/sign datasets to 3D via auto-annotation (and reconciling with aiMotive's 3D set) is itself a publishable data-contribution, and gives the long-range 3D labels nothing else has.

## Q4 — Backup ranking + reviewer objections

**Recommended composition (no real rig needed):**
1. **Neural-resim (NeuRAD / UniGaussian / 3DGS)** on nuScenes+Waymo+AV2 logs → synthesize the overlapping wide+tele rig + novel layouts. *Highest fidelity × credibility.*
2. **Auto-3D-annotation (2409.12620)** on those logs + DTLD → long-range 3D TL/sign labels; cross-check vs **aiMotive 3D TL/TS**.
3. **Uni3D-style merge** of long-range sets (AV2/MAN TruckScenes/ZOD) → range + domain coverage.
4. **CARLA/nuCarla** → controllable synthetic complement / pretraining, not the headline.

**License/release — precedented and clean:** Occ3D-nuScenes/Waymo and OpenLane-V2 (CC BY-NC-SA 4.0, code Apache) are **released derivatives of NC base datasets** — exactly our model. A derived benchmark is normal, accepted at NeurIPS D&B / CVPR, and **needs no new raw data collection.**

**Fatal objections a reviewer will raise (must pre-empt):**
- *Synthetic-rig realism* — re-rendered tele ≠ real tele sensor; mitigate with fidelity metrics + a small real-data sanity slice if any exists.
- *Label provenance* — auto-3D labels have error (0.2–0.3 m); report it, add manual QA subset, treat as silver+gold split.
- *Novel-view extrapolation* — keep synthesized rigs near recorded trajectories; quantify degradation.
- *"Is a synthesized benchmark a real contribution?"* — frame as *protocol + tooling + released data + baselines*, the way Occ3D/OpenLane-V2 did, not as "we cropped images."

## Sources
- Uni3D — Zhang et al., CVPR 2023 (arXiv 2303.06880)
- NeuRAD — Tonderski et al., CVPR 2024 (arXiv 2311.15260; github georghess/neurad-studio)
- UniSim — Yang et al., CVPR 2023
- UniGaussian (multiple camera models) — 2024 (arXiv 2411.15355)
- HUGSIM — 2024 (arXiv 2412.01718); TCLC-GS (arXiv 2404.02410); Street Gaussians / OmniRe / DriveStudio
- Accurate Automatic 3D Annotation of Traffic Lights and Signs — 2024 (arXiv 2409.12620)
- ATLAS of Traffic Lights — 2025 (arXiv 2504.19722)
- DTLD / DriveU Traffic Light Dataset — Uni Ulm (230k 2D TLs)
- aiMotive 3D Traffic Light & Sign Dataset — github.com/aimotive/aimotive_tl_ts_dataset
- Occ3D — Tian et al., NeurIPS D&B 2023 (arXiv 2304.14365); OpenLane-V2 — NeurIPS D&B 2023 (arXiv 2304.10440, CC BY-NC-SA 4.0)
- nuCarla — 2025 (arXiv 2511.13744)

## Open questions / contested points
1. **aiMotive 3D TL/TS scope** — need to check its sensor suite, range, size, license; it may partly pre-empt OR partly seed our benchmark. Verify before claiming novelty.
2. **Is re-rendered tele good enough for a TOP venue?** The load-bearing risk. NeuRAD/UniGaussian fidelity is high near-trajectory but a synthesized narrow-FOV long-range view is exactly the hard extrapolation case. Needs an empirical fidelity study — possibly a paper contribution in itself ("can we synthesize heterogeneous rigs faithfully?").
3. **Auto-3D-label error vs detection-eval needs** — 0.2–0.3 m at 200 m may be fine for a benchmark GT or may need a manually-verified gold split.
4. **Does the backup change the thesis?** It shifts the contribution from "real-rig benchmark" to "**a methodology to synthesize heterogeneous-rig + long-range 3D-context benchmarks from public data**" — arguably MORE reusable/citable, and rig-independent. Possibly a stronger framing than the real rig.
5. **Camera-BEV multi-dataset merge** (vs Uni3D's LiDAR focus) is less solved — merging for a camera-centric benchmark may need new harmonization work.
