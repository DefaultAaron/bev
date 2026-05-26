#!/usr/bin/env bash
# accept_sparse4d.sh — env-acceptance smoke for the Sparse4D track (Ada / sm_89).
#
# Steps:
#   1. activate Sparse4D/.venv
#   2. probe_env.py --track sparse4d  (deformable_aggregation_ext)
#   3. config-load + build_model dry-run of the track config (no data)
#      NOTE: Sparse4D is a custom plugin on mmcv+mmdet (no mmdet3d), so the
#      dry-run builds via mmdet's build_detector + the repo plugin registry.
#   4. IF NUSC_MINI + CKPT set: python tools/test.py <cfg> <ckpt> --eval bbox
#   5. render docs/ops/env_acceptance_sparse4d.md from the probe JSON
#
# Exit status: HARD-fails (exit 1) if the build_detector dry-run failed, or if
# the data eval-smoke was ENABLED (NUSC_MINI+CKPT) and errored. A skipped
# data-smoke is NOT a failure. The acceptance doc is rendered FIRST in all cases.
#
# Eval-smoke note: we do NOT use Sparse4D/local_test.sh — it hardcodes (and
# re-exports) CUDA_VISIBLE_DEVICES=3 (shadowing any outer override) and ignores
# NUSC_MINI. We call tools/test.py directly with CUDA_VISIBLE_DEVICES=0
# (overridable) instead.
#
# Env knobs: CUDA_VISIBLE_DEVICES (default 0), NUSC_MINI (data root), CKPT.
# NOTE on NUSC_MINI: the config bakes `ann_file` from a SEPARATE module-level
# `anno_root` (data/nuscenes_anno_pkls/) and the image path from `data_root`
# (data/nuscenes/), spread into data.test via **data_basic_config. A
# `--cfg-options data.test.data_root=...` override would move the image root but
# NOT the ann_file path — unreliable. Symlink NUSC_MINI to the config's expected
# data paths instead, e.g.:
#     ln -sfn "${NUSC_MINI}" "${REPO_ROOT}/Sparse4D/data/nuscenes"
#     # and place the val .pkl under Sparse4D/data/nuscenes_anno_pkls/
# Fails loud — no `|| true`, no masking.

source "$(dirname "${BASH_SOURCE[0]}")/_env_lib.sh"

REPO="Sparse4D"
TRACK="sparse4d"
CONFIG="projects/configs/sparse4dv3_temporal_r50_1x8_bs6_256x704.py"
: "${CUDA_VISIBLE_DEVICES:=0}"
export CUDA_VISIBLE_DEVICES

ENV_DIR="${ENV_LIB_DIR}"
PROBE="${ENV_DIR}/probe_env.py"
RENDER="${ENV_DIR}/_render_acceptance.py"
DOC_OUT="${REPO_ROOT}/docs/ops/env_acceptance_${TRACK}.md"
PROBE_JSON="$(mktemp -t bev_probe_${TRACK}.XXXXXX.json)"

log_step "${REPO} acceptance — activate venv"
activate_venv "${REPO}"

log_step "${REPO} acceptance — probe_env.py --track ${TRACK}"
# P3: capture the probe exit WITHOUT aborting under `set -e`. A non-zero exit
# (P1: core `_fatal`) means the probe could not run at all -> PROBE_OK=0, folded
# into the fail-loud gate below. The JSON artifact is still written either way.
PROBE_OK=1
if ! python "${PROBE}" --track "${TRACK}" >"${PROBE_JSON}"; then
    PROBE_OK=0
    log_warn "probe_env.py exited non-zero (fatal probe) — recorded, gate will fail."
fi

log_step "${REPO} acceptance — build_model dry-run (${CONFIG})"
MODEL_SMOKE="fail"
cd "${REPO_ROOT}/${REPO}"
# m12: set PYTHONPATH once up-front so BOTH the dry-run heredoc (which otherwise
# relied on implicit cwd-on-path) and the eval-smoke branch resolve the repo
# plugin identically — no asymmetry.
export PYTHONPATH="${PYTHONPATH:-}:."
# Sparse4D builds on mmcv+mmdet (no mmdet3d). Use mmdet's build_detector and
# load the repo plugin via plugin=True + plugin_dir=... (same pattern as
# BEVFormer), NOT custom_imports.
if python - "${CONFIG}" <<'PY'
import sys
from mmcv import Config
from mmdet.models import build_detector
cfg = Config.fromfile(sys.argv[1])
if cfg.get("plugin"):
    import importlib
    plugin_dir = cfg.get("plugin_dir", "projects/mmdet3d_plugin/")
    module_path = plugin_dir.rstrip("/").replace("/", ".")
    try:
        importlib.import_module(module_path)
    except Exception as exc:  # noqa: BLE001
        print("note: plugin import:", exc)
model = build_detector(
    cfg.model,
    train_cfg=cfg.get("train_cfg"),
    test_cfg=cfg.get("test_cfg"),
)
print("build_detector OK:", type(model).__name__)
PY
then
    MODEL_SMOKE="ok"
    log_info "build_model dry-run: ok"
else
    log_warn "build_model dry-run FAILED — recorded in acceptance doc, NOT masked."
fi

log_step "${REPO} acceptance — data eval-smoke"
DATA_SMOKE="skipped (NUSC_MINI/CKPT unset)"
DATA_SMOKE_ENABLED=0
if [[ -n "${NUSC_MINI:-}" && -n "${CKPT:-}" ]]; then
    DATA_SMOKE_ENABLED=1
    log_info "running eval-smoke: python tools/test.py ${CONFIG} ${CKPT} --eval bbox (CUDA_VISIBLE_DEVICES=${CUDA_VISIBLE_DEVICES})"
    log_info "expecting NUSC_MINI symlinked to Sparse4D/data/nuscenes + val .pkl under data/nuscenes_anno_pkls/."
    # PYTHONPATH already set up-front (m12) — covers both dry-run + eval-smoke.
    if python tools/test.py "${CONFIG}" "${CKPT}" --eval bbox; then
        DATA_SMOKE="ok (eval bbox completed)"
    else
        DATA_SMOKE="fail (eval-smoke errored)"
        log_warn "eval-smoke failed — recorded, NOT masked."
    fi
else
    log_info "data eval-smoke skipped (set NUSC_MINI and CKPT to enable)."
fi

log_step "${REPO} acceptance — render ${DOC_OUT}"
# P3: render ALWAYS happens (render-first), capturing its exit WITHOUT aborting.
# A non-zero render exit (P2: invalid/empty/_fatal probe JSON) -> RENDER_OK=0,
# folded into the gate below; the diagnostic doc is still written by the renderer.
RENDER_OK=1
if ! python "${RENDER}" --track "${TRACK}" --probe-json "${PROBE_JSON}" \
    --config "${CONFIG}" --model-smoke "${MODEL_SMOKE}" --data-smoke "${DATA_SMOKE}" \
    --out "${DOC_OUT}"; then
    RENDER_OK=0
    log_warn "renderer exited non-zero (invalid probe JSON) — diagnostic doc written, gate will fail."
fi

log_info "${REPO} acceptance complete. JSON: ${PROBE_JSON} | doc: ${DOC_OUT}"

# Fail-loud gate (M6 + P1/P2/P3): doc rendered above FIRST; now hard-fail on ANY
# real failure. New status vars default-guarded against `set -u`. A skipped
# data-smoke is NOT a failure.
if [[ "${PROBE_OK:-0}" -eq 0 ]]; then
    die "probe_env.py FATAL — env probe could not run (see ${DOC_OUT}). Acceptance NOT passed."
fi
if [[ "${RENDER_OK:-0}" -eq 0 ]]; then
    die "probe JSON invalid/empty — renderer flagged it (see ${DOC_OUT}). Acceptance NOT passed."
fi
if [[ "${MODEL_SMOKE}" == "fail" ]]; then
    die "build_detector dry-run FAILED (see ${DOC_OUT}). Acceptance NOT passed."
fi
if [[ "${DATA_SMOKE_ENABLED}" -eq 1 && "${DATA_SMOKE}" == fail* ]]; then
    die "data eval-smoke FAILED (see ${DOC_OUT}). Acceptance NOT passed."
fi
