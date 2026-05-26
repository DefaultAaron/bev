#!/usr/bin/env bash
# accept_bevformer.sh — env-acceptance smoke for the BEVFormer track (Ada/sm_89).
#
# Steps:
#   1. activate BEVFormer/.venv
#   2. probe_env.py --track bevformer  (mmcv ms_deform_attn_forward symbol)
#   3. config-load + build_model dry-run of the track config (no data)
#   4. IF NUSC_MINI + CKPT set: ./tools/dist_test.sh <cfg> <ckpt> 1
#   5. render docs/ops/env_acceptance_bevformer.md from the probe JSON
#
# Exit status: HARD-fails (exit 1) if the build_model dry-run failed, or if the
# data eval-smoke was ENABLED (NUSC_MINI+CKPT) and errored. A skipped data-smoke
# is NOT a failure. The acceptance doc is rendered FIRST in all cases.
#
# Env knobs: NUSC_MINI (data root), CKPT (pretrained ckpt).
# NOTE on NUSC_MINI: the config bakes `ann_file` from a module-level `data_root`,
# so `--cfg-options data.test.data_root=...` does NOT move ann_file and is
# unreliable. Symlink NUSC_MINI to the config's expected data path instead:
#     ln -sfn "${NUSC_MINI}" "${REPO_ROOT}/BEVFormer/data/nuscenes"
# Fails loud — no `|| true`, no masking.

source "$(dirname "${BASH_SOURCE[0]}")/_env_lib.sh"

REPO="BEVFormer"
TRACK="bevformer"
CONFIG="projects/configs/bevformer/bevformer_tiny.py"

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
# BEVFormer registers custom modules under projects/mmdet3d_plugin.
if python - "${CONFIG}" <<'PY'
import sys
from mmcv import Config
from mmdet3d.models import build_model
cfg = Config.fromfile(sys.argv[1])
if cfg.get("plugin"):
    import importlib, os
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
    log_info "running eval-smoke: ./tools/dist_test.sh ${CONFIG} ${CKPT} 1"
    log_info "expecting NUSC_MINI symlinked to BEVFormer/data/nuscenes (ann_file path is baked from config data_root)."
    # m11: BEVFormer/tools/dist_test.sh appends `--eval bbox` internally (~line
    # 10), so we pass NO extra `--eval` here (unlike the other tracks where the
    # accept script supplies `--eval` itself). Do NOT add a duplicate `--eval`.
    if ./tools/dist_test.sh "${CONFIG}" "${CKPT}" 1; then
        DATA_SMOKE="ok (dist_test completed)"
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
    die "build_model dry-run FAILED (see ${DOC_OUT}). Acceptance NOT passed."
fi
if [[ "${DATA_SMOKE_ENABLED}" -eq 1 && "${DATA_SMOKE}" == fail* ]]; then
    die "data eval-smoke FAILED (see ${DOC_OUT}). Acceptance NOT passed."
fi
