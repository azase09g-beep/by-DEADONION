# DEADONION

Android-first gothic fantasy pixel adventure made with Godot 4.

## Current prototype
- 480×270 logical canvas and crisp pixel rendering.
- Three explorable rooms: Hollow Sanctum, Rootbound Vestibule and the hidden Veiled Reliquary.
- 16 individual mage PNG frames (four directions × four animation frames).
- Six-slot satchel, item descriptions, charm/focus/cloak equipment and three save slots.
- Equipment passives and distinct active relic powers:
  - Ember Locket — Ember Heart, a short movement surge.
  - Ashen Coin — Coinsong, reveals nearby treasure marks.
  - Old Charm — Quiet Ward, reveals rune marks.
  - Sealed Relic — Seal Unbound, traces ancient inscriptions.
  - Moon Shard — Moon Echo, outlines wandering presences.
  - Dusk Focus — Dusk Map, reveals creature paths.
  - Rootweave Mantle — Mothstep, a short movement burst.
- Three original non-hostile presences: Candle Wisp drifts in loops, Rootling patrols and moves away when approached, and Stone Listener slowly follows at a distance.
- Animated environmental details: flickering braziers, drifting motes, pulsing runes and bobbing creature sprites.
- Field Journal with objectives and recent discoveries, saved independently in each of the three save slots.
- Three treasure chests contain unique equipment rewards; chest states persist.
- Existing `user://deadonion_save.cfg` progress migrates into save slot 1; journal milestones are backfilled from existing inventory and world progress.
- Persistent inventory, equipment, opened chests, room, altar, secret-passage and journal state.
- Follow camera, player collision and Android virtual joystick / interaction controls.

## Controls
- **WASD / arrows** — move.
- **E** — interact with altars, pickups, chests and passages.
- **I** — open or close the satchel.
- **Q** — activate the equipped relic ability (7-second cooldown).
- **J** — open or close the Field Journal.
- In the satchel, select an item and use **EQUIP** or **DROP**.
- Select **SAVE 1 / SAVE 2 / SAVE 3** to switch independent progress slots.
- On Android, use the virtual joystick, interaction, RELIC and JOURNAL buttons.

## Exploration
The Rootbound Key reveals a hidden seam in the Rootbound Vestibule. Interact with it to enter the Veiled Reliquary. Its chest holds a rare mantle. The archway leads back to the vestibule. The three presences are curious rather than hostile; observe their different movement patterns.

## Open
Import `project.godot` in Godot 4.4 or newer and run the main scene. Mage frames are stored in `assets/sprites/mage/`.

## Verification
Latest source files were read back from GitHub after editing. Static checks confirm the new ability, creature, ambience and journal hooks, and the existing save-slot / secret-room hooks remain present. Godot is not installed in the current work environment, so editor parsing, live gameplay, save-slot switching and Android touch tests remain pending.
