# Codex validation stream (gpt-5.5, --effort high) — verbatim

> Falsification-biased validation. Returned 2026-05-25 (~15.6 min runtime). Verbatim — integration + conflict-flagging in `synthesis.md`. Most balanced of the three streams.

## Findings
G1 — PARTIALLY-CLOSED. The exact "ego-vehicle BEV 3D object detection with an overlapping wide+tele front pair" claim still looks open narrowly, but the broader heterogeneous-camera claim is no longer safe. CoIn3D explicitly targets cross-configuration multi-camera 3D detection with different intrinsics, extrinsics, and array layouts, evaluated across BEVDepth/BEVFormer/PETR on nuScenes/Waymo/Lyft and accepted to CVPR 2026 (Kuang et al., 2026, CVPR, "CoIn3D"). "Benchmarking Multi-View BEV Object Detection with Mixed Pinhole and Fisheye Cameras" directly attacks mixed camera models for BEV object detection, but not wide+tele overlap (Liu and Shen, 2026, ICRA). TruckDrive is the biggest encroachment: 11 8MP surround cameras "with varying focal lengths," long-range multimodal 3D labels to 400 m, and benchmark claims that current models fail beyond 150 m (Ghilotti et al., 2026, arXiv, "TruckDrive"). If the paper claim is kept, phrase it as "overlapping mixed-FOV wide+tele front-pair BEV detection," not generic heterogeneous cameras.

G2 — CONFIRMED-OPEN, with adjacent work. I found 3D traffic-light/sign annotation sources and map/topology work, but not a paper that injects 3D traffic light/sign elements into BEV and shows a measurable 3D object-detection gain. aiMotive gives 3D traffic-light/sign boxes to 200 m from RGB 2D boxes + GNSS/INS without LiDAR (Kunsági-Máté et al., 2024/2025, ECCV VCAD). ZOD has traffic-sign/traffic-signal object annotations with conditional 9-DOF boxes when visible in point cloud range up to 245 m (Zenseact, 2023, ICCV/ZOD docs). OpenLane-V2 uses traffic elements for lane topology, not object-detection NDS/mAP. BEVMap improves nuScenes 3D detection using HD-map features, but the map features shown are drivable area, stop lines, walkways, and crosswalks, not 3D traffic light/sign semantics.

G3 — CONFIRMED-OPEN. I did not find a published nuScenes-style result where traffic-light/sign semantics improve 3D object-detection NDS/mAP. The closest disconfirming evidence is BEVMap: BEVDet NDS 0.377 → 0.395 and BEVDepth-without-LiDAR-supervision NDS 0.396 → 0.408 by fusing map information (Chang et al., 2024, WACV, "BEVMap"). That is map-aware BEV detection, not traffic-light/sign semantic grounding. OpenLane-V2 evaluates topology/HD-map reasoning, not nuScenes object-detection NDS/mAP.

G4 — PARTIALLY-CLOSED. Long-range camera-only is definitely "active but no longer empty": Far3D reports surround-view 3D detection over a 150 m range on Argoverse 2 (Jiang et al., 2023, arXiv, "Far3D"). Long-range multimodal datasets are also moving fast: TruckDrive has 3D detection labels to 400 m and claims 31% to 99% drops beyond 150 m for current models. However, efficient camera-LiDAR long-range fusion is not yet as crowded as short-range nuScenes fusion; many BEVFusion/TransFusion-style papers report nuScenes-scale ranges around 50–55 m. The niche should be "efficient long-range camera-LiDAR fusion with range-adaptive representation," but it must acknowledge TruckDrive and Waymo-style long-range LiDAR work.

G5 — PARTIALLY-CLOSED. The statement "mainstream LSS/query BEV assumes homogeneous rigs" is only partly true. LSS explicitly says "arbitrary camera rigs" in the title, and query methods use intrinsics/extrinsics. What is still fair: most flagship benchmarks and configs are tuned to uniform or fixed public rigs such as nuScenes/Waymo, not overlapping wide+tele mixed-FOV front pairs. CoIn3D and the 2026 mixed pinhole/fisheye benchmark directly reduce the novelty room for "heterogeneous-camera-model BEV" as a broad claim.

C1 — PARTIALLY-VERIFIED. Capability is verified: UniSim renders camera and LiDAR from new viewpoints with modified actors; NeuRAD models camera and LiDAR sensors and supports ego/actor pose changes; Street Gaussians/SplatAD-style 3DGS methods render novel driving views. Limitation is also broadly verified: the EUVS benchmark reports that current driving-scene NVS methods overfit training views and degrade under large extrapolated view changes; GGS states prior generalizable 3DGS methods are limited to views very close to source views. The exact "tele view is a super-resolution prior for unresolved far small objects" wording is a defensible inference from NVS/extrapolation limits, but I did not find a primary source stating that exact tele-camera failure mode.

C2 — VERIFIED. aiMotive arXiv:2409.12620 states the method generates temporally consistent 3D traffic-light/sign boxes effective up to 200 m, using RGB images with 2D boxes plus GNSS/INS, and no LiDAR point cloud data.

D1 — PARTIALLY-CORRECT. ZOD is CC BY-SA, has TrafficSign and TrafficSignal static object classes, TrafficSign has 156 granular classes, and object annotations can include 9-DOF boxes up to 245 m. But "all sign/light instances are 9-DOF" is not guaranteed by the docs. The docs say all objects get 2D boxes, and "if the object is also present in the point cloud" it also gets a 9-DOF 3D box. So the precise claim is conditional 9-DOF for sign/signal objects present in point-cloud range, plus 2D/image traffic-sign class annotations.

D2 — PARTIALLY-CORRECT. nuScenes lacks 3D traffic-light/sign object boxes in the detection taxonomy; traffic lights/signs appear only in background/semantic-map style categories, not as detection boxes. Waymo does have 3D sign boxes, but sign subtype is unspecified; it does not list traffic lights as 3D boxes in the 3D labeling spec, though semantic segmentation includes traffic light. Argoverse 2 provides HD-map/lane-level geometry, not 3D traffic-light object boxes. OpenLane-V2 traffic elements are 2D front-view boxes plus semantic attributes and lane-topology relations.

D3 — PARTIALLY-CORRECT. Releasing derivative annotation layers is accepted practice: OpenLane-V2 is built on nuScenes and Argoverse 2 and distributed under CC BY-NC-SA 4.0; OpenOccupancy extends nuScenes with dense semantic occupancy annotations. But the license statement is not uniform: Occ3D's supplement says Occ3D data is MIT while also acknowledging original nuScenes CC BY-NC-SA restrictions. A careful release should preserve upstream terms explicitly rather than assuming all derivative layers inherit exactly the same license label.

D4 — REAL, AND THEY ENCROACH. CoIn3D, TruckDrive, AsyncBEV, and "Benchmarking Multi-View BEV Object Detection with Mixed Pinhole and Fisheye Cameras" are real 2026 arXiv papers. CoIn3D encroaches hard on G5 and broadly on G1. TruckDrive encroaches on G1/G4/G5 via varying focal lengths and long-range multimodal detection, though it is dataset-centric and highway/truck-focused. AsyncBEV is about asynchronous LiDAR/camera BEV fusion, not heterogeneous cameras. The mixed pinhole/fisheye benchmark directly encroaches on heterogeneous-camera-model BEV detection, but not wide+tele overlap.

Deployment reality. Treat TensorRT/Orin claims as a separate engineering track. NVIDIA TensorRT's ONNX path requires supported operators or custom plugins; BEVFormer/BEVDet TensorRT exists mainly as third-party deployment work with custom TensorRT ops, not as a universal official path. Query-transformer, deformable-attention, temporal, and custom BEV pooling ops should be assumed non-trivial to export until proven with an actual engine on Orin.

## Sources
CoIn3D — Kuang et al., 2026, CVPR/arXiv (https://arxiv.org/abs/2603.05042)
TruckDrive — Ghilotti et al., 2026, arXiv (https://arxiv.org/abs/2603.02413)
AsyncBEV — Wang, Caesar, Nan, Kooij, 2026, arXiv (https://arxiv.org/abs/2601.12994)
Benchmarking Multi-View BEV with Mixed Pinhole and Fisheye Cameras — Liu and Shen, 2026, ICRA/arXiv (https://arxiv.org/abs/2603.27818)
Far3D — Jiang et al., 2023, arXiv (https://arxiv.org/abs/2308.09616)
BEVMap: Map-Aware BEV Modeling for 3D Perception — Chang et al., 2024, WACV (openaccess WACV2024)
OpenLane-V2 — Wang et al., 2023, NeurIPS D&B (https://arxiv.org/abs/2304.10440)
Accurate Automatic 3D Annotation of Traffic Lights and Signs — Kunsági-Máté et al., 2024/2025, ECCV VCAD (https://arxiv.org/abs/2409.12620)
ZOD — Alibeigi et al., 2023, ICCV (https://arxiv.org/abs/2305.02008, https://zod.zenseact.com/annotations/)
nuScenes — Caesar et al., 2020 (https://www.nuscenes.org/object-detection)
Waymo Open Dataset — Sun et al., 2020 (labeling spec)
Argoverse 2 — Wilson et al., 2023 (https://www.argoverse.org/av2.html)
OpenOccupancy — Wang et al., 2023 (https://arxiv.org/abs/2303.03991)
Occ3D — Tian et al., 2023 (https://arxiv.org/abs/2304.14365)
UniSim — Yang et al., 2023, CVPR
NeuRAD — Tonderski et al., 2024, CVPR (https://arxiv.org/abs/2311.15260)
Street Gaussians — Yan et al., 2024 (https://arxiv.org/abs/2401.01339)
Extrapolated Urban View Synthesis (EUVS) Benchmark — Han et al., 2025, ICCV/NVIDIA AVG
GGS: Generalizable Gaussian Splatting for Lane Switching — Zhang et al., 2024 (https://arxiv.org/abs/2409.02382)
NVIDIA TensorRT docs; turingmotors/BEVFormer_tensorrt

## Open questions / contested points
The most dangerous novelty wording is "heterogeneous BEV is open." It is no longer open at that granularity after CoIn3D and the mixed pinhole/fisheye benchmark. The defensible gap is much narrower: overlapping wide+tele ego front pair, mixed focal length/FOV, object detection, preferably with LiDAR supervision and long-range effects.

ZOD's traffic sign/light 3D coverage needs SDK-level audit before relying on it as a benchmark base. The docs imply conditional 9-DOF boxes for objects present in point cloud; they do not prove every fine-grained sign instance and every TrafficSignal has a 9-DOF metric box.

The traffic-light/sign semantics → object-detection improvement claim remains open from what I found, but proving the negative is fragile. Search should be repeated against 2025–2026 map-aware BEV, scene-graph BEV, road-scene-map, and VLM-AD papers before submission.

The neural re-simulation "tele synthesis" limitation is scientifically plausible but should be hedged as extrapolated NVS/super-resolution behavior unless a paper explicitly measures novel focal-length tele rendering of unresolved far objects.

Derivative dataset licensing is accepted in practice, but not clean. nuScenes derived data remains subject to nuScenes terms; Occ3D's MIT annotation-layer claim and upstream NC-SA terms should be treated as a legal/redistribution risk, not a solved precedent.
