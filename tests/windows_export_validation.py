#!/usr/bin/env python3
"""Verify the Windows x64 export preset and the resulting PE executable."""
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[1]
preset = (root / "export_presets.cfg").read_text(encoding="utf-8")
project = (root / "project.godot").read_text(encoding="utf-8")

start = preset.find("[preset.1]")
assert start >= 0, "Windows export preset [preset.1] is missing"
windows_preset = preset[start:]
for required in (
    'name="Windows Desktop"',
    'platform="Windows Desktop"',
    'export_path="build/windows/DEADONION.exe"',
    'binary_format/embed_pck=true',
    'binary_format/architecture="x86_64"',
):
    assert required in windows_preset, f"Windows preset does not contain: {required}"
assert '[application]' in project and 'run/main_scene="res://scenes/main.tscn"' in project
assert 'config/name="DEADONION"' in project

if len(sys.argv) > 1:
    executable = Path(sys.argv[1])
    assert executable.is_file(), f"Windows executable missing: {executable}"
    data = executable.read_bytes()
    assert len(data) > 1_000_000, "exported Windows executable is unexpectedly small"
    assert data[:2] == b"MZ", "export is not a Windows PE executable (missing MZ header)"
    assert len(data) >= 0x40, "truncated DOS header"
    pe_offset = int.from_bytes(data[0x3C:0x40], "little")
    assert pe_offset + 6 <= len(data), "invalid PE header offset"
    assert data[pe_offset:pe_offset + 4] == b"PE\0\0", "invalid PE signature"
    machine = int.from_bytes(data[pe_offset + 4:pe_offset + 6], "little")
    assert machine == 0x8664, f"expected x86_64 PE machine 0x8664, got 0x{machine:04x}"
    print(f"Windows PE x86_64: valid ({len(data):,} bytes)")
else:
    print("Windows export preset: x86_64, embedded PCK")
