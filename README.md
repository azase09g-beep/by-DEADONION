# DEADONION

Android-first gothic fantasy pixel adventure made with Godot 4.

## Current prototype
- 480×270 logical canvas and crisp pixel rendering.
- Three explorable rooms: Hollow Sanctum, Rootbound Vestibule and the hidden Veiled Reliquary.
- 16 individual mage PNG frames (four directions × four animation frames).
- Six-slot satchel with item descriptions and three equipment categories: charm, focus and cloak.
- Equipped relics apply movement bonuses, with a combined cap.
- Selected items can be equipped, unequipped or dropped to free inventory space.
- Three treasure chests contain unique equipment rewards; chest states persist.
- Three independent save slots.
- Existing `user://deadonion_save.cfg` progress is migrated into save slot 1 when that slot is first loaded.
- Persistent inventory, equipment, opened chests, room, altar and secret-passage state.
- Follow camera, player collision and Android virtual joystick / interaction controls.

## Controls
- **WASD / arrows** — move.
- **E** — interact with altars, pickups, chests and passages.
- **I** — open or close the satchel.
- Select an item and use **EQUIP** or **DROP**.
- Select **SAVE 1 / SAVE 2 / SAVE 3** to switch independent progress slots.
- On Android, use the virtual joystick, interaction button and BAG button.

## Exploration
The Rootbound Key reveals a hidden seam in the Rootbound Vestibule. Interact with it to enter the Veiled Reliquary. Its chest holds a rare mantle. The archway leads back to the vestibule.

## Open
Import `project.godot` in Godot 4.4 or newer and run the main scene. Mage frames are stored in `assets/sprites/mage/`.

## Verification
Latest source files were read back from GitHub after editing. Static source checks confirm the equipment, chest, secret-room and save-slot hooks are present. Godot is not installed in the current work environment, so editor parsing, live gameplay, save-slot switching and Android touch tests remain pending.
