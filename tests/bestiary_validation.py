#!/usr/bin/env python3
"""Static integrity checks for DEADONION's ten-entry bestiary and six-frame atlases."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
MAIN = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
IDS = [
    "hollowling", "thorn_stalker", "ash_wraith", "root_crowned",
    "mirror_abbess", "eclipse_seraph", "crownroot_warden",
    "glass_choir_matron", "nullstar_archon", "afterglow_guardian",
]
NAMES = [
    "HOLLOWLING", "THORN STALKER", "ASH WRAITH", "THE ROOT-CROWNED",
    "THE MIRROR ABBESS", "THE ECLIPSE SERAPH", "CROWNROOT WARDEN",
    "GLASS CHOIR MATRON", "NULLSTAR ARCHON", "AFTERGLOW GUARDIAN",
]

def require(condition: bool, message: str) -> None:
    if not condition:
        raise SystemExit("BESTIARY VALIDATION: FAIL: " + message)

def function_body(name: str, next_name: str) -> str:
    start = MAIN.find("func " + name + "(")
    end = MAIN.find("func " + next_name + "(", start + 1)
    require(start >= 0 and end > start, f"function boundary missing: {name}")
    return MAIN[start:end]

gallery = function_body("_bestiary_gallery_ids", "_bestiary_gallery_names")
require(all(f'"{entry}"' in gallery for entry in IDS), "gallery ID list is incomplete")
require(len(re.findall(r'"[a-z_]+"', gallery)) == len(IDS), "gallery must contain exactly ten IDs")

for entry in IDS:
    atlas = ROOT / "assets" / "bestiary" / f"{entry}_atlas.svg"
    require(atlas.is_file(), f"missing portrait atlas: {atlas.relative_to(ROOT)}")
    try:
        root = ET.parse(atlas).getroot()
    except ET.ParseError as exc:
        raise SystemExit(f"BESTIARY VALIDATION: FAIL: malformed {atlas.name}: {exc}")
    width = int(root.attrib.get("width", "0").replace("px", ""))
    height = int(root.attrib.get("height", "0").replace("px", ""))
    require((width, height) == (384, 64), f"{atlas.name} must be 384x64 (six 64px frames)")
    require(root.attrib.get("shape-rendering") == "crispEdges", f"{atlas.name} lost crisp pixel rendering")

origin_start = MAIN.find('var origins := {', MAIN.find("func _unlock_bestiary_origin"))
origin_end = MAIN.find("\n\t}", origin_start)
require(origin_start >= 0 and origin_end > origin_start, "origin dictionary missing")
origin_block = MAIN[origin_start:origin_end]
for entry in IDS:
    require(f'"{entry}":' in origin_block, f"origin record missing: {entry}")

gallery_update = function_body("_update_bestiary_gallery", "_museum_rare_record_unlocked")
require('"PORTRAIT", "PHASE I", "PHASE II", "PHASE III", "ATTACK I", "ATTACK II"' in gallery_update,
        "gallery labels do not cover portrait, three phases and two attack previews")
require("Rect2(bestiary_gallery_frame * 64, 0, 64, 64)" in gallery_update,
        "gallery frame selection is not aligned to 64px atlas cells")

portrait_animation = function_body("_update_bestiary_portrait_animation", "_update_bestiary_journal")
for token in ["frame = 0", "frame = 1 +", "frame = 4 +", "Rect2(frame * 64, 0, 64, 64)"]:
    require(token in portrait_animation, f"journal animation frame logic missing: {token}")

arena_phase = function_body("_arena_boss_phase", "_arena_boss_hp")
secret_phase = function_body("_secret_boss_phase", "_update_secret_arena_boss")
require("maximum * 2 / 3" in arena_phase and "maximum / 3" in arena_phase and "return 4" in arena_phase,
        "arena boss phase thresholds or flawless fourth phase changed unexpectedly")
require("hp > 8" in secret_phase and "hp > 4" in secret_phase,
        "secret boss three-phase thresholds are incomplete")

for token in [
    "root_bloom", "root_lash", "seedfall", "mirror_lance", "mirror_split",
    "shard_rain", "eclipse_wave", "cross", "starfall", "crown_bloom",
    "thorn_arc", "root_cage", "glass_chorus", "mirror_step", "shard_hymn",
    "null_pulse", "void_orbit",
]:
    require(f'"{token}"' in MAIN, f"boss pattern missing: {token}")

print("BESTIARY VALIDATION: PASS")
print("Entries: 10/10; portraits: 10/10 valid six-frame 384x64 SVG atlases")
print("Journal: portrait + three phase frames + two attack preview frames")
print("Origins: 10/10; arena bosses: three vitality phases + optional flawless phase IV")
print("Secret bosses: three vitality phases; all configured boss pattern identifiers present")
