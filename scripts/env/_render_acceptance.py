#!/usr/bin/env python3
"""_render_acceptance.py — render docs/ops/env_acceptance_<track>.md from probe JSON.

Internal helper for accept_<track>.sh. Reads the probe_env.py JSON object (from a
file or stdin), plus track metadata passed as flags, and writes the acceptance
markdown.

Doc-language convention (file lives under docs/): Chinese section headers,
English technical values/tables.

Usage:
    _render_acceptance.py --track bevdet --probe-json probe.json \\
        --config <cfg> --model-smoke "<status>" --data-smoke "<status>" \\
        --out docs/ops/env_acceptance_bevdet.md
"""
from __future__ import annotations

import argparse
import datetime
import json
import sys
from typing import Any, Dict

# Track -> (display name, SPDX license, upstream license note).
TRACK_META: Dict[str, Dict[str, str]] = {
    "bevdet": {"name": "BEVDet", "license": "Apache-2.0"},
    "streampetr": {"name": "StreamPETR", "license": "Apache-2.0"},
    "sparse4d": {"name": "Sparse4D", "license": "MIT"},
    "bevformer": {"name": "BEVFormer", "license": "Apache-2.0"},
}


def _g(d: Any, *keys: str, default: str = "n/a") -> Any:
    cur = d
    for k in keys:
        if not isinstance(cur, dict) or k not in cur:
            return default
        cur = cur[k]
    return cur


def render(probe: Dict[str, Any], args: argparse.Namespace) -> str:
    track = args.track
    meta = TRACK_META[track]
    core = probe.get("core", {})
    ops = probe.get("ops", {})
    now = datetime.date.today().isoformat()

    torch_block = core.get("torch", {})
    if isinstance(torch_block, dict):
        torch_ver = torch_block.get("version", "n/a")
        torch_cuda = torch_block.get("cuda", "n/a")
        dev_cap = torch_block.get("device_capability", "n/a")
        ada_ok = torch_block.get("ada_sm89_ok", False)
    else:
        torch_ver = str(torch_block)
        torch_cuda = dev_cap = "n/a"
        ada_ok = False

    lines = []
    lines.append("# {} 环境验收报告 (R1, Ada / sm_89)".format(meta["name"]))
    lines.append("")
    lines.append("> 自动生成自 `scripts/env/accept_{}.sh`。验收时间: {}。".format(track, now))
    lines.append("> 数值为 English 技术值；章节标题为中文（遵循 docs/ 语言约定）。")
    lines.append("")
    lines.append("## 版本矩阵 (version matrix)")
    lines.append("")
    lines.append("| Component | Version / Status |")
    lines.append("|---|---|")
    lines.append("| python | {} |".format(core.get("python", "n/a")))
    lines.append("| torch | {} |".format(torch_ver))
    lines.append("| torch.version.cuda | {} |".format(torch_cuda))
    lines.append("| torchvision | {} |".format(core.get("torchvision", "n/a")))
    lines.append("| mmcv-full | {} |".format(core.get("mmcv", "n/a")))
    lines.append("| mmdet | {} |".format(core.get("mmdet", "n/a")))
    lines.append("| mmdet3d | {} |".format(core.get("mmdet3d", "n/a")))
    lines.append("| mmsegmentation | {} |".format(core.get("mmseg", "n/a")))
    lines.append("| nvcc | {} |".format(core.get("nvcc", "n/a")))
    lines.append("| gcc | {} |".format(core.get("gcc", "n/a")))
    lines.append("| nvidia-smi | {} |".format(core.get("nvidia_smi", "n/a")))
    lines.append("")
    lines.append("## 设备能力 (device capability)")
    lines.append("")
    lines.append("- device capability: `{}` (expect `[8, 9]` on RTX 4090 D)".format(dev_cap))
    lines.append("- Ada sm_89 OK: **{}**".format("yes" if ada_ok else "NO"))
    lines.append("")
    lines.append("## 自定义算子状态 (custom-op status, 4-op)")
    lines.append("")
    lines.append("| Op | Status |")
    lines.append("|---|---|")
    if ops:
        for name, status in ops.items():
            lines.append("| {} | {} |".format(name, status))
    else:
        lines.append("| (none) | n/a |")
    lines.append("")
    lines.append(
        "> `import-only` 含义 (meaning): compiled & importable; the Ada (sm_89) "
        "kernel LAUNCH is NOT exercised by the probe. It is NOT a statement about "
        "TensorRT / export / runtime-on-Ada readiness. The real kernel launch is "
        "exercised by the build_model dry-run + eval-smoke below."
    )
    lines.append("")
    lines.append("## 验收冒烟 (acceptance smoke)")
    lines.append("")
    lines.append("- config: `{}`".format(args.config))
    lines.append("- model dry-run (config-load + build_model): **{}**".format(args.model_smoke))
    lines.append("- data-smoke (eval, requires NUSC_MINI + CKPT): **{}**".format(args.data_smoke))
    lines.append("")
    lines.append("## 第三方许可 (license row — copy of THIRD_PARTY_LICENSES.md)")
    lines.append("")
    lines.append("| Repo | License |")
    lines.append("|---|---|")
    lines.append("| `{}/` | {} |".format(meta["name"], meta["license"]))
    lines.append("")
    lines.append("> 规范追踪源 (canonical tracker): `THIRD_PARTY_LICENSES.md`。本表为副本。")
    lines.append("")
    return "\n".join(lines)


def main(argv=None) -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--track", required=True, choices=sorted(TRACK_META))
    p.add_argument("--probe-json", default="-", help="probe JSON file, or '-' for stdin.")
    p.add_argument("--config", required=True)
    p.add_argument("--model-smoke", required=True)
    p.add_argument("--data-smoke", required=True)
    p.add_argument("--out", required=True)
    args = p.parse_args(argv)

    # Read the probe JSON. Missing/unreadable file is itself an invalid-probe
    # condition (P2): we still render a diagnostic doc, then exit non-zero.
    probe_error = ""
    raw = ""
    if args.probe_json == "-":
        raw = sys.stdin.read()
    else:
        try:
            with open(args.probe_json, "r", encoding="utf-8") as fh:
                raw = fh.read()
        except OSError as exc:
            probe_error = "probe JSON unreadable: {}".format(exc)

    probe: Dict[str, Any] = {"core": {}, "ops": {}}
    if not probe_error:
        if not raw.strip():
            probe_error = "probe JSON file was empty"
        else:
            try:
                probe = json.loads(raw)
            except json.JSONDecodeError as exc:
                probe_error = "failed to parse probe JSON: {}".format(exc)

    # P4: well-formed JSON with the wrong schema (e.g. top-level list `[]`, or a
    # dict whose `core`/`ops` are non-dict like `{"core":"fatal"}`) must take the
    # SAME diagnostic-first-then-nonzero path as P2 — NOT crash render(). Validate
    # shape after parse: require a top-level dict; coerce missing/non-dict
    # `core`/`ops` to `{}`. Preserve other safe top-level keys when the top level
    # is already a dict.
    if not probe_error:
        if not isinstance(probe, dict):
            probe_error = "probe JSON top-level was {}, expected object".format(
                type(probe).__name__
            )
            probe = {"core": {}, "ops": {}}
        else:
            bad = [
                k for k in ("core", "ops")
                if k in probe and not isinstance(probe[k], dict)
            ]
            if bad:
                probe_error = "probe JSON had non-dict {}".format(
                    ", ".join("`{}`".format(k) for k in bad)
                )
                for k in bad:
                    probe[k] = {}
            probe.setdefault("core", {})
            probe.setdefault("ops", {})

    # `_fatal` in core means the probe ran but could not complete — treat as an
    # invalid probe for gate purposes (the diagnostic banner makes it explicit).
    fatal = isinstance(probe, dict) and isinstance(probe.get("core"), dict) \
        and "_fatal" in probe["core"]

    md = render(probe, args)
    # P2: render-first is preserved. On an invalid/empty/unreadable probe (or a
    # _fatal core), prepend a DIAGNOSTIC banner so the doc clearly states the
    # probe artifact was invalid, write it, THEN exit non-zero.
    if probe_error or fatal:
        banner = [
            "> **DIAGNOSTIC — 探针无效 (INVALID PROBE)**: "
            "the probe JSON was invalid / empty / unreadable, or the core probe "
            "reported `_fatal`. The version matrix below is NOT trustworthy. "
            "Acceptance MUST be treated as FAILED.",
        ]
        if probe_error:
            banner.append("> reason: {}".format(probe_error))
        if fatal:
            banner.append("> note: probe core emitted `_fatal` (probe could not run).")
        banner.append("")
        md = "\n".join(banner) + "\n" + md

    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(md)
    print("wrote {}".format(args.out), file=sys.stderr)

    if probe_error or fatal:
        print(probe_error or "probe core reported _fatal", file=sys.stderr)
        print(
            "INVALID PROBE: diagnostic acceptance doc written; exiting non-zero.",
            file=sys.stderr,
        )
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
