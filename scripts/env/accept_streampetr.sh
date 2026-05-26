#!/usr/bin/env bash
# accept_streampetr.sh — env-acceptance smoke for the StreamPETR track (Ada/sm_89).
#
# Steps:
#   1. activate StreamPETR/.venv
#   2. probe_env.py --track streampetr  (flash-attn is OPTIONAL — absence != fail)
#   3. config-load + build_model dry-run of STREAMPETR_CONFIG (no data)
#   4. IF NUSC_MINI + CKPT set: ./tools/dist_test.sh <cfg> <ckpt> 1 --eval bbox
#   5. render docs/ops/env_acceptance_streampetr.md from the probe JSON
#
# CARRY-FORWARD (flagged, NOT an optional-skip): the LOCKED R1 TRAINING-track
# config is `stream_petr_r50_flash_704_bs2_seq_24e.py`, which builds `FlashMHA`.
# StreamPETR's projects/mmdet3d_plugin/models/utils/attention.py does an UNGUARDED
# module-level `from flash_attn.flash_attn_interface import flash_attn_unpadded_
# kvpacked_func` (a flash-attn 0.2.x API removed in 2.x), and this module is
# imported transitively whenever the plugin loads. So NO StreamPETR config can
# pass build_model in EITHER flash state (flash-attn absent -> ImportError;
# flash-attn 2.x present -> the 0.2.x symbol is gone). The flash track therefore
# requires a vendored flash-attn-2.x API port (build glue) BEFORE it builds on
# Ada — that is a tracked carry-forward, NOT resolved by this acceptance.
#
# STREAMPETR_CONFIG selects the ENV-ACCEPTANCE dry-run config. Default is the
# non-flash vanilla variant (test_speed). NOTE: even this only loads cleanly once
# the unguarded flash import in attention.py is patched (or flash-attn 0.2.x is
# present) — there is NO clean non-flash config that bypasses the plugin import.
# This is recorded honestly in the acceptance doc; the dry-run does NOT imply the
# flash training track is ready.
#
# Env knobs: STREAMPETR_CONFIG, NUSC_MINI (data root), CKPT (pretrained ckpt).
# NOTE on NUSC_MINI: the config bakes `ann_file` from a module-level `data_root`,
# so `--cfg-options data.test.data_root=...` does NOT move ann_file and is
# unreliable. Symlink NUSC_MINI to the config's expected data path instead:
#     ln -sfn "${NUSC_MINI}" "${REPO_ROOT}/StreamPETR/data/nuscenes"
# Fails loud — no `|| true`, no masking.

source "$(dirname "${BASH_SOURCE[0]}")/_env_lib.sh"

REPO="StreamPETR"
TRACK="streampetr"
# Locked TRAINING config (flagged carry-forward — needs flash-attn-2.x port):
#   projects/configs/StreamPETR/stream_petr_r50_flash_704_bs2_seq_24e.py
# Env-acceptance dry-run config (non-flash vanilla variant), overridable:
: "${STREAMPETR_CONFIG:=projects/configs/test_speed/stream_petr_r50_704_bs2_seq_428q_nui_speed_test.py}"
CONFIG="${STREAMPETR_CONFIG}"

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
# (flash-attn absence is a per-op skip, NOT a fatal probe — it does not trip this.)
PROBE_OK=1
if ! python "${PROBE}" --track "${TRACK}" >"${PROBE_JSON}"; then
    PROBE_OK=0
    log_warn "probe_env.py exited non-zero (fatal probe) — recorded, gate will fail."
fi

log_step "${REPO} acceptance — build_model dry-run (${CONFIG})"
MODEL_SMOKE="fail"
cd "${REPO_ROOT}/${REPO}"
# StreamPETR registers custom modules via plugin=True + plugin_dir=... (same
# pattern as BEVFormer), NOT custom_imports.
if python - "${CONFIG}" <<'PY'
import sys
from mmcv import Config
from mmdet3d.models import build_model
cfg = Config.fromfile(sys.argv[1])
if cfg.get("plugin"):
    import importlib
    plugin_dir = cfg.get("plugin_dir", "projects/mmdet3d_plugin/")
    module_path = plugin_dir.rstrip("/").replace("/", ".")
    try:
        importlib.import_module(module_path)
    except Exception as exc:  # noqa: BLE001
        print("note: plugin import:", exc)
model = build_model(
    cfg.model,
    train_cfg=cfg.get("train_cfg"),
    test_cfg=cfg.get("test_cfg"),
)
print("build_model OK:", type(model).__name__)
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
    log_info "running eval-smoke: ./tools/dist_test.sh ${CONFIG} ${CKPT} 1 --eval bbox"
    log_info "expecting NUSC_MINI symlinked to StreamPETR/data/nuscenes (ann_file path is baked from config data_root)."
    if ./tools/dist_test.sh "${CONFIG}" "${CKPT}" 1 --eval bbox; then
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
# data-smoke / optional flash-attn skip is NOT a failure.
if [[ "${PROBE_OK:-0}" -eq 0 ]]; then
    die "probe_env.py FATAL — env probe could not run (see ${DOC_OUT}). Acceptance NOT passed."
fi
if [[ "${RENDER_OK:-0}" -eq 0 ]]; then
    die "probe JSON invalid/empty — renderer flagged it (see ${DOC_OUT}). Acceptance NOT passed."
fi
if [[ "${MODEL_SMOKE}" == "fail" ]]; then
    die "build_model dry-run FAILED (see ${DOC_OUT}). Acceptance NOT passed."
fi
if [[ "${DATA_SMOKE_ENABLED}" -eq 1 && "${DATA_SMOKE}" == fail* ]]; then
    die "data eval-smoke FAILED (see ${DOC_OUT}). Acceptance NOT passed."
fi
