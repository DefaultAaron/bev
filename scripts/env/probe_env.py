#!/usr/bin/env python3
"""probe_env.py — recipe-agnostic env probe for the R1 BEV bake-off.

Runs INSIDE an activated per-track venv. Needs NO dataset.

Emits:
  * a machine-readable JSON object to STDOUT (single line by default; --pretty),
  * a human-readable table to STDERR.

Every check is wrapped so one failure never aborts the table. Per-custom-op
checks record one of: ok | import-only | fail:<msg> | skipped:<reason>.
IMPORTANT: `import-only` means "compiled & importable; the Ada (sm_89) kernel
LAUNCH is NOT exercised here". A .so built for the wrong CUDA arch can still
import; the real kernel launch is exercised downstream by the build_model
dry-run + eval-smoke in accept_*.sh. `import-only` is NOT a statement about
TensorRT / export / runtime-on-Ada readiness.

Usage:
    python probe_env.py [--track bevdet|streampetr|sparse4d|bevformer] [--pretty]
"""
from __future__ import annotations

import argparse
import json
import platform
import subprocess
import sys
import traceback
from typing import Any, Callable, Dict, Optional


# ---------------------------------------------------------------------------
# Safe-check scaffolding.
# ---------------------------------------------------------------------------
def _safe(fn: Callable[[], Any]) -> Any:
    """Run fn(); return its value, or a 'fail:<msg>' string on any exception."""
    try:
        return fn()
    except Exception as exc:  # noqa: BLE001 — intentional: never abort the table
        return "fail:{}: {}".format(type(exc).__name__, str(exc).splitlines()[0] if str(exc) else "")


def _module_version(modname: str) -> Any:
    def _get() -> str:
        mod = __import__(modname, fromlist=["__version__"])
        return getattr(mod, "__version__", "unknown")
    return _safe(_get)


def _cmd_version(args: list[str], pattern: Optional[str] = None) -> Any:
    """Run a CLI version command; return first matching line or 'fail:...'."""
    def _get() -> str:
        out = subprocess.run(
            args, capture_output=True, text=True, timeout=30
        )
        text = (out.stdout or "") + (out.stderr or "")
        if pattern:
            for line in text.splitlines():
                if pattern in line:
                    return line.strip()
        return text.strip().splitlines()[0] if text.strip() else "unknown"
    return _safe(_get)


# ---------------------------------------------------------------------------
# Core (recipe-agnostic) checks.
# ---------------------------------------------------------------------------
def probe_core() -> Dict[str, Any]:
    core: Dict[str, Any] = {}
    core["python"] = platform.python_version()
    core["platform"] = platform.platform()

    def _torch() -> Dict[str, Any]:
        import torch  # noqa: PLC0415
        cap = None
        avail = bool(torch.cuda.is_available())
        if avail:
            cap = list(torch.cuda.get_device_capability())
        return {
            "version": torch.__version__,
            "cuda": torch.version.cuda,
            "cuda_available": avail,
            "device_capability": cap,
            "device_name": torch.cuda.get_device_name(0) if avail else None,
            "ada_sm89_ok": cap == [8, 9],
        }
    core["torch"] = _safe(_torch)

    core["torchvision"] = _module_version("torchvision")
    # mmcv 1.x exposes itself as the importable module name `mmcv`; the pip
    # distribution is `mmcv-full`. Both share the `mmcv` import path.
    core["mmcv"] = _module_version("mmcv")
    core["mmdet"] = _module_version("mmdet")
    core["mmdet3d"] = _module_version("mmdet3d")
    # The installed import name is `mmseg`; the pip distribution is
    # `mmsegmentation`. Probe the import name, render the distribution label.
    core["mmseg"] = _module_version("mmseg")

    core["nvcc"] = _cmd_version(["nvcc", "--version"], pattern="release")
    core["gcc"] = _cmd_version(["gcc", "--version"])
    core["nvidia_smi"] = _cmd_version(
        ["nvidia-smi", "--query-gpu=name,driver_version", "--format=csv,noheader"]
    )
    return core


# ---------------------------------------------------------------------------
# Per-track custom-op CALLABLE checks.
# Each returns: ok | import-only | fail:<msg> | skipped:<reason>
# ---------------------------------------------------------------------------
def _check_bevdet_bevpool() -> str:
    # BEVDet's __init__.py does NOT re-export bev_pool_v2; the function lives in
    # the submodule `bev_pool`. The arch-sensitive signal is the compiled ext
    # `.so` (bev_pool_v2_ext) — import it directly.
    try:
        from mmdet3d.ops.bev_pool_v2.bev_pool import bev_pool_v2  # noqa: F401,PLC0415
    except Exception as exc:  # noqa: BLE001
        return "fail:import bev_pool:{}".format(str(exc).splitlines()[0])
    try:
        import mmdet3d.ops.bev_pool_v2.bev_pool_v2_ext  # noqa: F401,PLC0415
    except Exception as exc:  # noqa: BLE001
        return "fail:import ext:{}".format(str(exc).splitlines()[0])
    # import-only: the compiled ext loaded; the actual Ada kernel launch is NOT
    # exercised here (it is exercised by the build_model dry-run + eval-smoke in
    # accept_*.sh).
    return "import-only"


def _check_streampetr_flashattn() -> str:
    # Optional dependency. Absence must NOT abort setup/acceptance.
    try:
        import flash_attn  # noqa: PLC0415
    except Exception as exc:  # noqa: BLE001
        return "skipped:flash-attn not installed ({})".format(
            str(exc).splitlines()[0]
        )
    ver = getattr(flash_attn, "__version__", "unknown")
    try:
        import torch  # noqa: PLC0415
        if not torch.cuda.is_available():
            return "import-only (v{})".format(ver)
        from flash_attn import flash_attn_func  # noqa: F401,PLC0415
        return "ok (v{})".format(ver)
    except Exception as exc:  # noqa: BLE001
        return "import-only (v{}); call-probe: {}".format(
            ver, str(exc).splitlines()[0]
        )


def _check_sparse4d_defagg() -> str:
    # The deformable-aggregation ext is built via `python setup.py develop` in
    # projects/mmdet3d_plugin/ops. The compiled module name is commonly
    # `deformable_aggregation_ext`; try a couple of import paths.
    candidates = (
        "deformable_aggregation_ext",
        "projects.mmdet3d_plugin.ops.deformable_aggregation_ext",
    )
    last = ""
    for mod in candidates:
        try:
            __import__(mod)
            return "import-only ({})".format(mod)
        except Exception as exc:  # noqa: BLE001
            last = str(exc).splitlines()[0]
    return "fail:import:{}".format(last)


def _check_bevformer_msda() -> str:
    # MSDeformAttn ships inside mmcv-full (no separate op build). Confirm the
    # mmcv ext provides the symbol via ext_loader.
    try:
        from mmcv.utils import ext_loader  # noqa: PLC0415
    except Exception as exc:  # noqa: BLE001
        return "fail:import mmcv.utils.ext_loader:{}".format(
            str(exc).splitlines()[0]
        )
    try:
        ext = ext_loader.load_ext("_ext", ["ms_deform_attn_forward"])
    except Exception as exc:  # noqa: BLE001
        return "fail:load_ext:{}".format(str(exc).splitlines()[0])
    if hasattr(ext, "ms_deform_attn_forward"):
        return "ok (mmcv _ext.ms_deform_attn_forward present)"
    return "fail:symbol ms_deform_attn_forward missing from mmcv _ext"


OP_CHECKS: Dict[str, Dict[str, Callable[[], str]]] = {
    "bevdet": {"bev_pool_v2": _check_bevdet_bevpool},
    "streampetr": {"flash_attn (optional)": _check_streampetr_flashattn},
    "sparse4d": {"deformable_aggregation_ext": _check_sparse4d_defagg},
    "bevformer": {"mmcv ms_deform_attn_forward": _check_bevformer_msda},
}


def probe_ops(track: Optional[str]) -> Dict[str, str]:
    if track is None:
        return {}
    track = track.lower()
    if track not in OP_CHECKS:
        return {"_error": "unknown track: {} (expected one of {})".format(
            track, ", ".join(sorted(OP_CHECKS))
        )}
    results: Dict[str, str] = {}
    for name, fn in OP_CHECKS[track].items():
        results[name] = _safe(fn)
    return results


# ---------------------------------------------------------------------------
# Human table (stderr).
# ---------------------------------------------------------------------------
def render_table(report: Dict[str, Any]) -> str:
    lines = []
    lines.append("=" * 64)
    lines.append("BEV env probe  (track: {})".format(report.get("track") or "core-only"))
    lines.append("=" * 64)
    core = report["core"]
    torch_info = core.get("torch")
    if isinstance(torch_info, dict):
        lines.append("python           : {}".format(core.get("python")))
        lines.append("torch            : {}".format(torch_info.get("version")))
        lines.append("torch.cuda       : {}".format(torch_info.get("cuda")))
        lines.append("cuda available   : {}".format(torch_info.get("cuda_available")))
        lines.append("device cap       : {}  (Ada sm_89 ok: {})".format(
            torch_info.get("device_capability"), torch_info.get("ada_sm89_ok")))
        lines.append("device name      : {}".format(torch_info.get("device_name")))
    else:
        lines.append("torch            : {}".format(torch_info))
        lines.append("python           : {}".format(core.get("python")))
    lines.append("torchvision      : {}".format(core.get("torchvision")))
    lines.append("mmcv(-full)      : {}".format(core.get("mmcv")))
    lines.append("mmdet            : {}".format(core.get("mmdet")))
    lines.append("mmdet3d          : {}".format(core.get("mmdet3d")))
    lines.append("mmsegmentation   : {}".format(core.get("mmseg")))
    lines.append("nvcc             : {}".format(core.get("nvcc")))
    lines.append("gcc              : {}".format(core.get("gcc")))
    lines.append("nvidia-smi       : {}".format(core.get("nvidia_smi")))
    ops = report.get("ops") or {}
    if ops:
        lines.append("-" * 64)
        lines.append("custom-op checks:")
        for name, status in ops.items():
            lines.append("  {:<32}: {}".format(name, status))
    lines.append("=" * 64)
    return "\n".join(lines)


def main(argv: Optional[list[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="BEV env probe (recipe-agnostic).")
    parser.add_argument(
        "--track",
        choices=sorted(OP_CHECKS),
        default=None,
        help="select which custom-op check(s) to run; omit for core-only.",
    )
    parser.add_argument(
        "--pretty", action="store_true", help="pretty-print the JSON to stdout."
    )
    args = parser.parse_args(argv)

    report: Dict[str, Any] = {"track": args.track}
    fatal = False
    try:
        report["core"] = probe_core()
    except Exception:  # noqa: BLE001
        report["core"] = {"_fatal": traceback.format_exc()}
        fatal = True
    report["ops"] = probe_ops(args.track)

    # Human table -> stderr.
    print(render_table(report), file=sys.stderr)
    # Machine-readable -> stdout (ALWAYS emitted first so the artifact survives).
    if args.pretty:
        print(json.dumps(report, indent=2, sort_keys=True))
    else:
        print(json.dumps(report, sort_keys=True))

    # Fail-loud (P1): a `_fatal` means the probe could not run at all — the JSON
    # is written above so the artifact exists, but the process MUST exit non-zero
    # so the acceptance gate cannot proceed on a corrupt-but-zero-exit probe.
    # Per-op `fail:*` statuses are recorded signals consumed by the gate and do
    # NOT by themselves make the probe exit non-zero.
    if fatal:
        print(
            "FATAL: probe core failed to run; JSON emitted with _fatal, "
            "exiting non-zero.",
            file=sys.stderr,
        )
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
