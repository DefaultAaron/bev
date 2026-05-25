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

_No repos vendored yet. Add an entry per repo as it lands, in this shape:_

### `<repo-dir>/` — <Tool Name>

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
