# Third-Party Licenses

This project is **OSS-first**: it vendors and wraps mature open-source BEV repos
rather than implementing detectors/optimizers from scratch. Vendored repos live
at the top level (gitignored — see `.gitignore`) and each gets an entry here
tracking the upstream commit and any local changes, mirroring the pattern used
by the sibling `../traffic-light/` (DEIM, yolov13, ByteTrack) and
`../calibration/` repos.

**Acceptable local changes**: build glue, format converters, CLI/Python
wrappers, deterministic seed plumbing, metric-emission hooks for our schema,
dependency-pin tweaks for our Python/aarch64 env.

**NOT acceptable** (would silently make us own the algorithm): replacing the
core optimizer, changing default hyperparameters without documented rationale,
adding undocumented features, removing/relicensing upstream headers. Significant
divergence → consider switching tools instead of forking deeper. License +
deployment clearance is a **hard pre-selection gate** evaluated by the
`oss-tool-vetter` agent before any tool is adopted.

---

## Vendored repos

R1 bake-off tracks (cloned top-level, gitignored). Per-track env-acceptance docs
under `docs/ops/env_acceptance_<track>.md` carry a copy of each license row; this
file is the canonical tracker. SHAs to be filled in on the server when the venvs
are provisioned.

### `BEVDet/` — BEVDet

| Field | Value |
|---|---|
| Upstream | https://github.com/HuangJunJie2017/BEVDet |
| Branch | dev3.0 |
| Commit | <pin on provision> |
| License | Apache-2.0 |
| Vendored on | 2026-05-26 |
| Local changes | none (build glue lives in `scripts/env/`) |
| Deployment surface | host-only this round (Orin/TRT opportunistic, R1) |

### `StreamPETR/` — StreamPETR

| Field | Value |
|---|---|
| Upstream | https://github.com/exiawsh/StreamPETR |
| Commit | <pin on provision> |
| License | Apache-2.0 |
| Vendored on | 2026-05-26 |
| Local changes | none (build glue lives in `scripts/env/`; flash-attn optional) |
| Deployment surface | host-only this round |

### `Sparse4D/` — Sparse4D

| Field | Value |
|---|---|
| Upstream | https://github.com/HorizonRobotics/Sparse4D |
| Commit | <pin on provision> |
| License | MIT |
| Vendored on | 2026-05-26 |
| Local changes | none (build glue lives in `scripts/env/`) |
| Deployment surface | host-only this round |

### `BEVFormer/` — BEVFormer

| Field | Value |
|---|---|
| Upstream | https://github.com/fundamentalvision/BEVFormer |
| Commit | <pin on provision> |
| License | Apache-2.0 |
| Vendored on | 2026-05-26 |
| Local changes | none (build glue lives in `scripts/env/`) |
| Deployment surface | host-only this round |

### `<repo-dir>/` — <Tool Name> (template for future repos)

| Field | Value |
|---|---|
| Upstream | <url> |
| Commit | <pinned SHA> |
| License | <SPDX id + link to LICENSE> |
| Vendored on | <YYYY-MM-DD> |
| Local changes | <none / list> |
| Deployment surface | <host-only / Orin+TRT supported?> |

<!--
Candidate repos under consideration for the R1 bake-off (subject to
oss-tool-vetter review before adoption):
- mmdetection3d (Apache-2.0) — unified framework, hosts PETR + BEVFusion
- BEVDet (Apache-2.0)
- StreamPETR (check license)
- BEVFormer (Apache-2.0)
-->
