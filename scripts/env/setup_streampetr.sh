#!/usr/bin/env bash
# setup_streampetr.sh — provision StreamPETR/.venv on the GPU server (Ada / sm_89).
#
# Track matrix (verbatim from repo, Ada-ported):
#   mmcv-full 1.6.0 | mmdet 2.28.2 | mmdet3d = upstream mmdetection3d @ v1.0.0rc6
#   mmseg 0.30.0    | custom op: flash-attn (pip wheel, OPTIONAL per repo)
#
# flash-attn port risk: the repo pins flash-attn 0.2.2 whose API is INCOMPATIBLE
# with flash-attn 2.x; on Ada you need a 2.x build. So flash-attn is OPTIONAL,
# overridable via FLASH_ATTN_SPEC, and its ABSENCE NEVER aborts setup.
#   FLASH_ATTN_SPEC unset/empty -> skip with a warning (default).
#   FLASH_ATTN_SPEC="flash-attn==2.5.6" (e.g.) -> attempt install; failure warns,
#     does not abort.
#
# Ada baseline + per-track overridable pins:
#   MMCV_VERSION (1.6.0) MMDET_SPEC (mmdet==2.28.2) MMSEG_SPEC (mmsegmentation==0.30.0)
#   MMDET3D_TAG (v1.0.0rc6) MMDET3D_REPO (open-mmlab/mmdetection3d)
#
# Runs on the GPU server only. Fails loud — no `|| true`, no masking.

source "$(dirname "${BASH_SOURCE[0]}")/_env_lib.sh"

REPO="StreamPETR"
: "${MMCV_VERSION:=1.6.0}"
: "${MMDET_SPEC:=mmdet==2.28.2}"
: "${MMSEG_SPEC:=mmsegmentation==0.30.0}"
: "${MMDET3D_TAG:=v1.0.0rc6}"
: "${MMDET3D_REPO:=https://github.com/open-mmlab/mmdetection3d}"
: "${FLASH_ATTN_SPEC:=}"   # default empty = skip flash-attn with a warning

log_step "StreamPETR setup — server detection"
detect_gpu >/dev/null
detect_gcc_version >/dev/null
assert_nvcc_cuda_match warn

log_step "StreamPETR setup — venv + torch"
create_venv "${REPO}"
install_torch

log_step "StreamPETR setup — mmcv-full ${MMCV_VERSION} (source build, sm_89)"
build_mmcv_full "${MMCV_VERSION}"

log_step "StreamPETR setup — mmdet / mmseg"
python -m pip install "${MMDET_SPEC}" "${MMSEG_SPEC}"

log_step "StreamPETR setup — upstream mmdetection3d @ ${MMDET3D_TAG}"
MMDET3D_SRC="${REPO_ROOT}/${REPO}/mmdetection3d"
if [[ ! -d "${MMDET3D_SRC}/.git" ]]; then
    git clone "${MMDET3D_REPO}" "${MMDET3D_SRC}"
fi
(
    cd "${MMDET3D_SRC}"
    git checkout "${MMDET3D_TAG}"
    TORCH_CUDA_ARCH_LIST="${TORCH_CUDA_ARCH_LIST}" python -m pip install -v -e .
)

log_step "StreamPETR setup — flash-attn (OPTIONAL)"
if [[ -n "${FLASH_ATTN_SPEC}" ]]; then
    log_info "attempting flash-attn install: ${FLASH_ATTN_SPEC}"
    if python -m pip install "${FLASH_ATTN_SPEC}"; then
        log_info "flash-attn installed: ${FLASH_ATTN_SPEC}"
    else
        log_warn "flash-attn install FAILED (${FLASH_ATTN_SPEC}). Known Ada port risk; StreamPETR runs without it. Continuing."
    fi
else
    log_warn "flash-attn SKIPPED (FLASH_ATTN_SPEC empty). Repo marks it optional; the 0.2.2 pin is API-incompatible with 2.x on Ada. Set FLASH_ATTN_SPEC=flash-attn==2.x to attempt."
fi

log_info "StreamPETR setup complete. Next: scripts/env/accept_streampetr.sh"
