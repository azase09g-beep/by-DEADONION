# DEADONION

Android-first gothic fantasy pixel adventure made with Godot 4.

## Current prototype
- 480×270 logical canvas and crisp pixel rendering.
- Two connected crypt rooms with distinct floor patterns and props.
- **16 committed PNG mage frames**, each 24×32 pixels: four directions × four animation frames.
- Mage frames are loaded as separate textures and animated with nearest-neighbour filtering.
- Six-slot inventory with five unique relics and individual descriptions.
- Inventory, collected pickups, current room and altar state persist in `user://deadonion_save.cfg`.
- Follow camera with room bounds and player collision.
- Android virtual joystick and on-screen interaction button.
- Keyboard movement (WASD/arrows), interaction (E), inventory toggle (I).

## Inventory and exploration
Open the satchel with **I** or the on-screen BAG button. Select a slot to read its description. Pickups are distributed between the Hollow Sanctum and Rootbound Vestibule. Collected items remain collected after changing rooms and relaunching the game.

## Open
Import `project.godot` in Godot 4.4 or newer and run the main scene. The 16 PNG files are stored in `assets/sprites/mage/`.

## Verification
GitHub source and PNG files were read back after editing. The Godot executable is not available in the current environment, so editor startup, save/load runtime behavior, and Android touch testing remain pending.
