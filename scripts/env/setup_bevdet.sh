#!/usr/bin/env bash
# setup_bevdet.sh — provision BEVDet/.venv on the GPU server (Ada / sm_89).
#
# Track matrix (verbatim from repo, Ada-ported):
#   mmcv-full 1.5.3  | mmdet 2.25.1 | mmdet3d = bundled (repo is an mmdet3d fork)
#   mmseg 0.25.0     | custom op: BEVPoolv2 built by repo-root `pip install -e .`
#
# Ada baseline (all overridable via env var — see _env_lib.sh):
#   CUDA_TARGET=11.8 torch==2.1.0 torchvision==0.16.0 TORCH_CUDA_ARCH_LIST=8.9
#   MMCV_WITH_OPS=1  PYTHON_BIN=python3.8
#
# Per-track overridable pins:
#   MMCV_VERSION (1.5.3) MMDET_SPEC (mmdet==2.25.1) MMSEG_SPEC (mmsegmentation==0.25.0)
#
# Runs on the GPU server only. Fails loud — no `|| true`, no masking.

source "$(dirname "${BASH_SOURCE[0]}")/_env_lib.sh"

REPO="BEVDet"
: "${MMCV_VERSION:=1.5.3}"
: "${MMDET_SPEC:=mmdet==2.25.1}"
: "${MMSEG_SPEC:=mmsegmentation==0.25.0}"

log_step "BEVDet setup — server detection"
detect_gpu >/dev/null
detect_gcc_version >/dev/null
assert_nvcc_cuda_match warn

log_step "BEVDet setup — venv + torch"
create_venv "${REPO}"
install_torch

log_step "BEVDet setup — mmcv-full ${MMCV_VERSION} (source build, sm_89)"
build_mmcv_full "${MMCV_VERSION}"

log_step "BEVDet setup — mmdet / mmseg"
python -m pip install "${MMDET_SPEC}" "${MMSEG_SPEC}"

log_step "BEVDet setup — repo install (bundled mmdet3d + BEVPoolv2 ext_module)"
# Repo is an mmdet3d fork: `pip install -e .` at the repo root builds BEVPoolv2
# (declared as an ext_module in BEVDet/setup.py). No separate op build.
(
    cd "${REPO_ROOT}/${REPO}"
    TORCH_CUDA_ARCH_LIST="${TORCH_CUDA_ARCH_LIST}" python -m pip install -v -e .
)

log_info "BEVDet setup complete. Next: scripts/env/accept_bevdet.sh"
