# Codex research stream (gpt-5.5, --effort high) — verbatim

> Backfill of the round-3 stream (the original two dispatches failed on an upstream Codex transport fault; CC+Gemini had already completed). Brief asked codex to STRESS-TEST the CC+Gemini conclusion and account for ZOD/aiMotive (found in round 4). Returned 2026-05-25. Verbatim — integration + conflict-flagging in `synthesis.md`. Research-stage framing (not 4090/Orin-gated).

## Findings

OpenLane-V2 already covers a large part of "traffic element + lane topology," so a paper that merely adds traffic-light/sign heads to BEV is crowded. The strongest open gap is narrower: metric 3D traffic elements, lane/object grounding, and proving that those semantics improve BEV 3D detection or downstream prediction/planning under long-range and heterogeneous-camera conditions.

Q1: Existing solutions.

OpenLane-V2 is the central benchmark for lane topology + traffic-element reasoning. It defines 3D lane detection, 2D traffic element recognition, lane-lane topology, and lane-traffic topology, summarized by OLS. It has 2,000 annotated scenes and explicitly links perceived entities such as lanes and traffic elements (Wang et al., 2023, NeurIPS, "OpenLane-V2"). Baseline numbers on subset-A val with updated metrics: TopoNet-R50 reports DET_l 28.6, DET_t 48.6, TOP_ll 10.9, TOP_lt 23.8, OLS 39.8; older map-construction baselines are much weaker on topology, e.g. MapTR-R50 OLS 24.2, TOP_lt 8.9 (OpenDriveLab TopoNet repo).

TopoMLP is a useful contrarian signal: it argues "first detect, then reason," not heavy end-to-end graph magic. With OpenLane-V2 devkit v2.1.0, TopoMLP-R50 reports DET_l 28.5, DET_t 49.5, TOP_ll 21.7, TOP_lt 26.9, OLS 44.1; with stronger backbones under v1.0.0 it reports up to OLS 42.4 with Swin-B and DET_t 54.2, TOP_lt 28.6 (Wu et al., 2024, ICLR, "TopoMLP"). This weakens the novelty of "semantic traffic elements help topology" unless the project changes the supervision or target task.

TopoLogic is a second warning: topology gains can come from post-detection geometric reasoning, not from richer semantic BEV fusion. It reports TOP_ll 23.9 vs 10.9 and OLS 44.1 vs 39.8 over TopoNet on OpenLane-V2 subset-A by combining geometric distance and lane-query similarity, including a no-retraining insertion mode (Fu et al., 2024, NeurIPS, "TopoLogic"). This suggests a publishable contribution needs to beat simple geometry-aware baselines, not just add a semantic branch.

Recent OpenLane-V2 work is moving fast. Topo2D reports OLS 44.5, DET_l 29.1, DET_t 50.6, TOP_ll 22.3, TOP_lt 26.2 by injecting 2D lane priors into 3D lane and topology queries. TopoMaskV2 reports around OLS 49.9, DET_l 34.5, DET_t 53.8, TOP_ll 25.7, TOP_lt 36.7 on an OpenLane-V2 benchmark table. T2SG/TopoFormer claims OLS 46.3 by explicit traffic topology scene graphs. The implication: OpenLane-V2-only "traffic element topology" is probably incremental unless the method changes the benchmark or demonstrates transfer to BEV detection.

LaneGAP is not directly comparable to OpenLane-V2 traffic-element topology. The ECCV 2024 entry is lane graph/path modeling on nuScenes and Argoverse2; the public abstract says it outperforms TopoNet by 1.6 mIoU on OpenLane-V2, but I did not find primary-source OLS / DET_t / TOP_lt numbers. A careful report should not force LaneGAP into the OpenLane-V2 traffic-element metric table.

Online HD-map BEV methods are mature but mostly static-map centric. MapTR reports nuScenes vector map mAP 50.0 with R50/24ep and 59.3 with R50/110ep; MapTRv2 reports 61.4 mAP with R50/24ep and 68.7 mAP with R50/110ep, plus 73.4 mAP with V2-99/110ep. Camera+LiDAR MapTR-tiny reports 62.7 mAP but only 6.0 FPS in the repo table. These methods are strong baselines for lanes/dividers/crossings/boundaries, not traffic-light/sign grounding.

StreamMapNet is important less for headline accuracy and more for benchmark critique: it argues common online-HD-map protocols on nuScenes/AV2 contain temporal/evaluation bias. Use it as a "don't overclaim map mAP" citation. MapEX is a strong prior-conditioning baseline: WACV 2025 reports that encoding existing maps into query tokens improves over MapTRv2 by 38% under noisy maps and by 8% or 16% over contemporary SOTA depending on source version. This makes "prior map conditioning" crowded too.

SD/HD map priors are already a real subfield. SMERF uses OpenStreetMap SD maps and reports on OpenLane-V2 subset-A: baseline OLS 30.2 to 34.8 with SMERF, TopoNet 34.5 to 39.4 with SMERF; on a geographically disjoint split, baseline OLS 16.9 to 22.1 and TopoNet 21.7 to 23.4. P-MapNet reports SDMap prior gains up to +18.73 mIoU and +8.50 mAP, and with LiDAR+camera on nuScenes reports 120m x 60m mIoU 49.50 to 61.77 over HDMapNet. PriorMapNet claims SOTA on nuScenes/AV2 by fitted position/structure priors and BEV feature priors, but its arXiv abstract still said code would be released, so treat reproducibility as weaker. TopoSD and SEPT further crowd SD-map-to-BEV fusion: TopoSD claims +6.7 mAP and +9.1 topology metric gains; SEPT claims substantial OpenLane-V2 gains by hybrid raster/vector SD-map fusion plus intersection-aware keypoint detection.

Multi-task/foundation BEV: UniAD integrates tracking, map, motion, occupancy, and planning, not traffic lights/signs as first-class metric 3D elements. Its repo reports stage-2 UniAD-B R101: tracking AMOTA 0.380, map IoU-lane 0.314, motion minADE 0.794, occupancy IoU-n 64.0, planning avg collision 0.29. BEVerse similarly unifies detection, map segmentation, motion, and VPQ; BEVerse-Small reports mAP 35.2, NDS 49.5, map IoU 51.7, motion IoU 40.9, VPQ 36.1. PETRv2 supports 3D detection, BEV segmentation, and 3D lane detection through task-specific queries; it does not solve traffic-light/sign-to-lane grounding. These are good architectural baselines, but not proof that semantic traffic elements are already integrated into BEV detection.

Q2: Is the claimed gap really open?

Contrarian answer: "3D traffic elements" alone is not open. ZOD provides 2D/3D object annotations up to 245 m, 9-DOF 3D boxes for point-cloud-visible objects, traffic signs, traffic signals, traffic beacons, and 446k traffic sign instances over 156 classes. aiMotive provides temporally consistent 3D traffic-light/sign boxes effective to 200 m, generated from RGB 2D boxes plus GNSS/INS without LiDAR. Therefore, a paper pitched as "first long-range 3D traffic-light/sign perception" is false or at least dangerously overstated.

The open part is integration: no primary source I found combines 200m-class 3D traffic elements, lane-topology grounding, object-level BEV 3D detection, and heterogeneous wide+tele camera fusion as one benchmarked task. OpenLane-V2 grounds 2D traffic elements to lanes but not metric 3D traffic-light/sign boxes at ZOD/aiMotive range. ZOD/aiMotive give 3D traffic elements but not a standard OpenLane-V2-style lane-control graph plus BEV object-detection improvement protocol. UniAD/BEVerse/PETRv2 give multi-task BEV but not semantically grounded traffic control objects. That is the real gap.

Concrete contribution that looks publishable: build a benchmark/task called something like "BEV-Grounded Traffic Context for 3D Detection," with inputs from nuScenes+map/OpenLane-V2 for lane-map topology, ZOD/aiMotive for 3D traffic elements, optionally AV2/MAN TruckScenes for long-range and modality diversity. Evaluate not just traffic-element AP, but (1) 3D traffic-element localization/class/state, (2) lane-control assignment in BEV, (3) object-to-context grounding such as vehicles governed by a signal/sign/lane, and (4) delta in BEV 3D detection or prediction for context-sensitive cases. Without item 4, reviewers may see it as a dataset/annotation paper, not a BEV detection contribution.

Closed/crowded pieces: SD-map priors for lane topology, online vector HD mapping, OpenLane-V2 traffic-element topology, and generic multi-task BEV. Open pieces: metric 3D traffic-control elements tied to BEV object detection, long-range tele-camera evidence fused with LiDAR geometry, cross-dataset training/evaluation, and robustness to missing/incorrect priors.

Q3: Synergy with the project thesis.

This strengthens the heterogeneous-rig thesis if framed as long-range context amplification, not as a separate semantic-perception product. The front tele H60 camera is naturally justified by distant traffic lights/signs; the wide H120 camera keeps intersection context; LiDAR provides metric anchoring; sibling image-space traffic-light/sign perception can supply high-resolution semantic proposals. That is a coherent story: "heterogeneous cameras are not a nuisance to normalize away; they are a sensor design for BEV context."

It dilutes the core thesis if it becomes another OpenLane-V2 topology paper or a MapTR/SMERF add-on. The project's strongest differentiator is not "we use semantics in BEV"; many papers do. It is "tele-read distant traffic-control elements, LiDAR/BEV-ground them, and show they improve object-level BEV scene understanding under long-range or intersection cases."

Top-CV strategy: split unless the benchmark and results are exceptionally clean. Paper A: core heterogeneous camera+LiDAR BEV detection/fusion, target CVPR/ICCV/ECCV main or ICRA/IROS if robotics framing dominates. Paper B: BEV-grounded traffic-control context benchmark/model, target CVPR/ICCV/ECCV main if there is a released benchmark and strong cross-dataset results; otherwise NeurIPS Datasets & Benchmarks, CVPR WAD/Autonomous Driving workshop, or ICCV/ECCV workshop first. Combining both into one top-CV paper risks reviewer confusion: too many axes, too many datasets, and difficult attribution of gains.

Dataset verdict: nuScenes+map is good for initial map/detection plumbing but weak for 3D traffic-control elements. OpenLane-V2 is best for lane-traffic topology but only closes the 2D/graph part. AV2 is useful for map diversity and long-range mapping. ZOD and aiMotive are the strongest evidence that 3D signs/lights are not novel by themselves. MAN TruckScenes is useful for long-range, multimodal, non-passenger-car generalization, with 747 scenes, 4 cameras, 6 lidars, 6 radars, 27 object classes, 15 attributes, and boxes beyond 230 m, but it is truck/highway/terminal-biased and not a direct traffic-light benchmark.

Strengthen-vs-dilute verdict: strengthen, if the paper claim is "contextual BEV improves 3D scene understanding in long-range heterogeneous sensing." Dilute, if the claim is "we add traffic signs/lights to BEV."

## Sources

OpenLane-V2 — Wang et al., 2023, NeurIPS D&B (https://arxiv.org/abs/2304.10440); repo (https://github.com/OpenDriveLab/OpenLane-V2)
TopoNet — Li et al., 2023 (https://github.com/OpenDriveLab/TopoNet)
TopoMLP — Wu et al., 2024, ICLR (https://github.com/wudongming97/TopoMLP)
TopoLogic — Fu et al., 2024, NeurIPS (https://arxiv.org/abs/2405.14747)
Topo2D — Li et al., 2024 (https://github.com/homothetic/Topo2D)
TopoMaskV2 — Kalfaoglu et al., 2024 (https://arxiv.org/abs/2409.11325)
T2SG — Lv et al., 2025, CVPR (https://arxiv.org/abs/2411.18894)
MapTR — Liao et al., 2023, ICLR (https://github.com/hustvl/MapTR)
MapTRv2 — Liao et al., 2024, IJCV (https://arxiv.org/abs/2308.05736)
StreamMapNet — Yuan et al., 2024, WACV (https://arxiv.org/abs/2308.12570)
MapEX — Sun et al., 2025, WACV (https://arxiv.org/abs/2311.10517)
SMERF — Luo et al., 2024, ICRA (https://github.com/NVlabs/SMERF)
P-MapNet — Jiang et al., 2024, RA-L (https://github.com/jike5/P-MapNet)
PriorMapNet — Wang et al., 2024 (https://arxiv.org/abs/2408.08802)
TopoSD — Yang et al., 2024 (https://arxiv.org/abs/2411.14751)
SEPT — Pei et al., 2025 (https://arxiv.org/abs/2505.12246)
UniAD — Hu et al., 2023, CVPR (https://github.com/OpenDriveLab/UniAD)
BEVerse — Zhang et al., 2022 (https://github.com/zhangyp15/BEVerse)
PETRv2 — Liu et al., 2023, ICCV (https://arxiv.org/abs/2206.01256)
ZOD — Alibeigi et al., 2023, ICCV (https://arxiv.org/abs/2305.02008); annotations (https://zod.zenseact.com/annotations/)
Accurate Automatic 3D Annotation of Traffic Lights and Signs — Kunsági-Máté et al., 2024, ECCV VCAD Workshop (https://arxiv.org/abs/2409.12620)
aiMotive 3D Traffic Light and Sign Dataset — aiMotive/Kaggle, 2024 (https://www.kaggle.com/datasets/tamasmatuszka/aimotive-3d-traffic-light-and-sign-dataset)
MAN TruckScenes — Fent et al., 2024, NeurIPS D&B (https://papers.nips.cc/paper_files/paper/2024/hash/71ac06f0f8450e7d49063c7bfb3257c2-Abstract-Datasets_and_Benchmarks_Track.html)

## Open questions / contested points

Whether traffic-light/sign semantics measurably improve BEV 3D object detection is not settled. Existing work proves gains for lane/topology/map perception, not necessarily for nuScenes-style NDS/mAP object detection.

OpenLane-V2 traffic elements are not equivalent to ZOD/aiMotive 3D traffic-control objects. Reports should avoid implying OpenLane-V2 already solves metric 3D traffic-light/sign grounding, but also avoid claiming 3D traffic elements are new.

Map-prior methods disagree on how much prior information is fair: SD maps, noisy HD maps, historical neural priors, and exact existing-map tokens are different assumptions. Benchmark design must separate "better perception" from "more privileged prior."

Long-range claims need distance-stratified metrics. A single AP/OLS number can hide that improvements come from near-field lanes or large signs.

The heterogeneous wide+tele thesis needs ablations: wide-only, tele-only, wide+tele, LiDAR-only grounding, image-space proposal + BEV grounding, and failure under calibration noise. Without that, reviewers can argue the benefit comes from more pixels, not the proposed contextual BEV fusion.

A single top-CV paper combining heterogeneous rig, LiDAR fusion, traffic-control grounding, SD/HD priors, and new benchmark is high risk. The cleaner route is benchmark/context paper first, then integrate into the project's BEV detector paper once the gains are proven.
