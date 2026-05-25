# CC research stream — academic-contribution feasibility + research gaps

Main-session (Claude) independent stream. Web-grounded May 2026. License gate DROPPED (research-stage); evaluate on research merit × feasibility-on-our-assets. Dual goal: deployable Orin model + high-level paper. Venue tiers noted.

## Q1 — Far-view / long-range BEV: live or crowded?

**State of the art.** Long-range (≥150 m) surround 3D detection is explicitly recognized as **under-explored relative to close-range**, but it is *no longer empty* — there's a small, fast-moving cluster:
- **Far3D** (Megvii, AAAI 2024) — perspective-aware aggregation + **range-modulated 3D denoising**; covers **150 m on Argoverse 2**, reportedly surpasses several LiDAR methods camera-only. The reference long-range camera method.
- **"Towards Long-Range 3D Object Detection for AVs"** (arXiv 2310.04800) — names the open problems crisply: dense BEV-grid compute blows up with range; **label imbalance for faraway objects** suppresses DNN performance; proposes **range-adaptive NMS** and **late fusion where camera is preferred beyond a range threshold**.
- **LRS4Fusion** (ICCV 2025, the wizoom anchor) — 250 m sparse camera-LiDAR fusion; code not released.

**Verdict — open niches that remain (and are 4090/Orin-feasible):**
1. **Range-adaptive BEV resolution** — uniform grid wastes compute near, loses small objects far. A learned/zoned resolution is still open and is a *systems-efficiency* story (Orin-friendly) → ICRA/IROS/RA-L credible, CVPR if the method is novel enough.
2. **Camera-LiDAR long-range fusion beyond LiDAR's reliable range** — LiDAR returns go sparse at distance; how camera takes over past ~80–100 m is open (LRS4Fusion is first-mover but code-less). Strong with our LiDAR-GT asset.
3. **Long-range under a heterogeneous rig with a tele camera** — see the Q1×Q2 synthesis below; this is the differentiated angle.

**Crowding caveat:** plain "extend BEVFormer/BEVDet to long range on AV2" is now incremental — Far3D + followers exist. A long-range paper needs a *mechanism* novelty (adaptive resolution / fusion-handoff / tele-exploitation), not just a bigger grid.

## Q2 — Heterogeneous multi-camera-MODEL + LiDAR fusion: understudied?

**This is the stronger, fresher gap.** Almost all BEV literature assumes **homogeneous cameras** (nuScenes' 6 identical surround cams). Mixed camera *models* — overlapping wide(H120)+tele(H60), different side/rear sensors, mixed focal/FOV/resolution — is **barely touched in published ego-vehicle BEV**, and what exists is very recent:
- **MIC-BEV** (arXiv 2510.24688, Oct 2025) — relation-aware BEV transformer for **heterogeneous *infrastructure* cameras**; M2I dataset varies camera count/layout/heading/**FoV/overlap**. Proves the problem is being recognized — but it's **infrastructure (V2X), not an ego rig**. Leaves the ego-vehicle heterogeneous-rig case open.
- **"Benchmarking Multi-View BEV with Mixed Pinhole and Fisheye Cameras"** (arXiv 2603.27818, recent — `[date-flag]`) — explicitly states BEV models are "predominantly designed for pinhole cameras"; adds distortion-aware view transform (MEI model, polar coords) for mixed pinhole+fisheye. Confirms the field is *just now* opening mixed-camera BEV.

**Why our rig is a genuine contribution vehicle:**
- **LSS/depth-lift assumes per-camera frustums with consistent geometry**; mixed FOV/focal and **overlapping wide+tele** break the clean partition — how to pool overlapping multi-focal views into one BEV is open (double-counting, resolution mismatch, depth-scale differences).
- Query-based (PETR/StreamPETR) may adapt more gracefully (per-camera 3D position embeddings), so **"which BEV paradigm handles heterogeneous rigs better" is itself a publishable empirical question**.
- We have the **real rig + LiDAR GT** to build the eval — most groups can't.

**Venue read:** a clean ego-vehicle heterogeneous-rig BEV method + a small real-rig benchmark (LiDAR-auto-labeled) is **CVPR/ICCV/ECCV-credible as a "new problem + method + dataset"** triad; the benchmark-only version is a NeurIPS D&B / CoRL fit.

## Q1 × Q2 synthesis — the differentiated thesis

**The tele (H60) camera IS the long-range instrument.** A unified contribution: *heterogeneous wide+tele BEV fusion that exploits the tele view for far-field detection and the wide view for surround*, anchored by LiDAR GT, deployable on Orin. This:
- uses an asset almost no public dataset has (an overlapping wide+tele ego pair),
- makes long-range *emergent from the rig* rather than a brute-force grid extension (sidesteps Q1 crowding),
- is one coherent paper instead of two incremental ones.
This is the strongest publishability × feasibility × asset-uniqueness intersection I see.

## Q3 — Broader open gaps, ranked by (publishability × our-asset-feasibility)

1. **Heterogeneous-rig BEV (Q2)** — freshest, asset-unique. *High × High.*
2. **Tele-exploited long-range BEV (Q1×Q2)** — differentiated. *High × Medium-High.*
3. **LiDAR-auto-labeled / label-efficient camera BEV** — our LiDAR is GT; auto-labeling camera detection from LiDAR (cross-modal distillation, cf. DistillBEV arXiv 2309.15109) is a known-strong direction and our rig enables it. *Medium-High × High.*
4. **Calibration-noise / sensor-config robustness** — RoboBEV (TPAMI 2025) + nuScenes-C + ReliFusion (arXiv 2502.01856, reliability-driven fusion) make this **increasingly crowded**; needs a sharp twist (e.g. robustness to the *pending* extrinsic-rotation uncertainty is a real, honest angle given calibration R0.6(b)). *Medium × High.*
5. **Sensor-degradation/dropout fusion robustness** — RoboDrive challenge track; crowded but our rig+LiDAR is a good testbed. *Medium × High.*
6. **Occupancy on the real rig (FlashOcc-class)** — wizoom-relevant but a second paper, not R1. *Medium × Medium.*

## Sources
- Far3D — Megvii, AAAI 2024 (arXiv 2308.09616)
- Towards Long-Range 3D Object Detection for AVs — 2023 (arXiv 2310.04800)
- MIC-BEV (heterogeneous infrastructure cameras) — 2025 (arXiv 2510.24688)
- Benchmarking Multi-View BEV with Mixed Pinhole and Fisheye Cameras — recent (arXiv 2603.27818) [date-flag]
- RoboBEV — Xie et al., TPAMI 2025 (arXiv 2304.06719 / 2405.17426; github.com/Daniel-xsy/RoboBEV); nuScenes-C
- ReliFusion (reliability-driven LiDAR-camera fusion) — 2025 (arXiv 2502.01856)
- DistillBEV (cross-modal distillation) — ICCV 2023 (arXiv 2309.15109)
- LRS4Fusion — ICCV 2025 (code unreleased)

## Open questions / contested points
1. **Is the heterogeneous-rig gap real or just unpublished-because-niche?** MIC-BEV (infra) + mixed-pinhole/fisheye benchmark suggest real & opening; need codex/gemini to confirm no 2024-26 ego-rig paper already owns it.
2. **nuScenes can't test either thesis** — it's homogeneous + ~50 m. The contribution lives at R2+ on the real rig (or AV2/MAN TruckScenes as public proxies). R1 on nuScenes is methodology/baseline only. The paper timeline is therefore gated on real-rig data collection + the pending extrinsic rotations.
3. **Pending extrinsic rotations (calibration R0.6b)** both block metric real-rig BEV *and* could be reframed as a research angle (calibration-uncertainty-robust BEV) — opportunistic, but honest.
4. **Tele camera depth/scale**: overlapping wide+tele is NOT stereo (anti-stereo rule) — must exploit it as multi-resolution semantic fusion, not triangulation. Need to be careful the method doesn't smuggle in stereo depth.
5. **Feasibility of a dataset paper**: a real-rig benchmark needs enough labeled scenes; how much LiDAR-auto-labeling + manual QA is realistic at solo-dev scale is an open resourcing question.
