#!/usr/bin/env bash
# setup_bevformer.sh — provision BEVFormer/.venv on the GPU server (Ada / sm_89).
#
# Track matrix (verbatim from repo, Ada-ported):
#   mmcv-full 1.4.0 | mmdet 2.14.0 | mmdet3d = upstream mmdetection3d @ v0.17.1
#   mmseg 0.14.1    | custom op: MSDeformAttn ships INSIDE mmcv-full (no separate
#   op build) — the risk is rebuilding mmcv-full 1.4.0 for torch 2.1.
#   Extra deps: detectron2 + timm==0.6.13.
#
# [临时] numpy/numba pins relaxed off the upstream BEVFormer values
# (numpy==1.19.5 / numba==0.48.0): those predate py3.8/torch-2.1 and CONFLICT
# with the Ada baseline (torch 2.1 needs a newer numpy; numba 0.48 caps numpy
# <1.23 + an old llvmlite). We use numpy ~1.24.x + numba ~0.58.x (supports py3.8
# and that numpy). BEVFormer may need minor code adaptation for the newer
# numpy/numba (e.g. removed np aliases). All overridable by env var.
#
# setuptools<60 is KEPT (legitimately needed for old mmcv/mmdet distutils-era
# builds) — a separate concern from the numpy/numba relaxation.
#
# Ada baseline + per-track overridable pins:
#   MMCV_VERSION (1.4.0) MMDET_SPEC (mmdet==2.14.0) MMSEG_SPEC (mmsegmentation==0.14.1)
#   MMDET3D_TAG (v0.17.1) MMDET3D_REPO (open-mmlab/mmdetection3d)
#   TIMM_SPEC NUMPY_SPEC NUMBA_SPEC SETUPTOOLS_SPEC DETECTRON2_SPEC
#
# Runs on the GPU server only. Fails loud — no `|| true`, no masking.

source "$(dirname "${BASH_SOURCE[0]}")/_env_lib.sh"

REPO="BEVFormer"
: "${MMCV_VERSION:=1.4.0}"
: "${MMDET_SPEC:=mmdet==2.14.0}"
: "${MMSEG_SPEC:=mmsegmentation==0.14.1}"
: "${MMDET3D_TAG:=v0.17.1}"
: "${MMDET3D_REPO:=https://github.com/open-mmlab/mmdetection3d}"
: "${TIMM_SPEC:=timm==0.6.13}"
# [临时] relaxed off upstream numpy==1.19.5 / numba==0.48.0 (incompatible with
# torch 2.1 / py3.8). numba 0.58.x supports py3.8 and numpy 1.24.x.
: "${NUMPY_SPEC:=numpy==1.24.4}"
: "${NUMBA_SPEC:=numba==0.58.1}"
# setuptools<60 KEPT for legacy mmcv/mmdet distutils-era setup.py builds.
: "${SETUPTOOLS_SPEC:=setuptools==59.5.0}"
: "${DETECTRON2_SPEC:=detectron2}"

log_step "BEVFormer setup — server detection"
detect_gpu >/dev/null
detect_gcc_version >/dev/null
assert_nvcc_cuda_match warn

log_step "BEVFormer setup — venv + torch"
create_venv "${REPO}"
# Pin setuptools BEFORE torch/mmcv builds (BEVFormer needs 59.5.0 for its
# legacy setup.py paths).
python -m pip install "${SETUPTOOLS_SPEC}"
install_torch

log_step "BEVFormer setup — mmcv-full ${MMCV_VERSION} (source build, sm_89; MSDeformAttn lives here)"
build_mmcv_full "${MMCV_VERSION}"

log_step "BEVFormer setup — mmdet / mmseg"
python -m pip install "${MMDET_SPEC}" "${MMSEG_SPEC}"

log_step "BEVFormer setup — extra pins (timm / numpy / numba) + detectron2"
python -m pip install "${TIMM_SPEC}" "${NUMPY_SPEC}" "${NUMBA_SPEC}"
python -m pip install "${DETECTRON2_SPEC}"

log_step "BEVFormer setup — upstream mmdetection3d @ ${MMDET3D_TAG}"
MMDET3D_SRC="${REPO_ROOT}/${REPO}/mmdetection3d"
if [[ ! -d "${MMDET3D_SRC}/.git" ]]; then
    git clone "${MMDET3D_REPO}" "${MMDET3D_SRC}"
fi
(
    cd "${MMDET3D_SRC}"
    git checkout "${MMDET3D_TAG}"
    TORCH_CUDA_ARCH_LIST="${TORCH_CUDA_ARCH_LIST}" python setup.py install
)

log_info "BEVFormer setup complete. Next: scripts/env/accept_bevformer.sh"
