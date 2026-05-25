# Codex extension-gap stream (gpt-5.5, --effort high) — verbatim

> Build-on-baselines + validate each. Returned 2026-05-25 (~6 min). Verbatim — integration in `synthesis.md`. Most thorough; explicit extension IDs + mandatory falsification ablations + deployment tie-break.

## Findings

A. CoIn3D limitation: CoIn3D solves cross-configuration transfer by encoding known intrinsics/extrinsics/layout priors and camera-aware augmentation across nuScenes/Waymo/Lyft, but it is still a normalization/generalization paper, not a paper about extracting extra information from overlapping heterogeneous cameras. It does not show wide-H120 + tele-H60 complementarity, LiDAR-supervised hetero-camera learning, dynamic traffic-element context, or robustness to uncertain calibration.

Extension A1/C1: **Overlap-aware wide+tele BEV detection: range- and object-size-adaptive fusion of a wide front camera and overlapping tele front camera, with duplicate handling and attribution tests.**
Anchor/assets: CoIn3D + mixed-camera benchmark; aligns with real overlapping wide+tele front rig, long-range, Orin-aware deployment.
Validation verdict: **CONFIRMED-OPEN.** Closest work is CoIn3D (Kuang et al., 2026, CVPR) for cross-config generalization, FishBEVOD (Liu and Shen, 2026, ICRA) for pinhole+fisheye mixed cameras, Perspective-Invariant 3D Object Detection (Liang et al., 2025, ICCV) for perspective variation, and TruckDrive (Ghilotti et al., 2026, arXiv) for varying-focal sensors. None directly studies overlapping wide+tele complementarity for BEV 3D detection.
Top-venue case: strong if the paper proves tele adds causal long-range detection value rather than only extra pixels. Required evidence: per-range AP/NDS, camera-drop counterfactuals, overlap-only evaluation, false-positive/duplicate analysis, and compute-normalized baselines.
Open-data feasibility: feasible if built from TruckDrive if released, aiMotive wide/narrow front streams for traffic elements, or neural re-sim from multi-camera datasets. nuScenes alone is weak because it lacks the key wide+tele overlap.

Extension A2: **Calibration-uncertainty-aware configuration-invariant BEV: train/test with distributions over intrinsics/extrinsics instead of assuming exact calibration.**
Anchor/assets: CoIn3D; aligns with real rig whose extrinsic rotations are pending.
Validation verdict: **PARTIALLY-CLOSED.** VIMI addresses calibration noise in vehicle-infrastructure multi-view 3D detection; Multi-Calib targets variable LiDAR-camera calibration; FocalFusion uses a self-supervised calibration loss. But I did not find a top-tier method that combines CoIn3D-style cross-camera configuration invariance with explicit uncertainty propagation for heterogeneous onboard wide+tele BEV detection.
Top-venue case: probably incremental unless tied to a strong failure benchmark and uncertainty-calibrated gains.
Open-data feasibility: perturb nuScenes/Waymo/TruckDrive calibrations synthetically; stronger with real calibration residuals later.

Extension A3: **LiDAR-supervised configuration-invariant camera BEV: use LiDAR/occupancy/depth as training supervision so camera-only heterogeneous BEV transfers across rigs.**
Anchor/assets: CoIn3D; aligns with LiDAR as GT/supervision.
Validation verdict: **PARTIALLY-CLOSED.** BEVDepth, TiG-BEV, SOGDet, and BEVFusion-family work already exploit LiDAR/depth/occupancy/fusion signals. The open sliver is specifically "configuration-invariant + hetero-camera + LiDAR-supervised + no test-time LiDAR," but that is a composition of known ideas, not clearly enough alone for CVPR/ICCV/ECCV.
Top-venue case: incremental unless paired with A1 or B1.
Open-data feasibility: high on nuScenes/Waymo/TruckDrive; deployability better if BEVDet/BEVDepth-style rather than BEVFormer-style transformer-heavy.

B. TruckDrive limitation: TruckDrive is primarily a dataset/benchmark showing that current models fail beyond 150m, with 31-99% drops in 3D perception tasks; it does not itself close the method gap. Its 11 8MP cameras with varying focal lengths plus long-range LiDAR/radar are exactly the kind of evidence that makes "long-range BEV still unsolved" credible.

Extension B1: **Range-adaptive camera-LiDAR handoff for 150-400m: sparse long-range BEV where LiDAR anchors geometry when returns exist, tele imagery supplies semantics when LiDAR is sparse, and fusion weights are range/uncertainty aware.**
Anchor/assets: TruckDrive; aligns with long-range, tele camera, LiDAR supervision/fusion.
Validation verdict: **PARTIALLY-CLOSED, but still publishable if pushed to 400m and tele-specific.** LRS4Fusion (Palladin et al., 2025, ICCV) already targets long-range camera-LiDAR perception to 250m and reports 26.6% mAP improvement over existing methods. SparseFusion also covers efficient sparse multi-modal long-range perception. The open part is explicit varying-focal/tele exploitation, range-handoff mechanisms, and 250-400m evaluation on TruckDrive-style data.
Top-venue case: strong only if it beats LRS4Fusion-style sparse fusion and reports long-range AP bins, not just overall NDS.
Open-data feasibility: depends on TruckDrive availability. Without TruckDrive, 400m claims are not credible; aiMotive only gives traffic elements to 200m.

Extension B2: **Tele-object evidence mining: quantify when tele improves tiny/far object localization versus hallucinating far false positives, with range-calibrated uncertainty.**
Anchor/assets: TruckDrive + wide/tele rig.
Validation verdict: **CONFIRMED-OPEN as an evaluation/method layer, not as a standalone detector.** Existing long-range papers emphasize sparse fusion/range but do not appear to isolate tele-camera marginal utility with counterfactual camera ablations.
Top-venue case: good as part of A1/B1; weak as a benchmark-only paper.
Open-data feasibility: feasible with TruckDrive or aiMotive wide/narrow streams; nuScenes insufficient.

C. Mixed pinhole/fisheye benchmark limitation: FishBEVOD addresses distortion and mixed camera models using KITTI-360 converted to nuScenes format, MEI camera modeling, rectification, and polar BEV. It is not about focal heterogeneity, overlapping wide+tele, LiDAR-supervised long range, or dynamic traffic elements.

Extension C2: **Unified ray-space BEV adapter for pinhole/fisheye/wide/tele cameras with compute-aware token pruning.**
Anchor/assets: mixed-camera benchmark; aligns with heterogeneous rig and Orin reality.
Validation verdict: **PARTIALLY-CLOSED.** FishBEVOD, F2BEV, PolarFormer/PolarBEVDet, CoIn3D, and Perspective-Invariant 3D Object Detection erode most novelty.
Top-venue case: incremental unless the key novelty is overlap-aware tele complementarity or deployable real-time hetero-camera detection.
Open-data feasibility: high for fisheye/pinhole; weak for true wide/tele overlap unless using TruckDrive/aiMotive.

D. BEVMap/SOGDet limitation: BEVMap and SOGDet show that static map/semantic-occupancy context can improve 3D detection, including the cited BEVDet NDS 0.377 -> 0.395 style effect for BEVMap. They do not prove that dynamic traffic-light/sign state, relevance to ego lane, or causal traffic-element context improves object detection beyond static priors.

Extension D1/F1: **Traffic-element-grounded BEV detection: inject 3D traffic light/sign boxes, states, lane relevance, and visibility as detection-time context, then measure object-detection gains beyond map/occupancy baselines.**
Anchor/assets: BEVMap/SOGDet + aiMotive; aligns with 3D traffic-element context, long-range, open-data benchmark.
Validation verdict: **CONFIRMED-OPEN.** Closest work: aiMotive provides 3D traffic light/sign labels to 200m with states/attributes; BEVMap uses static map context; SOGDet uses semantic occupancy. I found no primary-source evidence that traffic-light/sign state context has been shown to improve BEV 3D object detection NDS/mAP beyond map/occupancy.
Top-venue case: highest upside but high risk. It becomes top-venue only if the effect survives hard ablations: static map only, occupancy only, traffic-element geometry without state, shuffled state, irrelevant traffic lights, and oracle versus predicted traffic elements.
Open-data feasibility: feasible but nontrivial via aiMotive traffic elements + object boxes from aiMotive public dataset, ZOD/Waymo-style object labels, or multi-dataset harmonization. Dataset-license constraints matter.

Extension D2: **Causal/relevance-grounded context: learn which traffic elements are relevant to each object or lane, and penalize context that helps only through dataset bias.**
Anchor/assets: BEVMap/SOGDet + aiMotive; aligns with traffic-element context and paper-first goal.
Validation verdict: **CONFIRMED-OPEN.** Closest work gives context, not causal relevance. The open research claim is not "context helps," but "only causally relevant 3D traffic elements help, and spurious context is rejected."
Top-venue case: strong if framed as a falsifiable context benchmark with counterfactual interventions.
Open-data feasibility: moderate; requires building relevance labels/proxies from lanes, ego route, stop lines, and TL/sign geometry.

Extension D3: **Joint object + traffic-element BEV benchmark: dynamic agents and traffic management objects in one BEV detection ontology.**
Anchor/assets: aiMotive + BEV object detection.
Validation verdict: **PARTIALLY-CLOSED.** aiMotive already gives traffic elements; nuScenes/Waymo give dynamic agents; HD map literature includes semantic traffic elements. The open part is a unified benchmark, but benchmark-only is likely incremental unless paired with D1/D2.
Top-venue case: workshop/dataset-track unless it enables a new finding.
Open-data feasibility: moderate; schema harmonization and licensing are the main work.

E. NeuRAD/Street Gaussians/SplatAD/EUVS limitation: NeuRAD and SplatAD improve sensor-realistic rendering; Street Gaussians and related 3DGS methods model dynamic street scenes; EUVS shows extrapolated NVS is still brittle and current methods overfit training views. But the evaluation remains mostly image/lidar rendering fidelity, not "does re-sim preserve far small-object evidence for BEV detection under a heterogeneous wide+tele rig?"

Extension E1: **Heterogeneous-rig neural re-simulation benchmark with held-out real-camera fidelity: train on one camera set, synthesize held-out wide/tele views, and evaluate both pixel metrics and downstream BEV detection for far small objects.**
Anchor/assets: NeuRAD/3DGS/EUVS; aligns with open-data benchmark, wide+tele rig, long-range.
Validation verdict: **CONFIRMED-OPEN.** Closest: WayveScenes101 has a five-camera NVS benchmark with held-out off-axis camera; EUVS benchmarks extrapolated urban view synthesis; NeuRAD/SplatAD target sensor realism. I did not find a heterogeneous wide+tele NVS benchmark with downstream 3D detection fidelity and far-object metrics.
Top-venue case: strong if it shows that standard PSNR/SSIM/LPIPS can disagree with detection usefulness, especially for tele/far objects.
Open-data feasibility: moderate. WayveScenes101/EUVS are good for protocol; aiMotive/TruckDrive are better for wide/narrow or varying focal. Real rig can remain deferred.

Extension E2: **NVS-fidelity-aware augmentation: use uncertainty/fidelity filters so synthetic tele views train BEV detectors only where extrapolated rendering is trustworthy.**
Anchor/assets: NeuRAD/EUVS; aligns with neural re-sim and long-range.
Validation verdict: **PARTIALLY-CLOSED.** EUVS already documents extrapolation failure; multiple 3DGS robustness/filtering works target OOD camera poses. The open contribution is downstream BEV-detection-aware fidelity, not generic NVS.
Top-venue case: solid only with E1 benchmark and detector gains.
Open-data feasibility: moderate; requires running NVS plus BEV training.

F. aiMotive traffic-element labels limitation: aiMotive's method is highly relevant but not enough by itself. It auto-annotates traffic lights/signs to 200m using RGB + GNSS/INS, reports 0.2-0.3m average localization, 50k frames from 220 sequences, about 320k traffic-light and 550k sign annotations, and manual validation on limited routes. The paper explicitly flags automatic-label errors and limited validation-set size.

Extension F2: **Traffic-element label uncertainty and validation protocol: estimate per-object 3D uncertainty, validate with LiDAR/manual subsets, and propagate uncertainty into BEV context training.**
Anchor/assets: aiMotive + LiDAR supervision.
Validation verdict: **CONFIRMED-OPEN but incremental alone.** The aiMotive paper itself leaves larger validation and traffic-light precision investigation as future work.
Top-venue case: weak alone; useful as infrastructure for D1/D2.
Open-data feasibility: feasible with aiMotive plus manual/LiDAR validation where available; non-commercial license may constrain public release.

Surviving CONFIRMED-OPEN ranking:

1. **D1/D2 traffic-element-grounded and causal-context BEV detection.** Best publishability x alignment if it works; directly exploits the project's unique traffic-element thesis and extends BEVMap/SOGDet rather than competing with them. Highest risk because gains may vanish under hard ablations.

2. **A1/C1 overlap-aware wide+tele BEV detection.** Strongest sensor-asset alignment and least directly closed by CoIn3D/FishBEVOD. Needs counterfactual proof that tele adds value under equal compute, especially beyond 100-150m.

3. **B1/B2 tele-specific long-range range-handoff beyond 150m.** Important and timely, but LRS4Fusion already closes much of the generic long-range sparse-fusion gap to 250m. The surviving novelty is varying-focal/tele exploitation and 250-400m behavior.

4. **E1 heterogeneous-rig NVS/re-sim benchmark with downstream detection fidelity.** Good complementary paper path, especially if real-rig data is deferred. Less core-BEV-method than 1-3, but useful if open-data construction is the project's practical moat.

5. **F2 traffic-element label uncertainty/validation.** Necessary infrastructure, not likely a top-venue main paper unless combined with D1/D2.

Contrarian deployment note: if Orin feasibility is used as a secondary filter, BEVDet/BEVDepth/BEVFusion-style components are safer than heavy BEVFormer-style architectures. BEVFusion has NVIDIA CUDA/TensorRT/DeepStream paths reporting 25 FPS on Orin; Autoware's BEVDet TensorRT vendor reports roughly 27 ms FP16 on Jetson AGX Orin. BEVFormer TensorRT exists, but forum evidence points to custom plugin and TensorRT/JetPack version friction.

## Sources
CoIn3D — Kuang et al., 2026, CVPR (https://arxiv.org/abs/2603.05042)
TruckDrive — Ghilotti et al., 2026, arXiv (https://arxiv.org/abs/2603.02413)
FishBEVOD / Mixed Pinhole+Fisheye BEV — Liu and Shen, 2026, ICRA (https://arxiv.org/abs/2603.27818)
BEVMap — Chang et al., 2024, WACV
SOGDet — Zhou et al., 2024, AAAI (https://ojs.aaai.org/index.php/AAAI/article/view/28600)
aiMotive 3D TL/Sign — Kunsági-Máté et al., 2024, ECCV VCAD (https://arxiv.org/abs/2409.12620; github.com/aimotive/aimotive_tl_ts_dataset)
NeuRAD — Tonderski et al., 2024, CVPR (https://arxiv.org/abs/2311.15260)
Street Gaussians — Yan et al., 2024, ECCV
SplatAD — Hess et al., 2025, CVPR (https://arxiv.org/abs/2411.16816)
Extrapolated Urban View Synthesis Benchmark (EUVS) — Han et al., 2025, ICCV (https://arxiv.org/abs/2412.05256)
WayveScenes101 — Zurn et al., 2024 (https://arxiv.org/abs/2407.08280)
LRS4Fusion / Self-Supervised Sparse Sensor Fusion for Long Range Perception — Palladin et al., 2025, ICCV
SparseFusion (long-range) — Zhang et al., 2024 (https://arxiv.org/abs/2403.10036)
Perspective-Invariant 3D Object Detection — Liang et al., 2025, ICCV
Towards Generalizable Multi-Camera 3D Detection via Perspective Rendering — Lu et al., 2025, AAAI (https://ojs.aaai.org/index.php/AAAI/article/view/32620)
VIMI — Wang et al., 2023 (https://arxiv.org/abs/2303.10975)
BEVFusion (MIT) — Liu et al., 2023, ICRA; CUDA-BEVFusion (NVIDIA-AI-IOT); BEVDet TensorRT vendor (Autoware); BEVPoolv2 (Huang et al., 2022, arXiv 2211.17111)

## Open questions / contested points
TruckDrive is the key open-data dependency for the strongest long-range claims. If not fully accessible with usable labels/code, the 250-400m method gap becomes hard to validate publicly.

The traffic-element context thesis is still unproven. Static map and occupancy context help, but traffic light/sign state may help planning more than object detection. A careful paper must pre-register falsification ablations and be willing to report null or category-specific effects.

Wide+tele complementarity can be a real contribution or a compute confound. A tele camera may help because it adds pixels, not because the model understands heterogeneous overlap. Equal-FLOP, equal-resolution, crop-from-wide, and camera-drop baselines are mandatory.

Neural re-sim may fail exactly where the project needs it: far small objects and extrapolated tele views. Synthetic hetero-rig benchmarks must include held-out real-camera validation.

Calibration uncertainty is practically important but partially occupied; better as a robustness chapter inside A1/B1 than as the main paper.

Deployment evidence is uneven; BEVFusion/BEVDet have credible TensorRT/Orin paths, BEVFormer-style may need custom plugins. This should influence baseline choice, not research direction.
