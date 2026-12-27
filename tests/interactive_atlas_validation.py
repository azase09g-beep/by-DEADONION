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
environment_end = main.find("\nfunc ", environment_start + 8)
assert environment_end > environment_start, "environment helper boundary missing"
environment = main[environment_start:environment_end]
for feature in ("water_rooms", "root_rooms", "mushroom_rooms", "reflection_rooms", "waterfall_rooms"):
    assert feature in environment, f"environment feature set missing: {feature}"
for effect in ("fog_index", "dust_index", "root_index", "mushroom_index", "fall_index", "reflection_index"):
    assert f"for {effect} in range(" in environment, f"bounded {effect} loop missing"
assert "_draw_environmental_motion()" in main[main.index("func _draw()"):main.index("func _draw_companion_target_effect")]
process_start = main.index("func _process")
process_end = main.find("\nfunc ", process_start + 8)
assert process_end > process_start, "process function boundary missing"
assert "queue_redraw()" in main[process_start:process_end]
assert "add_child(" not in environment and "instantiate(" not in environment


# The environment is a background pass: actor children and interactive markers
# are rendered after it, so it cannot cover the player or interaction sprites.
draw_start = main.index("func _draw() -> void:")
draw_end = main.find("\nfunc ", draw_start + 8)
draw_body = main[draw_start:draw_end]
environment_call = draw_body.index("_draw_environmental_motion()")
for later_layer in ("_draw_pickups()", "_draw_chests()", "_draw_creatures()", "_draw_hostile_creatures()", "_draw_room_interactives()"):
    assert environment_call < draw_body.index(later_layer), f"environment must render below {later_layer}"
scene = (root / "scenes/main.tscn").read_text(encoding="utf-8")
assert '[node name="Main" type="Node2D"]' in scene, "main scene must keep player as a child of the drawing root"
player_start = main.index("func _build_player()")
player_end = main.find("\nfunc ", player_start + 8)
player_builder = main[player_start:player_end]
assert "add_child(player)" in player_builder, "player must remain a child rendered after the root draw pass"
assert "for fog_index in range(4):" in environment and "for dust_index in range(14):" in environment
assert "if root_rooms.has(room_index)" in environment and "if mushroom_rooms.has(room_index)" in environment
assert "if waterfall_rooms.has(room_index)" in environment and "if reflection_rooms.has(room_index)" in environment
# Each requested environment effect must expose a deterministic four-frame state.
for frame_name in ("fog_frame", "root_frame", "mushroom_frame", "water_frame", "drop_frame", "reflection_frame"):
    assert frame_name in environment, f"missing stepped animation state: {frame_name}"
assert "animation_tick := int(floor(ambient_clock * 6.0))" in environment
assert "roundf(fog_x)" in environment and "roundf(dust_x)" in environment
assert "draw_rect(" in environment and "draw_line(" in environment


# Environmental animation budget: bounded draw operations, no gameplay mutation.
for loop_name, maximum in (("fog_index", 4), ("dust_index", 14), ("root_index", 5), ("mushroom_index", 5), ("fall_index", 2), ("drop_index", 6), ("reflection_index", 9)):
    match = re.search(rf"for {loop_name} in range\((\d+)\):", environment)
    assert match and int(match.group(1)) <= maximum, f"unbounded environmental loop: {loop_name}"
for forbidden in ("room_index =", "player.global_position", "player.position", "player.velocity", "inventory_manager.", "add_child(", "instantiate("):
    assert forbidden not in environment, f"environment visual pass must not mutate gameplay state: {forbidden}"
assert "ambient_redraw_accumulator >= redraw_interval" in main, "environment redraw cadence must remain profile-capped"

print("Environmental animation budget: bounded loops and no gameplay mutation")
print("Environment render order: behind player, creatures, pickups and interaction markers")
print("Environment motion: waterfalls, roots, mushrooms, dust, fog and reflections")
print("Animation states: rune, seal fracture, mirror gate, altar, relic, portal")
print("Interactive atlas: 192x704 SVG parsed successfully")
print("Room coverage: 22/22")
print("Pickup/chest visuals: atlas-backed")
print("Boss and secret chamber anchors: present")
print("Interaction radii: pickups 42 px, chests 44 px (unchanged)")
print("Collision and puzzle mutation: absent from visual helper")
