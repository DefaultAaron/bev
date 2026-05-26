#!/usr/bin/env bash
# _env_lib.sh — shared helpers for the R1 env-acceptance / GPU-server-setup suite.
#
# Source this from setup_<track>.sh / accept_<track>.sh:
#     source "$(dirname "${BASH_SOURCE[0]}")/_env_lib.sh"
#
# Provides: strict mode, structured logging, server detection, an
# nvcc-vs-target-CUDA assert, and a venv-activate helper.
#
# Reproducibility rule (round plan): NO `|| true`, NO error masking. Fail loud.
# These are setup/probe scripts, not training wrappers — the SEED.txt / exec
# trainer rule does NOT apply here.

set -euo pipefail

# ---------------------------------------------------------------------------
# Ada baseline defaults ([临时] — every value overridable by env var).
# ---------------------------------------------------------------------------
: "${CUDA_TARGET:=11.8}"                  # system CUDA toolkit (nvcc) we expect
: "${TORCH_SPEC:=torch==2.1.0}"
: "${TORCHVISION_SPEC:=torchvision==0.16.0}"
: "${TORCH_CU_INDEX:=https://download.pytorch.org/whl/cu118}"
: "${TORCH_CUDA_ARCH_LIST:=8.9}"          # Ada / sm_89 (RTX 4090 D)
: "${MMCV_WITH_OPS:=1}"
: "${PYTHON_BIN:=python3.8}"
: "${MMCV_REPO:=https://github.com/open-mmlab/mmcv}"

export TORCH_CUDA_ARCH_LIST MMCV_WITH_OPS

# Repo root = two levels up from this file (scripts/env/_env_lib.sh -> repo root).
ENV_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${ENV_LIB_DIR}/../.." && pwd)"
export REPO_ROOT

# ---------------------------------------------------------------------------
# Structured logging (stderr, so stdout stays clean for machine-readable data).
# ---------------------------------------------------------------------------
_ts() { date +"%Y-%m-%dT%H:%M:%S%z"; }
log_info()  { printf '[%s] [INFO]  %s\n'  "$(_ts)" "$*" >&2; }
log_warn()  { printf '[%s] [WARN]  %s\n'  "$(_ts)" "$*" >&2; }
log_error() { printf '[%s] [ERROR] %s\n'  "$(_ts)" "$*" >&2; }
log_step()  { printf '\n[%s] [STEP]  ===== %s =====\n' "$(_ts)" "$*" >&2; }

die() { log_error "$*"; exit 1; }

# ---------------------------------------------------------------------------
# Server / toolchain detection.
# ---------------------------------------------------------------------------

# detect_gpu — print GPU name + driver via nvidia-smi. Fails loud if absent.
detect_gpu() {
    command -v nvidia-smi >/dev/null 2>&1 \
        || die "nvidia-smi not found — this suite must run on the GPU server."
    local name driver
    name="$(nvidia-smi --query-gpu=name --format=csv,noheader | head -n1)"
    driver="$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -n1)"
    log_info "GPU: ${name} | driver: ${driver}"
    printf '%s' "${name}"
}

# detect_nvcc_version — print the nvcc toolkit version (e.g. 11.8), or empty.
detect_nvcc_version() {
    if ! command -v nvcc >/dev/null 2>&1; then
        log_warn "nvcc not found on PATH — needed to build mmcv/custom ops from source."
        printf ''
        return 0
    fi
    # nvcc --version line: "Cuda compilation tools, release 11.8, V11.8.89"
    local ver
    ver="$(nvcc --version | grep -oE 'release [0-9]+\.[0-9]+' | head -n1 | awk '{print $2}')"
    log_info "nvcc toolkit: ${ver:-unknown}"
    printf '%s' "${ver}"
}

# detect_gcc_version — print gcc version, or empty if missing.
detect_gcc_version() {
    if ! command -v gcc >/dev/null 2>&1; then
        log_warn "gcc not found on PATH — needed to compile CUDA extensions."
        printf ''
        return 0
    fi
    local ver
    ver="$(gcc -dumpfullversion 2>/dev/null || gcc -dumpversion)"
    log_info "gcc: ${ver}"
    printf '%s' "${ver}"
}

# assert_nvcc_cuda_match — assert nvcc major version matches CUDA_TARGET major.
# WARN (do not silently proceed) on mismatch; die only if nvcc is absent AND
# the caller demanded a source build.
#   $1 = "required" to make a missing nvcc fatal (source builds). Default: warn.
assert_nvcc_cuda_match() {
    local mode="${1:-warn}"
    local nvcc_ver target_major nvcc_major
    nvcc_ver="$(detect_nvcc_version)"
    target_major="${CUDA_TARGET%%.*}"

    if [[ -z "${nvcc_ver}" ]]; then
        if [[ "${mode}" == "required" ]]; then
            die "nvcc missing but a source build (mmcv-full / custom op) needs CUDA ${CUDA_TARGET} on PATH. Install the CUDA ${CUDA_TARGET} toolkit and re-run."
        fi
        log_warn "nvcc missing; cannot verify CUDA major == ${target_major}."
        return 0
    fi

    nvcc_major="${nvcc_ver%%.*}"
    if [[ "${nvcc_major}" != "${target_major}" ]]; then
        log_warn "nvcc major (${nvcc_major}) != target CUDA major (${target_major}, from CUDA_TARGET=${CUDA_TARGET})."
        log_warn "mmcv-full / custom-op builds may link against the wrong CUDA. Set CUDA_TARGET or fix PATH to match. NOT aborting (research-stage)."
    else
        log_info "nvcc major matches target CUDA major (${nvcc_major})."
    fi
}

# ---------------------------------------------------------------------------
# venv helpers.
# ---------------------------------------------------------------------------

# venv_path <Repo> — echo the locked per-track venv path: <REPO_ROOT>/<Repo>/.venv
venv_path() {
    local repo="$1"
    printf '%s/%s/.venv' "${REPO_ROOT}" "${repo}"
}

# create_venv <Repo> — create <Repo>/.venv with PYTHON_BIN (idempotent).
create_venv() {
    local repo="$1" vp
    vp="$(venv_path "${repo}")"
    [[ -d "${REPO_ROOT}/${repo}" ]] || die "vendored repo not found: ${REPO_ROOT}/${repo}"
    if [[ -d "${vp}" && -f "${vp}/bin/activate" ]]; then
        log_info "venv exists, reusing: ${vp}"
    else
        command -v "${PYTHON_BIN}" >/dev/null 2>&1 \
            || die "${PYTHON_BIN} not found — install Python 3.8 (Ada baseline) or override PYTHON_BIN."
        log_info "creating venv: ${vp} (${PYTHON_BIN})"
        "${PYTHON_BIN}" -m venv "${vp}"
    fi
    # shellcheck disable=SC1091
    source "${vp}/bin/activate"
    python -m pip install --upgrade pip setuptools wheel
    log_info "active venv: ${VIRTUAL_ENV:-unknown}"
}

# activate_venv <Repo> — activate an existing per-track venv (acceptance phase).
activate_venv() {
    local repo="$1" vp
    vp="$(venv_path "${repo}")"
    [[ -f "${vp}/bin/activate" ]] \
        || die "venv missing: ${vp} — run the matching setup_<track>.sh first."
    # shellcheck disable=SC1091
    source "${vp}/bin/activate"
    log_info "active venv: ${VIRTUAL_ENV:-unknown}"
}

# install_torch — install the Ada-baseline torch + torchvision from the cu118 index.
install_torch() {
    log_step "installing ${TORCH_SPEC} + ${TORCHVISION_SPEC} (index: ${TORCH_CU_INDEX})"
    python -m pip install "${TORCH_SPEC}" "${TORCHVISION_SPEC}" \
        --index-url "${TORCH_CU_INDEX}"
}

# build_mmcv_full <version> — build mmcv-full from source at tag v<version> for sm_89.
# There are no prebuilt cu118/torch2.1 wheels for mmcv 1.x, so we ALWAYS build.
# Fails loud with a pointer to the acceptance doc — never masks.
build_mmcv_full() {
    local version="$1"
    local src="${REPO_ROOT}/.mmcv_src/mmcv-${version}"
    log_step "building mmcv-full==${version} from source (TORCH_CUDA_ARCH_LIST=${TORCH_CUDA_ARCH_LIST}, MMCV_WITH_OPS=${MMCV_WITH_OPS})"
    assert_nvcc_cuda_match required

    mkdir -p "${REPO_ROOT}/.mmcv_src"
    if [[ ! -d "${src}/.git" ]]; then
        git clone --depth 1 --branch "v${version}" "${MMCV_REPO}" "${src}" \
            || die "git clone of mmcv v${version} failed. mmcv-1.x-on-torch-2.x is the hardest step — see docs/ops/env_acceptance_<track>.md."
    fi
    (
        cd "${src}"
        MMCV_WITH_OPS="${MMCV_WITH_OPS}" TORCH_CUDA_ARCH_LIST="${TORCH_CUDA_ARCH_LIST}" \
            python -m pip install -v -e .
    ) || die "mmcv-full==${version} source build FAILED. This is the known mmcv-1.x/torch-2.1 port wall — iterate on the server and record findings in the acceptance doc. NOT masked."
    log_info "mmcv-full==${version} built + installed."
}
