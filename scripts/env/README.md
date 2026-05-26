# `scripts/env/` — R1 env-acceptance + GPU-server setup

Provision and acceptance-test the four R1 bake-off track venvs on the **GPU
server** (1× RTX 4090 D 24GB, Ada / **sm_89**). These scripts **cannot run on the
Mac dev box** (no CUDA) — they are validated there with `bash -n` /
`python -m py_compile` only and executed on the server.

Per-track venv convention (locked): **`<Repo>/.venv`** — one venv per repo. The
four mmcv/mmdet pins are mutually incompatible, so **never** a shared env.

## Run order (on the server)

For each track, run setup first, then accept:

```bash
# BEVDet
bash scripts/env/setup_bevdet.sh
bash scripts/env/accept_bevdet.sh

# StreamPETR
bash scripts/env/setup_streampetr.sh
bash scripts/env/accept_streampetr.sh

# Sparse4D
bash scripts/env/setup_sparse4d.sh
bash scripts/env/accept_sparse4d.sh

# BEVFormer
bash scripts/env/setup_bevformer.sh
bash scripts/env/accept_bevformer.sh
```

Each `accept_<track>.sh` writes `docs/ops/env_acceptance_<track>.md`.

## Files

| File | Role |
|---|---|
| `_env_lib.sh` | Sourced helpers: strict mode, logging, server detection, nvcc/CUDA assert, venv + mmcv-source-build helpers. |
| `probe_env.py` | Recipe-agnostic env probe. Runs inside an activated venv, needs no dataset. JSON → stdout, human table → stderr. `--track` selects op checks. |
| `_render_acceptance.py` | Internal: renders `docs/ops/env_acceptance_<track>.md` from probe JSON. |
| `setup_<track>.sh` ×4 | Create `<Repo>/.venv`, install Ada-baseline torch (cu118), build mmcv-full from source for sm_89, install mmdet/mmdet3d/mmseg, build the custom op, install the repo. |
| `accept_<track>.sh` ×4 | Activate venv → probe → `build_model` dry-run → optional eval-smoke (if `NUSC_MINI` + `CKPT`) → render acceptance doc. |

## Ada baseline (`[临时]`, all env-overridable)

| Var | Default | Meaning |
|---|---|---|
| `CUDA_TARGET` | `11.8` | system CUDA toolkit (nvcc) major asserted to match |
| `TORCH_SPEC` | `torch==2.1.0` | torch wheel (cu118 index) |
| `TORCHVISION_SPEC` | `torchvision==0.16.0` | torchvision wheel |
| `TORCH_CU_INDEX` | `https://download.pytorch.org/whl/cu118` | torch wheel index |
| `TORCH_CUDA_ARCH_LIST` | `8.9` | Ada / sm_89 build arch |
| `MMCV_WITH_OPS` | `1` | build mmcv CUDA ops |
| `PYTHON_BIN` | `python3.8` | interpreter for the venvs |
| `MMCV_REPO` | `https://github.com/open-mmlab/mmcv` | mmcv source for the from-source build |

Per-track pins are overridable too: `MMCV_VERSION`, `MMDET_SPEC`, `MMSEG_SPEC`,
`MMDET3D_TAG`, and (BEVFormer) `TIMM_SPEC` / `NUMPY_SPEC` / `NUMBA_SPEC` /
`SETUPTOOLS_SPEC` / `DETECTRON2_SPEC`. See each script header for its matrix.

### Acceptance-time knobs

| Var | Effect |
|---|---|
| `NUSC_MINI` | nuScenes-mini data root. Set **with** `CKPT` to enable the eval-smoke. See the data-root note below — symlink, do not rely on a `--cfg-options` override. |
| `CKPT` | pretrained checkpoint for the eval-smoke. |
| `CUDA_VISIBLE_DEVICES` | (Sparse4D accept) GPU index for the eval-smoke. Default `0`, overridable. |
| `STREAMPETR_CONFIG` | (StreamPETR accept) config for the dry-run + eval-smoke. Default = non-flash vanilla variant. The **locked training config is the `_flash_` one** — see the flash-attn note below. |
| `FLASH_ATTN_SPEC` | (StreamPETR setup) `flash-attn` pip spec. **Empty = skip with warning** (default). |

### Data-root: symlink, do not `--cfg-options`

All four configs build `ann_file` as a string from a module-level `data_root`
(Sparse4D additionally from a separate `anno_root`) at config-eval time. A
`--cfg-options data.test.data_root=...` override does NOT move the baked
`ann_file` path, so it is unreliable. Before enabling the eval-smoke, **symlink**
`NUSC_MINI` to the config's expected data path, e.g.:

```bash
ln -sfn "${NUSC_MINI}" "<Repo>/data/nuscenes"
# Sparse4D additionally expects the val .pkl under data/nuscenes_anno_pkls/
```

### Acceptance exit status (fail-loud)

Each `accept_<track>.sh` renders the acceptance doc FIRST (record-then-fail),
then **exits 1** if the `build_model`/`build_detector` dry-run failed, OR if the
data eval-smoke was enabled (`NUSC_MINI`+`CKPT`) and errored. A skipped
data-smoke is NOT a failure. The optional flash-attn skip is NOT a failure.

## Expected iteration points (do not be surprised)

- **mmcv-1.x on torch-2.1 is the hardest step.** There are no prebuilt
  cu118/torch-2.1 wheels for mmcv 1.x, so we build mmcv-full from source for
  sm_89. This may need server-side iteration. The scripts **fail loud** with a
  pointer to the acceptance doc — they never mask the failure with `|| true`.
- **flash-attn on Ada (StreamPETR) — flagged carry-forward, NOT an optional
  skip for the training track.** The repo's `attention.py` does an UNGUARDED
  module-level `from flash_attn.flash_attn_interface import
  flash_attn_unpadded_kvpacked_func` (a flash-attn 0.2.x API removed in 2.x), and
  that module is imported transitively whenever the plugin loads. So the locked
  TRAINING config `stream_petr_r50_flash_704_bs2_seq_24e.py` (which builds
  `FlashMHA`) cannot `build_model` in EITHER flash state: flash-attn absent →
  ImportError; flash-attn 2.x present → the 0.2.x symbol is gone. **There is no
  clean non-flash config that bypasses the plugin import.** Training the flash
  track requires a vendored flash-attn-2.x API port (build glue) BEFORE it builds
  on Ada — track this as a carry-forward, not a setup-time skip.
  - For ENV-ACCEPTANCE only, `accept_streampetr.sh` defaults `STREAMPETR_CONFIG`
    to the non-flash vanilla variant; even that loads cleanly only once the
    unguarded import is patched or flash-attn 0.2.x is present. The acceptance
    doc records this honestly — the dry-run does NOT imply the flash track is
    ready.
  - flash-attn install at SETUP time is still optional (`FLASH_ATTN_SPEC` empty =
    skip+warn); absence never aborts setup or the probe.

## Conventions

`set -euo pipefail`, no `|| true`, no error masking (round-plan reproducibility
rule). These are setup/probe scripts, **not** training wrappers — the
`SEED.txt` / `exec`-the-trainer rule does not apply here.
