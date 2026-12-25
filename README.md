# DEADONION

Android-first gothic fantasy pixel adventure made with Godot 4.

## Current prototype
- 480×270 logical canvas and crisp pixel rendering.
- Two connected crypt rooms with distinct floor patterns and props.
- Mage animation generator creates **16 separate 24×32 PNG frames** (4 directions × 4 frames) in `user://mage_frames/` on first launch; animation uses nearest-neighbour filtering.
- Six-slot inventory with five unique relics and individual descriptions.
- Inventory, collected pickups, current room and altar state persist in `user://deadonion_save.cfg`.
- Follow camera with room bounds and player collision.
- Android virtual joystick and on-screen interaction button.
- Keyboard movement (WASD/arrows), interaction (E), inventory toggle (I).

## Inventory and exploration
Open the satchel with **I** or the on-screen BAG button. Select a slot to read its description. Pickups are distributed between the Hollow Sanctum and Rootbound Vestibule. Collected items remain collected after changing rooms and relaunching the game.

## Open
Import `project.godot` in Godot 4.4 or newer and run the main scene. On first launch, the game writes its 16 generated PNG animation frames into the app's user-data folder.

## Verification
GitHub source files were read back after editing. The Godot executable is not available in the current environment, so editor startup, save/load runtime behavior, and Android touch testing remain pending.
