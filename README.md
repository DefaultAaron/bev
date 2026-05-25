# BEV

Camera + LiDAR **Bird's-Eye-View 3D object detection** for the Mingtai
autonomous-driving stack. Sibling repo to the perception component at
`../traffic-light/` and the calibration pipeline at `../calibration/` — it
consumes the same sensor rig (5 cameras + LiDAR) and calibration outputs
(intrinsics + extrinsics) those repos define.

## Goal & roadmap

**Final goal:** a comprehensive camera+LiDAR **fused** BEV detector
(BEVFusion-class) running on the vehicle (Jetson AGX Orin).

Approached step by step (round-based methodology):

1. **R1 — camera-only BEV bake-off on nuScenes.** Train several camera BEV
   architectures ourselves and analyze feasibility per model on two axes —
   **training** (cost/convergence on our dev GPU) and **deployment**
   (Orin/TensorRT path, throughput) — then pick candidates under
   pre-committed decision rules.
2. **R2+ — extend to the real rig.** Adapt the chosen model(s) to the
   heterogeneous 5-camera surround rig if data is collected; otherwise pivot
   to LiDAR fusion first.
3. **Final — fused camera+LiDAR BEV** on the car.

The hardware rig, intrinsics, and (pending) extrinsics are documented in the
sibling repos; LiDAR is the authoritative 3D ground-truth source per the
calibration project.

## Methodology

**Round-based Iterative + Lightweight MLOps** (solo-dev, pre-MVP), inherited
from the sibling repos: scope + pre-committed decision rules → data freeze →
train (multiple tracks) → validate → apply rules → evidence review → phase
report → carry-forward. **OSS-first**: integrate and evaluate mature
open-source BEV repos (mmdetection3d family), don't reinvent.

- Round template: [`docs/templates/round_template.md`](docs/templates/round_template.md)
- Team handbook: [`docs/ops/team_roster.md`](docs/ops/team_roster.md)
- Agent + hook design: [`docs/ops/agent_design.md`](docs/ops/agent_design.md)

## Agentic workflow (integrated from the sibling repos)

This repo is wired with the same agent / hook / methodology scaffolding as
`../traffic-light/` and `../calibration/`:

- **Specialist agents** in 4 clusters + a research cluster (build / review /
  Codex-adversary / custom / research+vetting) — see the team handbook.
- **Iterative adversarial loop** (`VERDICT:`-gated, cap 5 rounds) on plans,
  reports, and critical code via Codex conflictors.
- **Three-way parallel research** (CC ∥ codex-researcher ∥ gemini-researcher)
  + `oss-tool-vetter` license/deployment gate for OSS selection.
- **Hooks**: a coverage gate (`check_bev_coverage.py`) that blocks phase-report
  writes until every evaluated run is reviewed, and graphify AST auto-update.

The `.claude/` tree (agents, hooks, settings) and `CLAUDE.md`/`AGENTS.md`/
`GEMINI.md` are **per-machine / gitignored**; the design docs under `docs/` are
the committed consensus.

## Environment

```bash
uv sync
```

(BEV training deps — mmdetection3d / torch / vendored model repos — are added
as the R1 bake-off takes shape; vendored repos are tracked in
[`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md).)
