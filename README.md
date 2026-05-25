# BEV

Camera + LiDAR **Bird's-Eye-View 3D object detection** for the Mingtai
autonomous-driving stack. Sibling repo to the perception component at
`../traffic-light/` and the calibration pipeline at `../calibration/` — it
consumes the same sensor rig (5 cameras + LiDAR) and calibration outputs
(intrinsics + extrinsics) those repos define.

## Goal & roadmap

**Project nature:** this is a **research-driven** project — **publishing a
high-level paper is the primary objective.** Engineering deployment on the
vehicle (Jetson AGX Orin / TensorRT) is a secondary, test-when-feasible target,
not a gate on research direction.

Approached step by step (round-based methodology):

1. **R1 — camera-only BEV bake-off on nuScenes.** Train several camera BEV
   architectures as baselines (plus a controlled synthetic-heterogeneity probe)
   and analyze **training** feasibility per model; deployment feasibility is
   recorded opportunistically, not used as a gate.
2. **R2+ — the research contribution.** BEV detection under a heterogeneous,
   overlapping wide+tele + LiDAR rig, with a benchmark built primarily from
   open data.
3. **Engineering target (when feasible):** a fused camera+LiDAR BEV detector
   running on the vehicle.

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
