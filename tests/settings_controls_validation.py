#!/usr/bin/env python3
"""Static coverage for graphics profiles and Isaac-style PC input separation."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
main = (root / "scripts/main.gd").read_text(encoding="utf-8")
settings = (root / "scripts/settings_manager.gd").read_text(encoding="utf-8")
project = (root / "project.godot").read_text(encoding="utf-8")
workflow = (root / ".github/workflows/godot-validation.yml").read_text(encoding="utf-8")

for profile in ("LOW", "MEDIUM", "HIGH"):
    assert f'"{profile}": {{' in settings, f"missing graphics profile: {profile}"
for field in ("redraw_interval", "room_motes", "fog_layers", "dust_motes", "root_count",
              "mushroom_count", "waterfall_count", "drops_per_waterfall",
              "reflection_count", "glow_strength"):
    assert field in settings, f"quality profile missing {field}"
assert "user://deadonion_settings.cfg" in settings
assert 'config.set_value("graphics", "quality", quality)' in settings
assert 'config.set_value("controls", "bindings", bindings)' in settings
assert "func apply_bindings()" in settings and "InputMap.action_add_event" in settings

# All movement defaults are WASD only; arrows have their own aiming actions.
move_blocks = re.findall(r"(?ms)^(move_(?:up|down|left|right))=\{(.*?)^\}", project)
assert len(move_blocks) == 4, "project.godot must define four movement actions"
for action, body in move_blocks:
    assert "physical_keycode" in body, f"{action} missing keyboard event"
    assert not any(code in body for code in ("4194311", "4194313", "4194320", "4194322")), f"{action} must not consume arrow keys"
for action in ("aim_up", "aim_down", "aim_left", "aim_right", "ability_cycle", "pause", "drop_item", "fullscreen_toggle"):
    assert f'"{action}"' in settings, f"missing PC action {action}"

for required in ("_build_settings_panel()", "_open_settings()", "_close_settings()",
                 'settings_manager.call("get_quality_profile")', "aim_direction",
                 "Input.is_action_just_pressed(\"ability_cycle\")",
                 "Input.is_action_just_pressed(\"fullscreen_toggle\")"):
    assert required in main, f"main integration missing: {required}"

environment_start = main.index("func _draw_environmental_motion()")
environment_end = main.find("\\nfunc ", environment_start + 8)
environment = main[environment_start:environment_end]
for count_name in ("fog_layers", "dust_motes", "root_count", "mushroom_count",
                   "waterfall_count", "drops_per_waterfall", "reflection_count"):
    assert count_name in environment, f"environment quality does not scale {count_name}"
assert "glow_strength" in main, "quality must scale glow strength"
assert 'settings_manager.call("get_quality_profile")' in main

for maximum in (4, 14, 5, 5, 2, 6, 9):
    assert re.search(rf"range\({maximum}\)", environment), f"missing bounded maximum loop {maximum}"
assert "ambient_redraw_accumulator >= redraw_interval" in main
assert "_is_desktop_build()" in main, "platform-specific HUD selection missing"
assert "touch_controls.visible = not _is_desktop_build()" in main, "Android touch controls must be hidden on PC"
assert "interact_button.visible = not _is_desktop_build()" in main, "touch interaction button must be hidden on PC"
assert "PCControlsHint" in main and "MOUSE AIM" in main, "PC control hint missing"
assert "MOUSE_BUTTON_RIGHT" in main and "get_global_mouse_position()" in main, "mouse aim / relic action missing"
assert 'message_label.text.replace("E / TAP", "E")' in main, "PC prompts still expose touch wording"
assert "func _apply_desktop_ui_layout()" in main, "desktop UI layout helper missing"
assert "startup_panel.position = (viewport_size - startup_panel.size) * 0.5" in main, "desktop start menu must be centered"
assert "settings_panel.position = (viewport_size - settings_panel.size) * 0.5" in main, "desktop settings must be centered"
assert "journal_panel.position = Vector2((viewport_size.x - journal_panel.size.x) * 0.5" in main, "desktop journal must be centered"
assert "message_label.position = Vector2(inventory_label.position.x + inventory_label.size.x + 12.0, 8)" in main, "desktop interaction prompt must clear inventory status"
assert "rail_width := minf(100.0, maxf(76.0, safe_width * 0.18))" in main, "responsive action rail width missing"
assert "message_label.size = Vector2(maxf(120.0, rail_x - message_label.position.x - 12.0), 34)" in main, "desktop interaction prompt must fit between HUD columns"
assert "settings_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO" in main, "desktop settings must remain scrollable"
assert "PC CONTROLS · WASD MOVE · MOUSE AIM" in main, "desktop settings hint must match mouse aiming"
assert "get_viewport().size_changed.connect(_apply_desktop_ui_layout)" in main, "desktop layout must update on viewport resize"
assert "inventory_width := minf(252.0, maxf(188.0, safe_width * 0.42))" in main, "responsive inventory width missing"
assert "journal_width := minf(340.0, maxf(244.0, safe_width * 0.62))" in main, "responsive journal width missing"
assert 'inventory_scroll.name = "InventoryPanelScroll" if _is_desktop_build()' in main, "desktop inventory scroll container missing"
assert 'journal_panel_scroll.name = "JournalPanelScroll" if _is_desktop_build()' in main, "desktop journal scroll container missing"
assert "func _desktop_panel_style(fill: Color)" in main and "style.set_corner_radius_all(0)" in main and "style.set_border_width_all(3)" in main and "style.shadow_size = 8" in main, "pixel-edged desktop panel styling missing"
assert "func _apply_desktop_button_skin(button: Button)" in main and 'button.add_theme_stylebox_override("hover", hover)' in main, "dark pixel-art desktop button states missing"
assert "child.custom_minimum_size.x = content_width" in main, "inventory/journal child controls must shrink with panel width"
assert "inventory_width := minf(276.0, maxf(216.0, safe_width * 0.38))" in main and "journal_width := minf(380.0, maxf(260.0, safe_width * 0.58))" in main, "responsive inventory/journal panel sizing missing"
assert "window/size/window_width_override=1280" in project
assert "window/size/window_height_override=720" in project
assert "pc_controls_smoke.gd" in workflow
assert "settings_controls_smoke.gd" in workflow
assert "settings_controls_validation.py" in workflow
print("Graphics profiles: LOW / MEDIUM / HIGH")
print("Environment budgets: bounded and profile-driven")
print("PC input: movement and directional aiming are separated")
print("Settings: persistent quality and key bindings")

assert '"attack": KEY_F' in settings, "basic attack must have a remappable F default"
assert "F / LMB ATTACK" in main and "_perform_basic_attack()" in main, "PC basic attack controls missing"
assert "basic_attack_button.visible = not _is_desktop_build()" in main, "Android attack button must stay mobile-only"

assert '"heavy_attack": KEY_G' in settings and '"dodge": KEY_C' in settings, "heavy attack and dodge defaults missing"
assert "func _perform_heavy_attack()" in main and "func _perform_dodge()" in main, "heavy attack / dodge implementation missing"
assert "melee_combo_count = mini(melee_combo_count + 1, 3)" in main, "three-hit melee combo counter missing"
assert "enemy.hit_flash = 0.20" in main and "hit_flash > 0.0" in main, "enemy hit animation feedback missing"
