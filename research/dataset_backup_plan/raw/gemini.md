# Gemini research stream (gemini-3.1-pro-preview) — verbatim

> Independent stream for the 3-way protocol. Returned 2026-05-25. Verbatim — integration + conflict-flagging happens in `synthesis.md`, not here. Research-stage framing (not 4090/Orin-gated).

## Findings
- **Merging Open Datasets:** "Universal" 3D detection architectures solve multi-dataset merging via data-level normalization and semantic query adaptation. Uni3D (CVPR 2023) standardizes point cloud densities across disparate LiDAR sensors, while Detection Hub (CVPR 2023) uses language embeddings (e.g., CLIP) to unify conflicting label taxonomies. Uni3DETR (NeurIPS 2023) unifies indoor and outdoor scales via decoupled IoU loss. NuScenes, Waymo, and AV2 can be computationally merged, but intrinsic structural sparsity and label mapping must be aggressively harmonized.
- **Synthesizing Heterogeneous Rig:** Image-level refocalization (crop/upsample) will face fatal reviewer objections due to missing optical compression and MTF (Modulation Transfer Function) degradation. Full simulators (CARLA) face fatal sim-to-real gap objections. Neural re-simulation is the most viable path. NeRF baselines like UniSim (CVPR 2023) and NeuRAD (CVPR 2024) simulate joint Camera/LiDAR with ~24-26 PSNR on Waymo but struggle with real-time rendering. 3DGS-based methods drastically improve fidelity: Street Gaussians (ECCV 2024) hits ~29.1 PSNR, and OmniRe (ICLR 2025) pushes to ~34.6 PSNR. SplatAD (CVPR 2025) enables native 3DGS LiDAR rendering 10x faster than NeuRAD.
- **3D Traffic-Element Labels:** Waymo and nuScenes lack 3D traffic light bounding boxes (providing only 2D boxes or semantic points). Argoverse 2 embeds lights solely in HD maps. ZOD (Zenseact Open Dataset) is the outlier, providing human-verified 9-DOF 3D boxes for traffic signs (156 classes) and lights up to 245 meters. For datasets lacking these, "Accurate Automatic 3D Annotation of Traffic Lights and Signs for Autonomous Driving" (arXiv 2409.12620, 2024) demonstrates an automated LiDAR-free pipeline that triangulates 2D detections across frames using GNSS/INS, yielding accurate 3D boxes up to 200m (released as the aiMotive dataset).
- **Verdict & License Precedent:** The most defensible backup plan for a top-tier venue is **Neural-Resimulation (3DGS) combined with ZOD or auto-labeled (aiMotive-style) 3D elements**. Reviewers will reject simple image cropping and full simulation. For licensing, open-source benchmark derivatives (like Occ3D-nuScenes and nuScenes-Occupancy) use an accepted NC-derivative model: the code/labels are MIT/Apache, but the dataset inherits the base CC BY-NC-SA 4.0 license, which is standard and fully acceptable for CVPR/ICCV release.

## Sources
- Uni3D: A Unified Baseline for Multi-Dataset 3D Object Detection — Zhang et al., 2023 (CVPR)
- Uni3DETR: Unified 3D Detection Transformer — Wang et al., 2023 (NeurIPS)
- Detection Hub: Unifying Object Detection Datasets via Query Adaptation — Ling et al., 2023 (CVPR)
- UniSim: A Neural Closed-Loop Sensor Simulator — Yang et al., 2023 (CVPR)
- NeuRAD: Neural Rendering for Autonomous Driving — Tancik et al., 2024 (CVPR)
- Street Gaussians for Modeling Dynamic Urban Scenes — Yan et al., 2024 (ECCV)
- OmniRe: Omni Urban Scene Reconstruction — Li et al., 2025 (ICLR)
- SplatAD: 3D Gaussian Splatting for Autonomous Driving — Zhang et al., 2025 (CVPR)
- Accurate Automatic 3D Annotation of Traffic Lights and Signs for Autonomous Driving — Matuszka et al., 2024 (arXiv:2409.12620 / aiMotive)
- Zenseact Open Dataset (ZOD): A Large-Scale Dataset for Autonomous Driving — Alibeigi et al., 2023 (IEEE Access)

## Open questions / contested points
- **Novel View Extrapolation Fidelity:** While 3DGS methods boast high PSNRs for interpolation, their structural integrity severely degrades when synthesizing a true telephoto view from a wide-angle source if the target focal length drastically narrows the FOV outside the original training frustums.
- **LiDAR vs. Image Synthesis Gap:** Rendering high-fidelity novel camera views is currently solved faster and better than simulating physically accurate LiDAR point clouds (accounting for intensity, beam divergence, and ray drop). Whether SplatAD's LiDAR synthesis is robust enough to act as ground-truth supervision for a production-grade BEV model remains heavily debated.
- **Auto-Labeling Generalization:** The aiMotive 3D triangulation method (arXiv:2409.12620) heavily relies on high-precision GNSS/INS. Applying this to older datasets or logs with noisy odometry may yield misaligned 3D boxes that fail rigorous 3D metric evaluation.
- **Cross-dataset Semantic Ambiguity:** Even with Language Embeddings (Detection Hub), mapping nuanced traffic sign taxonomies (e.g., ZOD's 156 classes vs. Waymo's generic classes) introduces label noise that inherently penalizes merged-dataset evaluation metrics.
