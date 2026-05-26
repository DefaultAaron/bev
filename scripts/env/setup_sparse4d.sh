#!/usr/bin/env bash
# setup_sparse4d.sh — provision Sparse4D/.venv on the GPU server (Ada / sm_89).
#
# Track matrix (verbatim from repo, Ada-ported):
#   mmcv-full 1.7.1 | mmdet 2.28.2 | mmdet3d = NOT used (custom plugin on
#   mmcv+mmdet only) | mmseg = n/a
#   custom op: deformable-aggregation, built via
#     cd projects/mmdet3d_plugin/ops && python setup.py develop
#
# Ada baseline + per-track overridable pins:
#   MMCV_VERSION (1.7.1) MMDET_SPEC (mmdet==2.28.2)
#
# Runs on the GPU server only. Fails loud — no `|| true`, no masking.

source "$(dirname "${BASH_SOURCE[0]}")/_env_lib.sh"

REPO="Sparse4D"
: "${MMCV_VERSION:=1.7.1}"
: "${MMDET_SPEC:=mmdet==2.28.2}"

log_step "Sparse4D setup — server detection"
detect_gpu >/dev/null
detect_gcc_version >/dev/null
assert_nvcc_cuda_match warn

log_step "Sparse4D setup — venv + torch"
create_venv "${REPO}"
install_torch

log_step "Sparse4D setup — mmcv-full ${MMCV_VERSION} (source build, sm_89)"
build_mmcv_full "${MMCV_VERSION}"

log_step "Sparse4D setup — mmdet (no mmdet3d for this track)"
python -m pip install "${MMDET_SPEC}"

log_step "Sparse4D setup — deformable-aggregation custom op"
OPS_DIR="${REPO_ROOT}/${REPO}/projects/mmdet3d_plugin/ops"
[[ -d "${OPS_DIR}" ]] || die "ops dir not found: ${OPS_DIR}"
(
    cd "${OPS_DIR}"
    TORCH_CUDA_ARCH_LIST="${TORCH_CUDA_ARCH_LIST}" python setup.py develop
)

log_info "Sparse4D setup complete. Next: scripts/env/accept_sparse4d.sh"
