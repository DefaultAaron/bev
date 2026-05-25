# CC extension-gap stream — build-on-baselines + validate each

Main-session (Claude) stream. For each anchor work (accepted as baseline), proposed extensions aligned with our assets, each VALIDATED (falsify). Web-grounded May 2026. The field is moving very fast (many 2026 works) — most "obvious" extensions are already partially closed; the durable ones are narrow intersections.

## A — extend CoIn3D (config-invariant MC3D)
- **A1. Intra-rig overlapping wide+tele complementarity for detection** (not cross-config transfer): CONFIRMED-OPEN (narrow). CoIn3D = cross-config generalization; mixed-pinhole/fisheye = different models but not wide+tele overlap exploited for near-context/far-detection within ONE rig. Aligns: wide+tele rig. Top-venue: only if it shows a mechanism (overlap-aware allocation) beyond "more pixels." Feasible on open data via crop/refocalize + Geo-EVS-style synthesis.
- **A2. Calibration-UNCERTAINTY-aware BEV under heterogeneous rig**: PARTIALLY-CLOSED — crowded. **UncertainBEV** (roadside, models extrinsic-calibration uncertainty), **GraphBEV** (arXiv 2403.11848, robust BEV feature alignment under calibration noise), calibration-free CFT (2210.17252), covariance-propagation methods. Our pending-extrinsic-rotation angle is real but risks being UncertainBEV/GraphBEV incremental. → only as a P1 ablation axis, not a headline.

## B — extend TruckDrive (long-range 400m dataset, models fail >150m)
- **B1. Range-adaptive camera-LiDAR long-range detector (BEV) closing the >150m drop**: PARTIALLY-OPEN. Neighbors: **SpotNet** (arXiv 2405.15843, image-centric, LiDAR-anchored long-range — very close to "tele + LiDAR"), "Towards Long-Range 3D Detection" (2310.04800, range-adaptive NMS + late fusion, camera preferred beyond range), "Range Adaptation for 3D Detection" (1909.12249, far→near adaptation in BEV). The specific "range-adaptive BEV *resolution* + tele-exploiting + camera-LiDAR *handoff*" combo not cleanly found → narrow-open, but heavily surrounded. Aligns: long-range + tele + LiDAR. Top-venue: needs a distinct mechanism vs SpotNet/late-fusion.

## C — extend mixed-pinhole/fisheye benchmark
- **C1. Overlapping wide+tele complementarity (vs pinhole+fisheye)** = same as A1. Narrow-open; the wide+tele *overlap-for-long-range* specificity is the only daylight.

## D — extend BEVMap/SOGDet (context → detection gain) — our G2/G3, highest-value/riskiest
- **D1. Dynamic traffic-control-element STATE + relevance context → 3D object-detection gain**: CONFIRMED-OPEN but **increasingly surrounded**. BEVMap (map context, BEVDet NDS 0.377→0.395), SOGDet (occupancy context), and now **GraphRelate3D** (arXiv 2405.06782, inter-object *relationship graphs* → context-dependent 3D detection, improves PV-RCNN on KITTI), Collaborative Dynamic 3D Scene Graphs, KLDrive (knowledge-graph 3D reasoning, 2026). → "context/relational reasoning improves detection" is now a populated theme. The *specific* untouched thing = **traffic-control-element state (red/green) + lane-relevance grounding improving detection of governed/occluded/stopped objects**. Aligns: traffic context + LiDAR-GT + tele. Top-venue: only if it beats map/occupancy/relational-context baselines AND shows the *traffic-control-specific* signal is non-redundant. RISK (gemini/codex earlier): may not yield a detection gain at all. → must pilot before committing.

## E — extend NeuRAD/3DGS + EUVS (NVS extrapolation degrades)
- **E1. Sensor-realistic heterogeneous wide+tele re-sim benchmark + held-out real-camera fidelity protocol**: SUBSTANTIALLY-CLOSED. Strong encroachment:
  - **Geo-EVS** (arXiv 2604.07250, 2026, "Geometry-Conditioned Extrapolative View Synthesis") — explicitly **"generate standardized virtual views beyond native camera layouts → reorganize training data into a SHARED CAMERA SPACE across HETEROGENEOUS VEHICLES."** This is almost exactly our P0 synthesis-benchmark premise.
  - **WayveScenes101** (arXiv 2407.08280) — NVS benchmark with **held-out off-axis camera views** = our "held-out real-camera validation" already exists as a protocol.
  - **XLD** (arXiv 2406.18360) — cross-lane multicamera NVS benchmark; **Para-Lane** (2502.15635) — multi-lane NVS dataset.
  - → Our P0 "synthesize wide+tele rig + held-out validation" is **heavily anticipated**. A novel benchmark must add something Geo-EVS/WayveScenes101/XLD lack (e.g., wide+tele *focal-change* synthesis + downstream-detection fidelity, not just image NVS). Weakens P0 as a standalone novelty.

## F — extend aiMotive auto-3D-labels
- **F1. Lift auto 3D traffic-element labels into BEV detection-time context** = D1's label source. **F2. Independently validate/improve aiMotive accuracy** = useful but small. Tied to D.

## Ranking (surviving CONFIRMED-OPEN, by publishability × alignment × feasibility)
1. **D1 — traffic-control-element state/relevance → detection gain** (narrowest-open, highest value, RISKY + surrounded; pilot first).
2. **A1/C1 — intra-rig overlapping wide+tele complementarity for detection** (narrow-open; needs mechanism beyond "more pixels"; aligns best with our unique rig).
3. **B1 — range-adaptive camera-LiDAR long-range** (narrow-open, surrounded by SpotNet/late-fusion).
- A2 (calib-uncertainty) → ablation only. E1 (NVS benchmark) → substantially closed (Geo-EVS/WayveScenes101). F → support role.

## Sources
- GraphBEV — 2024 (arXiv 2403.11848); UncertainBEV — 2025 (ScienceDirect); Multi-Camera Calibration-Free BEV — 2022 (arXiv 2210.17252)
- SpotNet — 2024 (arXiv 2405.15843); Towards Long-Range 3D Detection — 2023 (arXiv 2310.04800); Range Adaptation for 3D Detection — 2019 (arXiv 1909.12249)
- GraphRelate3D — 2024 (arXiv 2405.06782); KLDrive — 2026 (arXiv 2603.21029)
- BEVMap — WACV 2024; SOGDet — 2023 (arXiv 2308.13794)
- Geo-EVS — 2026 (arXiv 2604.07250); WayveScenes101 — 2024 (arXiv 2407.08280); XLD — 2024 (arXiv 2406.18360); Para-Lane — 2025 (arXiv 2502.15635)
- aiMotive — 2024 (arXiv 2409.12620)

## Open questions / contested points
1. **The whole space is densifying fast (2026)** — most extensions are narrow intersections, not blue ocean. The durable contributions are precise: (i) traffic-control-STATE context → detection gain, (ii) overlapping wide+tele complementarity FOR long-range. Both need the "mechanism beyond more-pixels / beyond static-context" proof.
2. **P0 benchmark novelty is now weak** (Geo-EVS/WayveScenes101/XLD) — reposition P0 as a *downstream-detection-fidelity-validated wide+tele focal-change* benchmark, or drop P0 as a standalone and fold into P1.
3. **D1 remains a bet that might not work** — pilot (does traffic-control context beat map/occupancy/relational context on detection?) is mandatory before commitment.
4. Need codex/gemini to confirm whether any 2026 work already does traffic-control-STATE-conditioned detection or wide+tele-overlap detection specifically.
