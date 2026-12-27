#!/usr/bin/env python3
"""Static integrity checks for DEADONION's 22-room interactive sprite layer."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
main = (root / "scripts/main.gd").read_text(encoding="utf-8")
atlas_path = root / "assets/environment/deadonion_interactive_atlas.svg"
atlas = ET.parse(atlas_path).getroot()
assert atlas.attrib.get("width") == "192", "interactive atlas width must be 192 px"
assert atlas.attrib.get("height") == "704", "interactive atlas height must be 704 px"
assert atlas.attrib.get("viewBox") == "0 0 192 704", "unexpected atlas viewBox"

helper_start = main.index("func _draw_room_interactives()")
helper_end = main.find("\nfunc ", helper_start + 8)
helper = main[helper_start:helper_end]
labels = re.findall(r"^\t\t(\d+(?:,\s*\d+)*):$", helper, flags=re.MULTILINE)
rooms = {int(part.strip()) for label in labels for part in label.split(",")}
assert rooms == set(range(22)), f"room coverage mismatch: {sorted(rooms)}"
assert "_draw_room_interactives()" in main[main.index("func _draw()"):main.index("func _draw_companion_target_effect")]
assert "INTERACTIVE_ATLAS" in main and "draw_texture_rect_region(INTERACTIVE_ATLAS" in main
assert "_draw_interactive_sprite(4, point" in main, "pickups must use atlas sprites"
assert "_draw_interactive_sprite(3, point" in main, "chests must use atlas sprites"
assert "Vector2(320, 90)" in helper, "boss victory portal anchor missing"
assert "_post_arena_rune_points(room_index)" in helper, "secret chamber rune anchors missing"
assert "Vector2(320, 245)" in helper, "secret chamber memory seal anchor missing"
assert "Vector2(320, 326)" not in helper, "throne return sprite must not duplicate its scene sprite"
assert "CollisionShape" not in helper and "add_child(" not in helper
assert "puzzle_states[" not in helper and "record_event(" not in helper
pickup_func = main[main.index("func _get_nearby_pickup()"):]
pickup_func = pickup_func[:pickup_func.find("\nfunc ")]
chest_func = main[main.index("func _get_nearby_chest()"):]
chest_func = chest_func[:chest_func.find("\nfunc ")]
assert "distance_to(pickup.position) < 42.0" in pickup_func
assert "distance_to(chest.position) < 44.0" in chest_func
assert "Vector2(580, 140)" in helper, "Conservatory living-wall interaction sprite missing"
assert "Vector2(480, 120)" in helper and "Vector2(480, 175)" in helper

effect_start = main.index("func _draw_interactive_pixel_effect(")
effect_end = main.find("\nfunc ", effect_start + 8)
effects = main[effect_start:effect_end]
for kind, label in enumerate(("rune", "seal", "mirror gate", "altar", "relic", "portal")):
    assert f"\t\t{kind}:" in effects, f"{label} animation missing"
assert "cycle < 0.62" in effects, "seal break burst animation missing"
assert "ambient_clock" in effects and "draw_arc(" in effects, "animated light/ring effects missing"
assert "draw_texture_rect_region(INTERACTIVE_ATLAS" in main


environment_start = main.index("func _draw_environmental_motion()")
environment_end = main.find("\\nfunc ", environment_start + 8)
assert environment_end > environment_start, "environment helper boundary missing"
environment = main[environment_start:environment_end]
for feature in ("water_rooms", "root_rooms", "mushroom_rooms", "reflection_rooms", "waterfall_rooms"):
    assert feature in environment, f"environment feature set missing: {feature}"
for effect in ("fog_index", "dust_index", "root_index", "mushroom_index", "fall_index", "reflection_index"):
    assert f"for {effect} in range(" in environment, f"bounded {effect} loop missing"
assert "_draw_environmental_motion()" in main[main.index("func _draw()"):main.index("func _draw_companion_target_effect")]
process_start = main.index("func _process")
process_end = main.find("\\nfunc ", process_start + 8)
assert process_end > process_start, "process function boundary missing"
assert "queue_redraw()" in main[process_start:process_end]
assert "add_child(" not in environment and "instantiate(" not in environment

print("Environment motion: waterfalls, roots, mushrooms, dust, fog and reflections")
print("Animation states: rune, seal fracture, mirror gate, altar, relic, portal")
print("Interactive atlas: 192x704 SVG parsed successfully")
print("Room coverage: 22/22")
print("Pickup/chest visuals: atlas-backed")
print("Boss and secret chamber anchors: present")
print("Interaction radii: pickups 42 px, chests 44 px (unchanged)")
print("Collision and puzzle mutation: absent from visual helper")
