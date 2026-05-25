# Codex research stream (gpt-5.5, --effort high) — verbatim

> Independent stream for the 3-way protocol. Returned 2026-05-25 (backend recovered after two failures on the prior topic). Verbatim — integration + conflict-flagging happens in `synthesis.md`, not here. Research-stage framing (not 4090/Orin-gated).

## Findings

Merging-only is credible for "public benchmark plumbing," not for the core heterogeneous wide+tele thesis. Multi-dataset 3D detection papers show the real problems are not file format conversion but domain, LiDAR density/range, class taxonomy, and evaluation mismatch. Uni3D reports that simple Waymo+nuScenes merging underperforms a tailored unification method: in its motivating figure, direct merge gives 66.23 AP3D on Waymo and 36.50 on nuScenes, while Uni3D gives 74.60 and 42.23; cross-dataset single-source transfer is much worse, e.g. Waymo-only to nuScenes 17.31 AP3D (Zhang et al., 2023, "Uni3D"). The engineering lesson: publish per-source scores plus source-balanced aggregate; do not hide heterogeneity in one pooled leaderboard.

The strongest public merge base is not nuScenes alone. For this project's target, the realistic core is Waymo + Argoverse 2 + ZOD, optionally nuScenes for community familiarity. Waymo gives strong LiDAR/camera scale and 3D boxes for vehicles/pedestrians/cyclists/signs, but traffic lights are in 2D/panoptic/semantic labels, not the 3D box class list. Argoverse 2 gives 1,000 3D-annotated sensor scenarios, 9 cameras, 2 LiDARs, 200 m LiDAR range, and HD maps with 3D lane/crosswalk geometry, but not metric 3D traffic-light/sign annotations. ZOD is unusually relevant: 1x 120-degree 3848x2168 front camera, 3 LiDARs, annotations up to 245 m, 156 traffic-sign classes, and CC BY-SA 4.0. ZOD's docs need an audit on whether every traffic-sign instance has a 9-DOF 3D box or whether some sign labels are image-level only; either way, it is the best public long-range sign source.

nuScenes remains useful as a derivative-release precedent and common BEV baseline, not as the best long-range traffic-element source. Its strengths are 6 cameras, 1 LiDAR, 5 radars, 1,000 scenes, 1.4M 3D boxes, maps, rain/night, and mature tooling. Its weaknesses for this backup plan are 32-beam LiDAR, 2 Hz keyframe annotations, no target tele camera, and no metric 3D traffic lights/signs. Occ3D, OpenOccupancy, and OpenLane-V2 show that released derivative benchmarks on nuScenes/Waymo/AV2 are accepted in NeurIPS/CVPR-style dataset tracks, but the benchmark inherits upstream terms. Waymo is explicitly non-commercial and restricts redistribution to users who agreed to Waymo terms; Argoverse 2 is CC BY-NC-SA; ZOD is the cleanest for permissive release.

Image-level refocalization is publishable only if framed as a virtual-FOV stress test. A center crop can match a narrower FOV intrinsic matrix, but it cannot create true telephoto resolution, modulation transfer, aperture/SNR, motion blur, rolling-shutter behavior, exposure, or optical distortion. If the source is a high-res wide camera such as ZOD's 3848x2168 120-degree camera, a 60-degree crop is useful for controlled ablations, but reviewers will correctly reject claims that it emulates a real H60 tele camera unless validated against a real paired wide/tele rig.

Neural re-simulation is the only route that plausibly supports a top-CV "synthetic heterogeneous rig from public logs" claim, but it is the highest-risk part. NeuRAD explicitly targets autonomous-driving neural rendering with camera and LiDAR sensor modeling, including rolling shutter, beam divergence, and ray dropping. Street Gaussians, DrivingGaussian, OmniRe, S3Gaussian, and SplatAD show the field is moving fast from NeRF toward 3DGS/4DGS dynamic street reconstruction and real-time rendering. The contrarian point: these methods can render new camera intrinsics/poses, but they do not magically recover real tele information for small far-away signs/lights if the original logs never observed those pixels at sufficient angular resolution. A tele render from sparse wide cameras is often a learned reconstruction or super-resolution prior, not a measurement.

A credible neural-resim benchmark must include a held-out real-camera validation protocol. Example: train reconstruction using all cameras except one real front/narrow-ish view, render the held-out view with the true intrinsics/extrinsics, and report image metrics plus downstream traffic-element detector performance on real vs rendered. Without a held-out sensor test, reviewers can argue that the benchmark measures renderer artifacts rather than perception.

Full simulation is tractable but weakest as a flagship top-CV benchmark unless paired with real-log validation. CARLA and AWSIM can define arbitrary wide+tele+LiDAR rigs and produce perfect 3D labels for traffic lights/signs at range. AWSIM is especially engineering-relevant for Autoware and traffic-light camera topics. But sim-only benchmarks face the classic domain-gap objection. They are better as an auxiliary "controlled stress" split than the main benchmark.

The hardest missing piece is metric 3D traffic-element labels. OpenLane-V2 has traffic elements, but they are 2D front-view boxes with attributes/topology, while lanes are 3D. Waymo has 3D sign boxes but not 3D traffic-light boxes in the 3D label class list. Argoverse 2 maps provide 3D lane/crosswalk/intersection geometry, not traffic-light/sign object geometry. The most directly relevant public source is aiMotive's 2024 traffic-light/sign dataset/pipeline: it claims automatic temporally consistent 3D traffic light and sign boxes up to 200 m from RGB 2D detections plus GNSS/INS, no LiDAR required. That is both a source and a blueprint.

Best publishable route: build a benchmark as a derivative annotation layer, not a raw-data repack. Use public logs as immutable sources; release converters, splits, calibration-normalized metadata, virtual camera definitions, 3D traffic-element annotations with uncertainty, and evaluation code. Core dataset: ZOD/Waymo/AV2/nuScenes, with source-specific license gates. Labels: 3D signs from Waymo/ZOD where valid; traffic lights/signs from an aiMotive-style multi-frame triangulation pipeline; manual audit on a statistically meaningful subset; confidence tiers rather than pretending all pseudo-labels are equal. Sensors: real source cameras plus virtual wide/tele splits; neural-resim only for a separately named "rendered heterogeneous rig" track.

Verdict ranking by combined fidelity x publishability x solo-dev tractability:
1. Hybrid real-public merge + auto-labeled 3D traffic elements + limited validated neural-resim track. Best top-CV story if the label audit is strong.
2. Merge-only with new 3D traffic-element annotations. More tractable and defensible, but weaker on heterogeneous wide+tele novelty.
3. Image-refocalized wide/tele track. Easy and reproducible, but must be called virtual crop/FOV, not real tele.
4. Neural-resim-first benchmark. Highest novelty, but fatal if held-out rendering and small-object geometry fail.
5. Sim-only CARLA/AWSIM benchmark. Useful auxiliary control, weak as the main claim.

Fatal reviewer objections to preempt: "tele views are fake super-resolution," "pseudo-3D traffic lights are not ground truth," "the aggregate score hides source-specific dataset bias," "license terms do not permit clean redistribution," "synthetic/rendered cameras reward renderer artifacts," and "traffic-light/sign labels are map priors, not observable sensor annotations."

## Sources

"Uni3D: A Unified Baseline for Multi-dataset 3D Object Detection" — Zhang et al., 2023 (https://arxiv.org/abs/2303.06880)
"Towards Universal LiDAR-Based 3D Object Detection by Multi-Domain Knowledge Transfer" — Wu et al., 2023, ICCV
"Uni2Det: Unified and Universal Framework for Prompt-Guided Multi-dataset 3D Detection" — 2024 (https://arxiv.org/abs/2409.20558)
"nuScenes" — Caesar et al., 2020, CVPR (https://arxiv.org/abs/1903.11027)
"Waymo Open Dataset" — Sun et al., 2020, CVPR; perception docs (https://waymo.com/open/data/perception/); terms non-commercial (https://waymo.com/open/terms)
"Argoverse 2" — Wilson et al., 2023 (https://arxiv.org/abs/2301.00493); sensor user guide
"Zenseact Open Dataset (ZOD)" — Alibeigi et al., 2023, ICCV (https://arxiv.org/abs/2305.02008); annotations (https://zod.zenseact.com/annotations/) — CC BY-SA 4.0
"ONCE" — Mao et al., 2021 (https://arxiv.org/abs/2106.11037)
"MAN TruckScenes" — 2024, NeurIPS D&B
"KITTI-360" — Liao et al., 2022, PAMI (https://arxiv.org/abs/2109.13410)
"Occ3D" — Tian et al., 2023, NeurIPS D&B (https://arxiv.org/abs/2304.14365)
"OpenLane-V2" — Wang et al., 2023, NeurIPS D&B (https://arxiv.org/abs/2304.10440)
"NeuRAD" — Tonderski et al., 2024, CVPR
"DrivingGaussian" — Zhou et al., 2024, CVPR (https://arxiv.org/abs/2312.07920)
"Street Gaussians" — Yan et al., 2024, ECCV (https://arxiv.org/abs/2401.01339)
"OmniRe" — Chen et al., 2024 (https://arxiv.org/abs/2408.16760)
"S3Gaussian" — Huang et al., 2024 (https://arxiv.org/abs/2405.20323)
"SplatAD: Real-Time Lidar and Camera Rendering with 3DGS for AD" — Hess et al., 2025, CVPR (https://arxiv.org/abs/2411.16816)
"Accurate Automatic 3D Annotation of Traffic Lights and Signs" — Kunsági-Máté et al., 2024, ECCV Workshop (https://arxiv.org/abs/2409.12620)
"aiMotive 3D Traffic Light and Sign Dataset" — aiMotive/Kaggle, 2024 (https://www.kaggle.com/datasets/tamasmatuszka/aimotive-3d-traffic-light-and-sign-dataset)
"CARLA" — Dosovitskiy et al., 2017, CoRL (https://arxiv.org/abs/1711.03938)
"AWSIM" — Tier IV / Autoware (https://tier4.github.io/AWSIM/)
"nuPlan" — Caesar et al., 2021 (https://nuplan.org/)

## Open questions / contested points

Whether ZOD's traffic-sign annotations provide reliable 3D boxes for the exact traffic-sign subset needed, or only 2D/classification labels for many signs, needs direct dataset inspection.

Whether Waymo's newer semantic/panoptic traffic-light labels can be converted into metric 3D traffic-light boxes with acceptable accuracy is unresolved; official 3D box labels list signs, not traffic lights.

Whether neural-rendered tele views preserve small traffic-light/sign state and geometry at 100-200 m is the make-or-break question. Current papers demonstrate novel-view realism, but task-valid small-object telemetry is not yet established.

Whether a top-CV dataset paper will accept pseudo-labels as "ground truth" depends on audit protocol. The defensible wording is "auto-labeled 3D annotations with uncertainty and verified subset," not "manual-quality GT."

Licensing is workable for research but messy for a released benchmark. A benchmark that includes Waymo/AV2-derived annotations must gate downloads or require users to fetch upstream data under original terms. ZOD is cleaner but cannot carry the whole benchmark alone.

A single unified leaderboard may be scientifically weaker than source-specific leaderboards plus macro-average.
