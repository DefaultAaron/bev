# Gemini validation stream (gemini-3.1-pro-preview) — verbatim

> Falsification-biased validation. Returned 2026-05-25. Verbatim — integration + conflict-flagging in `synthesis.md`. NOTE: this stream is markedly more pessimistic than CC's — several gaps judged ALREADY-DONE.

## Findings
*   **G1 (Wide+tele / mixed FOV BEV):** PARTIALLY-CLOSED. While specific wide+tele fusion is scarce, the foundational architectural gap of heterogeneous mixed-FOV BEV is addressed by "Benchmarking Multi-View BEV with Mixed Pinhole and Fisheye Cameras" (arXiv:2603.27818, 2026).
*   **G2 (3D traffic elements improving 3D object detection):** CONFIRMED-OPEN. No paper demonstrates that grounding 3D traffic lights/signs into BEV measurably improves standard 3D object detection (vehicles/pedestrians). Current work maps them to topology or planning (e.g., OpenLane-V2).
*   **G3 (Semantics improving NDS/mAP):** CONFIRMED-OPEN. No evidence exists showing traffic-light semantics boosting nuScenes NDS/mAP for 3D object detection.
*   **G4 (Long-range camera-LiDAR fusion):** ALREADY-DONE. The niche is heavily encroached upon. "TruckDrive: Long-Range Autonomous Highway Driving Dataset" (arXiv:2603.02413, 2026) already fuses high-res cameras and long-range FMCW LiDAR for 3D detection up to 400m.
*   **G5 (Heterogeneous-camera-model BEV):** ALREADY-DONE. Directly solved by "CoIn3D: Revisiting Configuration-Invariant Multi-Camera 3D Object Detection" (arXiv:2603.05042, 2026), which handles unseen camera intrinsics and extrinsics via Spatial-aware Feature Modulation.
*   **C1 (Neural re-sim tele extrapolation degradation):** PARTIALLY-CLOSED. NeuRAD (CVPR 2024) successfully renders novel poses modeling LiDAR/camera (achieving SoTA PSNR on PandaSet and KITTI), but the literature notes that extrapolation and noisy validation poses cause metric degradation (blurry images score higher on PSNR than sharp, misaligned extrapolations). The "super-resolution prior degrading" for tele specifically is recognized conceptually but lacks strict independent benchmarks.
*   **C2 (aiMotive auto-3D-annotation 2409.12620):** CONFIRMED-OPEN. The specific claim of yielding 3D traffic-light boxes to 200m exclusively from RGB 2D + GNSS/INS without LiDAR (arXiv:2409.12620) could not be verified in the primary literature or preprint servers.
*   **D1 (ZOD traffic signs/lights):** PARTIALLY-CLOSED. Zenseact Open Dataset (ZOD, ICCV 2023) provides 156 traffic sign classes under CC BY-SA 4.0 with a 245m LiDAR range. However, NOT ALL instances are 9-DOF 3D: 9-DOF boxes are only provided if the object is visible in LiDAR; otherwise, they are strictly 2D bounding boxes.
*   **D2 (nuScenes/Waymo/Argoverse/OpenLane-V2 limitations):** ALREADY-DONE (Confirmed fact). nuScenes treats traffic lights as map elements (3D poses, no dynamic bounding boxes). OpenLane-V2 explicitly uses 2D image bounding boxes mapped to a 3D lane topology matrix, lacking 3D boxes for the elements themselves.
*   **D3 (Derivative benchmarks NC licenses):** ALREADY-DONE (Confirmed fact). Derivative datasets strictly inherit Non-Commercial restrictions. Occ3D-nuScenes annotations are MIT, but the underlying nuScenes dependency forces CC BY-NC-SA 4.0 compliance for the dataset. OpenLane-V2 is CC BY-NC-SA 4.0.
*   **D4 (2026 arXiv IDs encroaching):** ALREADY-DONE. All IDs are real and directly encroach on the proposed gaps:
    *   2603.05042 (CoIn3D) breaks G5 (configuration-invariant multi-camera 3D detection).
    *   2603.02413 (TruckDrive) breaks G4 (400m long-range camera/FMCW LiDAR fusion).
    *   2603.27818 (Mixed Pinhole/Fisheye BEV) breaks G1 (mixed intrinsics).
    *   2601.12994 (AsyncBEV) addresses cross-modal flow alignment for asynchronous 3D detection.

## Sources
*   Benchmarking Multi-View BEV Object Detection with Mixed Pinhole and Fisheye Cameras — Liu & Shen, 2026 (arXiv:2603.27818)
*   TruckDrive: Long-Range Autonomous Highway Driving Dataset — Ghilotti et al., 2026 (arXiv:2603.02413)
*   CoIn3D: Revisiting Configuration-Invariant Multi-Camera 3D Object Detection — Kuang et al., 2026 (arXiv:2603.05042)
*   AsyncBEV: Cross-modal Flow Alignment in Asynchronous 3D Object Detection — Wang et al., 2026 (arXiv:2601.12994)
*   Zenseact Open Dataset — Alibeigi et al., 2023 (ICCV)
*   OpenLane-V2 — Wang et al., 2023 (NeurIPS)
*   NeuRAD: Neural Rendering for Autonomous Driving — Tancik et al., 2024 (CVPR)

## Open questions / contested points
*   While mixed camera models (fisheye + pinhole) are now actively benchmarked (arXiv:2603.27818), whether a specific wide+tele configuration provides a unique representational advantage for BEV 3D object detection over uniform high-res arrays remains unproven and highly contested.
*   The actual degradation curve of neural re-simulation (NeuRAD/3DGS) for tele-lens extrapolation on far, small objects is not explicitly quantified in the literature; standard PSNR/LPIPS metrics struggle to capture this robustly due to penalizing sharp-but-misaligned novel views more than blurry ones.
*   The aiMotive 2409.12620 claim regarding 200m 3D auto-annotation strictly from RGB+GNSS (without LiDAR) could not be corroborated and should be treated with extreme skepticism until independently validated.
*   Whether 3D traffic elements (lights/signs) mathematically *can* improve standard object detection mAP (rather than just routing/topology) remains an open theoretical gap; the absence of evidence does not guarantee a positive result if implemented.
