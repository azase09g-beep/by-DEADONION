# DEADONION

Android-first gothic fantasy pixel adventure made with Godot 4.

## Game Wiki
The living game encyclopedia is maintained in [`docs/GAME_WIKI.md`](docs/GAME_WIKI.md). It records rooms, characters, companions, relics, puzzles, bosses, endings, music, save systems, development updates and verification status.

## Current prototype
- 480×270 logical canvas, nearest-neighbour pixel rendering and landscape layout.
- Fourteen handcrafted rooms: the original eleven, plus Fivefold Crossing, Mirror Orchard and Heart of Afterglow, unlocked through New Game+.
- 16 separate mage PNG frames (four directions × four animation frames).
- Six-slot satchel, item descriptions, charm/focus/cloak equipment and three independent save slots.
- Passive equipment bonuses and unique active relic abilities, selected with **NEXT RELIC** and activated with **Q · RELIC**.
- Five original ambient creatures with distinct movement: drifting, orbiting, retreating, observing and following.
- Creature discoveries, exploration objectives and a persistent field journal.
- Animated candle flicker, drifting dust motes, rune pulses and temporary reveal effects.
- Three treasure chests with unique rewards; chest states persist.
- Existing `user://deadonion_save.cfg` progress is migrated into save slot 1 when that slot is first loaded.
- Persistent inventory, equipment, opened chests, room, altar, quest flags and journal notes.
- Android virtual joystick, interaction button and touch-accessible inventory / journal / ability controls.

## Controls
- **WASD / arrows** — move.
- **E** — interact with altars, pickups, chests, passages and creatures.
- **I** — open or close the satchel.
- **Q** — activate the selected equipped relic ability.
- **NEXT RELIC** — cycle between equipped charm, focus and cloak abilities.
- **J** — open or close the field journal.
- On Android, use the virtual joystick, interaction button and on-screen BAG, RELIC, NEXT RELIC and JOURNAL controls.

## Active relic abilities
- Ember Locket — Ember Heart: brief movement surge.
- Ashen Coin — Coinsong: marks nearby treasure.
- Old Charm — Quiet Ward: reveals faint runes.
- Sealed Relic — Seal Unbound: traces inscriptions.
- Moon Shard — Moon Echo: outlines nearby creatures.
- Dusk Focus — Dusk Map: outlines creature paths.
- Rootweave Mantle — Mothstep: brief movement surge.

## Creatures and research
- Candle Wisp drifts around its origin.
- Hush Moth circles a wide path and shies away from the wanderer.
- Rootling wanders and retreats when approached.
- Stone Listener follows from a measured distance.
- Veil Watcher observes from the shadows and keeps its distance.
- Approach creatures to record field notes. The journal tracks relics, rooms, altar, hidden chamber, treasure and creature observations. Journal progress is stored independently with each save slot.

## Open
Import `project.godot` in Godot 4.4 or newer and run the main scene. Mage frames are stored in `assets/sprites/mage/`.

## Verification
Source files were read back from GitHub after editing and static consistency checks were performed. Godot is not installed in the current work environment, so editor parsing, live gameplay, save-slot switching and Android touch tests remain pending.


## Dialogue, new rooms and puzzles
- All five creatures have individual first-meeting and repeat dialogue, with two meaningful response choices and a close option. Trust changes creature movement; clues are recorded in the journal.
- The Echo Gallery is reached from the left-hand passage in the Rootbound Vestibule. Sound its three bells in the order **right → left → centre** to open the Rain Archive.
- In the Rain Archive, align the mirrors in the order **centre → right → left**. Solving the puzzle records a permanent journal revelation.
- Puzzle progress is stored in the active save slot. The original Veiled Reliquary remains a separate secret room.

## Audio
- A lightweight procedural audio layer supplies a continuous low ambient drone, sparse tonal notes and short bell / mirror / whisper cues. No external audio downloads are required.


## Creature animation and secrets
- Creatures use independent pixel-frame animation: the Wisp flickers and sheds sparks, the Moth flaps, the Rootling steps and sways its branches, the Listener pulses hearing rings, and the Watcher shifts its cloak and blinks.
- Each conversation offers a trust-building choice or a request for a clue. Trust changes the creature's movement so it approaches rather than keeping its previous distance. Each creature shares a different clue.
- After solving the Rain Archive mirrors and asking the Veil Watcher about the hidden room, seek a concealed seam at the far-right edge of the Archive. It leads to the Silent Conservatory and its journal-only Silent Bloom discovery.
- Each room has its own generated musical root and ambient layer. Room changes switch the theme without restarting the audio player.


## Living Conservatory secrets
- Environmental pixel animation now changes by room: drifting embers, swaying roots, reliquary dust rings, bell echoes, archive rain and ripples, and orbiting conservatory petals.
- Creature relationships have three persistent stages: Unknown, Familiar, Trusted and Devoted. Repeated trust choices advance the bond; familiar creatures approach gently, while trusted companions follow more closely.
- In the Silent Conservatory, find the bloom and earn the Rootling's and Hush Moth's trust. Their combined help reveals the Root Hollow, where two secret keepsakes can be recovered: the Dewglass Seed and Echo Thimble.


## Root Hollow companion duet
- Trusted companions now have their own species-specific pixel effects while following: the Wisp leaves ember sparks, the Moth trails wing-feathers, the Rootling raises small roots, the Listener sends out hearing rings, and the Watcher leaves cloak echoes.
- The Root Hollow contains a cooperative two-part trial. With Rootling and Hush Moth both at Trusted level, activate **Root Ward** first and **Echo Chime** second. The companions answer from their own distant rooms, joining their abilities through the conservatory's living roots.
- Completing the duet records a permanent journal entry and reveals two additional keepsakes: Rootheart Lantern and Mothsong Spindle.
- The six room themes now have added harmonic layers and distinct low-volume motifs. New companion cues mark Root Ward, Echo Chime, the completed duet and the new secret discovery.


## The Glass Leaf Memory
- After completing the Root Ward and Echo Chime duet, play the three glass leaves in the order **right → left → centre**.
- The sequence persists in the active save slot. Completing it reveals the Silver Fern Heart and Hush Bell Fragment, with separate journal entries.
- Each of the six rooms now has its own four-note procedural motif layered over its existing root, fifth, third and ambient texture. The room crossfade and existing companion sound cues remain intact.


## Fivefold Concordance
- A third Root Hollow trial unlocks after the Glass Leaf Memory. It asks for three trusted companions, then a right → centre → left sequence across the three suspended sigils.
- The Fivefold Seed and Concordance Compass appear only after the trial is complete. Both are stored as ordinary quest keepsakes and recorded in the field journal.
- Completing the Concordance activates a subtle extra harmonic layer in the Silent Conservatory theme. The layer is restored from the active save slot when the game starts or a different slot is selected.


## The Rootbound Observatory
- The Fivefold Concordance now opens a seventh, hidden room: the Rootbound Observatory.
- Three star-root pillars answer in the sequence left → right → centre. Progress is saved in the active slot.
- Completing the resonance reveals the Starroot Lens and records a new journal objective.
- The Observatory has its own pixel environment, orbiting star motes and crossfaded procedural theme; all six earlier rooms and their themes remain intact.


## The First Dawn Vault and Fivefold Concordance Pulse
- After recovering the Starroot Lens, earn Trusted status with all five companions and return to the central astrolabe in the Rootbound Observatory.
- Interacting with the Lens calls the shared **Concordance Pulse**: each companion answers with a distinct observatory echo, a short movement blessing, and the hidden First Dawn Vault opens.
- The Vault contains the Nightroot Crown and First Dawn Seed. Three memory stones answer **centre → left → right**, revealing the Last Star Fragment.
- The First Dawn Vault has its own low, slow procedural composition, layered final harmony and a dedicated final-chord cue. Its room, puzzle and keepsakes are saved per slot.

- The First Dawn theme’s companion harmony is restored from the active save slot when the game starts or the player switches slots.


## The Rootkeeper and the first journey's ending
- The First Dawn Vault's far arch opens only after the three memory stones are restored. It leads to **The Keeper’s Wake**, a secret chamber with the Rootkeeper, a new hand-drawn pixel guardian.
- The Rootkeeper's Fivefold Trial requires all five companions to be Trusted. Their five seals answer **Wisp → Rootling → Watcher → Moth → Listener**; progress is stored in the active save slot.
- Once the trial is complete, speak to the Rootkeeper to learn that the companions are the world's first memories. This opens **The Unwritten Room**, a quiet epilogue chamber.
- Complete the final remembrance there to close the first journey. The ending is persistent but does not lock exploration: all ten rooms remain revisitable.
- Two optional keepsakes, Keeper Thread and Dawn Remnant, mark the new discoveries. The Keeper’s Wake and Unwritten Room each have their own procedural theme; the finale gains a save-aware harmony after the ending.


## Rootkeeper finale — three endings
- The Rootkeeper now has a complete three-part scene: five individual companion recollections, the truth behind the fading world, and an optional unwritten vow.
- The First Dawn Vault hides two memory sprites (Candle Wisp and Hush Moth); The Keeper’s Wake hides the Rootkeeper’s first promise. Each memory is a journal event, saved in the active slot.
- Recover all three memories and accept the Rootkeeper’s vow to unlock **The Unwritten Keeper**, a secret alternative ending.
- The final altar offers **The First Dawn** (carry the memories forward) or **The Returning Voices** (return the memories to the world). The secret ending is available only after the three hidden memories and vow.
- The mage receives a pixel-spark finale emote; all five companions appear together with individual looping pixel animations in the final rooms.
- Final-room transitions use a short musical bridge and the existing theme crossfade. Each ending has its own procedural harmony and cue. Legacy saves with the original rootbound_ending_complete flag can still choose a named ending once.
- Endings are recorded in the existing journal flags; the three save slots, six-slot satchel, ten rooms, and existing relic data remain unchanged.


## Cinematic endings and Afterglow Chamber
- Each of the three endings now plays a multi-stage pixel-art cutscene: the five companions gather, Rootkeeper returns the first promise, the mage answers, and the ending's visual resolution appears. Mage, Rootkeeper and all five companions use frame-stepped pixel poses.
- The First Dawn, Returning Voices and Unwritten Keeper each have a distinct resolution animation and a separate evolving procedural music arc. Scene captions progress through five story beats, credits, and a persistent Journey Complete screen. The sequence can be skipped and resumed to normal play.
- The Field Journal exposes replay buttons for each of the three recovered hidden memories. Unfound memories remain unavailable.
- The Afterglow Chamber opens from the Unwritten Room after the first ending. It contains a final page and now includes three persistent secret trials: the three-light sequence, the Devoted-companion dais, and the final page challenge gated by all endings and hidden memories.
- The ending altar remains available after the first ending so the other two endings can also be recorded. The gallery replays only endings already unlocked in the current save slot.
- A post-finale main menu provides Continue, Ending Gallery, Memory Archive, Afterglow Trials, Statistics and Achievements. Five companions gain new post-ending dialogue and individual memory interactions.
- Statistics, achievements, ending unlocks, memory discoveries and trial progress are stored in the existing per-slot save data. Missing statistics are reconstructed from old journal flags during loading.
- The original eleven rooms, three save slots, six inventory cells and existing relic definitions remain unchanged; legacy save fields continue to load with defaults for newly added data.


## New Game+ — the worlds after the ending
- New Game+ becomes available after all three named endings have been recorded in the active save slot. It starts a new cycle at the Hollow Sanctum while preserving the six-slot satchel, equipped relics, collected keepsakes, companion bonds, ending gallery, memory archive, achievements and lifetime statistics.
- Each cycle opens three additional secret chambers: **The Fivefold Crossing**, **The Mirror Orchard**, and **The Heart of Afterglow**. The three chambers use cycle-specific palette variants and dedicated procedural music themes. The original eleven rooms remain available and unchanged.
- The Fivefold Crossing contains five separate companion memory trials. Candle Wisp restores three ember fragments; Hush Moth follows a three-wing echo sequence; Rootling needs a trusted bond and two root memories; Stone Listener asks for the Afterglow lights to be solved; Veil Watcher waits for Candle Wisp's first restored memory.
- Completing all five companion trials opens the Mirror Orchard. Its mirrors align **right → left → centre**, revealing the Heart of Afterglow.
- The final guardian is a symbolic memory encounter resolved through three, four or five rune responses depending on **Story**, **Standard** or **Eclipse** difficulty. The difficulty is saved per slot and changing it resets an unfinished guardian sequence.
- Resolving the guardian grants the pixel-art **Afterglow Crown** cosmetic, one persistent cycle reward shard and a per-cycle journal reward. The crown appears above the wanderer and remains available in later cycles.
- Cycle count, difficulty, companion quest progress, mirror sequence, guardian progress, rewards, statistics and achievements are saved in the existing slot format. Legacy saves still load; their room index range remains valid and is expanded from 0–10 to 0–13.
- The five companions gain additional four-frame pixel overlays during New Game+, with individual ember, wing, root, hearing-ring and veil animations.


## Title screen, expanded New Game+ and the Sixth Light
- A pixel-styled title screen now appears at launch. Choose one of the three independent save slots, continue that slot, start a fresh game in that slot (with a second confirmation), or begin New Game+ when all three original endings are recorded.
- New Game+ now keeps the first-journey endings, hidden memories, relics, equipment, companion bonds, journal history, achievements and lifetime statistics. Only the active cycle's companion trials, Mirror Orchard gate and guardian sequence reset.
- The NG+ task journal is separate from the field journal. It gives step-by-step companion trial hints, the Mirror Orchard sequence, the current guardian pattern, blessing progress and the Sixth Light requirements.
- The Afterglow guardian now has three cycle variants in addition to Story, Standard and Eclipse difficulty. Its rune pattern changes between cycles and remains saved per slot.
- Each of the five companion trials grants a unique pixel blessing: Ember Orbit, Wing Trail, Rootstep, Resonance Pulse or Veil Afterimage. Blessings are shown around the mage, reward shards and blessing totals persist, and the six-cell satchel is unchanged.
- A new secret ending, **The Sixth Light**, becomes available from the third New Game+ cycle after the current cycle's five companion trials, all three secret chambers, Mirror Orchard, the guardian, all three original endings, all hidden memories and the final Afterglow page are complete. It is replayable from the Ending Gallery.
- New Game+ and New Game remain isolated to the selected save slot. The existing three slots, six inventory cells, original relic IDs and old room indices remain compatible.
- Verification in this environment is source-level only. Godot Editor parsing, runtime transitions, save migration and Android device checks remain pending.


## Art direction — detailed gothic Pixel Art
- The visual target is richly detailed, high-quality dark-fantasy Pixel Art: layered hand-built textures, expressive silhouettes, crisp outlines, nuanced multi-tone palettes and dramatic localized lighting.
- Rooms use deterministic material detail: chipped tile edges, mineral flecks, fine cracks, reflected glints and biome-specific accents. Details remain pixel-sharp and do not use blur or vector-like smoothing.
- Creatures, companions and bosses should gain distinctive readable silhouettes, layered sprite shading and frame-by-frame animation rather than being reduced to tiny flat blocks.
- This is not restricted to an 8-bit palette or simplistic 8-bit sprite density. Preserve crisp pixel-art rendering while allowing richer palettes and more intricate textures.


## Detailed character sprite pass
- The mage now uses a dedicated 4-direction × 4-frame atlas with layered violet robes, gold trim, a deep hood and luminous eyes. Frames are exposed through AtlasTexture regions so movement animation and facing logic remain unchanged.
- Candle Wisp, Hush Moth, Rootling, Stone Listener and Veil Watcher now use individual high-detail pixel-art atlas cells instead of their former block-built bodies. Their existing movement, discovery, dialogue, trust, companion overlays and New Game+ reward logic are preserved.
- Character textures use nearest-neighbour filtering and transparent atlas cells; companion glow and orbit cues remain procedural overlays.
