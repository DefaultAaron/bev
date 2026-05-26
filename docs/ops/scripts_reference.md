# Scripts reference

Canonical index of everything under `scripts/`. One row per script; the row must
match actual behavior. Maintained by the script maintainer; structurally large
prose changes hand off to `doc-manager`.

Convention: training wrappers `exec` the trainer and pre-write `SEED.txt`
(reproducibility rule). The `scripts/env/` setup + probe scripts are **not**
training wrappers — that rule does not apply to them.

## `scripts/env/` — R1 env-acceptance + GPU-server setup

Run on the GPU server (RTX 4090 D, Ada / sm_89). Validated on the Mac dev box
with `bash -n` / `python -m py_compile` only (no CUDA locally). See
`scripts/env/README.md` for run order and the full env-var matrix.

| Script | Type | Summary |
|---|---|---|
| `scripts/env/_env_lib.sh` | sourced lib | Strict mode, structured logging, server detection (`nvidia-smi`/`nvcc`/`gcc`), nvcc-vs-CUDA_TARGET assert, venv-create/activate, Ada-baseline torch install, mmcv-full from-source build. No error masking. |
| `scripts/env/probe_env.py` | python | Recipe-agnostic env probe; runs in an activated venv, no dataset. JSON → stdout, human table → stderr. `--track {bevdet,streampetr,sparse4d,bevformer}` selects the per-op CALLABLE check. Emits JSON first, then **exits non-zero (2) when core probing is `_fatal`** (probe could not run); per-op `fail:*` are recorded signals and do NOT by themselves change the exit code. |
| `scripts/env/_render_acceptance.py` | python (internal) | Renders `docs/ops/env_acceptance_<track>.md` from probe JSON (version matrix, 4-op status, smoke result, license row). Chinese headers / English values. On invalid/empty/unreadable/wrong-schema probe JSON (e.g. top-level non-object, or non-dict `core`/`ops`), or a `_fatal` core, **writes a DIAGNOSTIC acceptance doc FIRST, then exits non-zero (2)** (render-first preserved). |
| `scripts/env/setup_bevdet.sh` | shell | BEVDet/.venv: torch cu118, mmcv-full 1.5.3 (source, sm_89), mmdet 2.25.1, mmseg 0.25.0, repo `pip install -e .` (bundled mmdet3d + BEVPoolv2). |
| `scripts/env/setup_streampetr.sh` | shell | StreamPETR/.venv: torch cu118, mmcv-full 1.6.0, mmdet 2.28.2, mmseg 0.30.0, upstream mmdetection3d @ v1.0.0rc6; flash-attn OPTIONAL via `FLASH_ATTN_SPEC` (default skip+warn). |
| `scripts/env/setup_sparse4d.sh` | shell | Sparse4D/.venv: torch cu118, mmcv-full 1.7.1, mmdet 2.28.2 (no mmdet3d); deformable-aggregation op via `setup.py develop`. |
| `scripts/env/setup_bevformer.sh` | shell | BEVFormer/.venv: setuptools 59.5.0, torch cu118, mmcv-full 1.4.0 (MSDeformAttn inside mmcv), mmdet 2.14.0, mmseg 0.14.1, timm/numpy/numba pins, detectron2, upstream mmdetection3d @ v0.17.1. |
| `scripts/env/accept_bevdet.sh` | shell | Activate venv → probe (exit captured, non-aborting) → `build_model` dry-run → optional eval-smoke (`tools/test.py … --eval mAP`) → render acceptance doc FIRST (exit captured) → single fail-loud gate (exit 1) on ANY of: fatal probe, invalid probe JSON, dry-run failure, or enabled-smoke failure. |
| `scripts/env/accept_streampetr.sh` | shell | Activate venv → probe (captured) → `build_model` dry-run of `STREAMPETR_CONFIG` (plugin via `plugin`/`plugin_dir`) → optional eval-smoke (`dist_test.sh … --eval bbox`) → render doc FIRST (captured) → single fail-loud gate (fatal probe / invalid JSON / dry-run / enabled-smoke). flash-attn absence is a non-failing per-op skip. Locked `_flash_` training config needs a flash-attn-2.x API port (carry-forward); default dry-run config is the non-flash vanilla variant. |
| `scripts/env/accept_sparse4d.sh` | shell | Activate venv → probe (captured) → `build_detector` dry-run (mmcv+mmdet, plugin via `plugin`/`plugin_dir`, `PYTHONPATH=.:` set once up-front for dry-run + eval) → optional eval-smoke (`tools/test.py … --eval bbox`, `CUDA_VISIBLE_DEVICES` default 0 — NOT `local_test.sh`) → render doc FIRST (captured) → single fail-loud gate (fatal probe / invalid JSON / dry-run / enabled-smoke). |
| `scripts/env/accept_bevformer.sh` | shell | Activate venv → probe (captured) → `build_model` dry-run (plugin via `plugin`/`plugin_dir`) → optional eval-smoke (`dist_test.sh`; the metric flag `--eval bbox` is supplied internally by `dist_test.sh`, NOT by this script) → render doc FIRST (captured) → single fail-loud gate (fatal probe / invalid JSON / dry-run / enabled-smoke). |

### Shared env knobs (defaults)

Ada baseline: `CUDA_TARGET=11.8`, `TORCH_SPEC=torch==2.1.0`,
`TORCHVISION_SPEC=torchvision==0.16.0`,
`TORCH_CU_INDEX=https://download.pytorch.org/whl/cu118`,
`TORCH_CUDA_ARCH_LIST=8.9`, `MMCV_WITH_OPS=1`, `PYTHON_BIN=python3.8`,
`MMCV_REPO=https://github.com/open-mmlab/mmcv`.

Per-track overridable pins: `MMCV_VERSION`, `MMDET_SPEC`, `MMSEG_SPEC`,
`MMDET3D_TAG`/`MMDET3D_REPO` (StreamPETR, BEVFormer), `FLASH_ATTN_SPEC`
(StreamPETR), `TIMM_SPEC`/`NUMPY_SPEC`/`NUMBA_SPEC`/`SETUPTOOLS_SPEC`/`DETECTRON2_SPEC`
(BEVFormer).

Acceptance knobs: `NUSC_MINI` + `CKPT` (both required to enable eval-smoke;
otherwise data-smoke is recorded as skipped), `STREAMPETR_CONFIG` (StreamPETR
accept — default non-flash vanilla variant), `CUDA_VISIBLE_DEVICES` (Sparse4D
accept — default 0).

Data-root override: the `--cfg-options data.test.data_root=...` override is NOT
used — configs bake `ann_file` from a module-level `data_root`/`anno_root`, so the
override does not move the ann_file path. Symlink `NUSC_MINI` to `<Repo>/data/
nuscenes` instead (Sparse4D also expects the val `.pkl` under
`data/nuscenes_anno_pkls/`). See `scripts/env/README.md`.

BEVFormer numpy/numba pins are relaxed `[临时]` off upstream
(numpy 1.24.4 / numba 0.58.1, was 1.19.5 / 0.48.0) for torch-2.1/py3.8
compatibility; `setuptools<60` is kept for legacy distutils-era builds.
