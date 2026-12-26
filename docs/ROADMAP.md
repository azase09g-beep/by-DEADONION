# DEADONION — Development Roadmap

## Milestone 0 — Foundation
- [x] Godot 4 project configuration
- [x] Pixel-perfect 480×270 logical canvas
- [x] Initial crypt room prototype

## Milestone 1 — First playable room
- [x] 16 separate mage PNG frames, four directions × four animation poses
- [x] Follow camera and player collision
- [x] Screen-space Android movement joystick and interaction control
- [x] Keyboard interaction and inventory toggle
- [x] Altar interaction and connected room states
- [x] Five collectible relics and six-slot inventory
- [x] Persistent inventory and world state

## Milestone 2 — Equipment and secrets
- [x] Equipment slots for charm, focus and cloak
- [x] Equipment effects applied to player movement
- [x] Equip, unequip and drop selected items
- [x] Three treasure chests with unique rewards
- [x] Persistent chest-open state
- [x] Three independent save slots
- [x] Migration of the original save into slot 1
- [x] Hidden passage and third secret room
- [x] New pixel-drawn chest and reliquary details
- [ ] Verify project in Godot Editor
- [ ] Test equipment, save slots and secret-room progression on Android

## Milestone 3 — Active relics, creatures and research
- [x] Unique active ability for each equippable relic
- [x] Ability cooldown and cycling between equipped relics
- [x] Five original ambient creature types
- [x] Distinct creature movement and proximity discovery
- [x] Persistent creature field notes and exploration objectives
- [x] Scrollable field journal
- [x] Animated candlelight, dust motes, rune pulses and reveal effects
- [ ] Verify ability selection and cooldowns in Godot Editor
- [ ] Test creature discovery and journal persistence across all three save slots
- [ ] Test touch HUD layout on Android

## Milestone 4 — World and atmosphere
- [x] Echo Gallery and Rain Archive handcrafted room themes
- [x] Five creature-specific dialogue trees with persistent trust and clue choices
- [x] Three-bell sequence puzzle and three-mirror alignment puzzle
- [x] Persistent puzzle progress and journal revelations per save slot
- [x] Procedural ambient drone, tonal music bed and interaction cues
- [x] Distinct procedural music themes for all six rooms
- [x] Animated pixel states for all five creatures
- [x] Optional Silent Conservatory room and Silent Bloom secret
- [ ] Verify dialogue, puzzles and audio in Godot Editor

## Milestone 5 — Android readiness
- [ ] Touch UI and aspect-ratio checks
- [ ] Performance profiling
- [ ] Android export and reproducible build verification

Only source-level implementation is marked complete. Runtime verification remains pending.

- [x] Room-specific animated environmental layers across all six rooms
- [x] Three-stage persistent creature relationship progression
- [x] Root Hollow secret alcove and two new keepsake items in the Silent Conservatory

- [x] Species-specific companion animation overlays for all five creatures
- [x] Root Hollow cooperative Root Ward + Echo Chime puzzle with per-slot progress
- [x] Rootheart Lantern and Mothsong Spindle secret keepsakes
- [x] Expanded six-room procedural music harmonies and companion ability cues

- [x] Second Root Hollow memory puzzle using three glass leaves
- [x] Two additional secret keepsakes with journal objectives
- [x] Distinct four-note procedural motifs for all six room themes

- [x] Fivefold Concordance trial requiring three trusted companions
- [x] Two new secret keepsakes gated behind the final Root Hollow trial
- [x] Persistent per-slot puzzle sequence and journal objectives for the Concordance
- [x] Save-aware secret harmony layer for the Silent Conservatory music


- [x] Seventh hidden room: Rootbound Observatory, unlocked by Fivefold Concordance
- [x] Persistent three-pillar resonance puzzle and Starroot Lens reward
- [x] Dedicated observatory pixel environment, ambient orbit and seventh procedural theme


- [x] Five species-specific observatory reactions for trusted companions
- [x] Five-companion Concordance Pulse, gated by Starroot Lens and all five trusted bonds
- [x] Eighth hidden room: First Dawn Vault, unlocked by the shared ability
- [x] Three new hidden keepsakes and a persistent final memory-stone puzzle
- [x] Dedicated final-zone procedural theme, harmony layer and final-chord cue


- [x] Two further hidden finale rooms: The Keeper’s Wake and The Unwritten Room
- [x] Original pixel-art Rootkeeper guardian with animated idle presence
- [x] Five-companion trial with five distinct seals and per-slot sequence progress
- [x] Persistent final dialogue revelation and replayable story ending
- [x] Keeper Thread and Dawn Remnant secret keepsakes with journal objectives
- [x] Two new procedural themes, guardian cues and save-aware ending harmony


- [x] Full Rootkeeper scene with five individually voiced companion memories and world-revelation dialogue
- [x] Three hidden memory sprites across First Dawn Vault and Keeper’s Wake, saved and journaled per slot
- [x] Three ending paths: The First Dawn, The Returning Voices, and the secret Unwritten Keeper
- [x] Pixel-art finale emote for the mage and five individual looping companion sprite animations
- [x] Musical bridge cues, crossfaded room transitions, and distinct ending harmonies
- [x] Compatibility path for older saves that already contain the original ending flag


- [x] Three multi-stage pixel-art ending cutscenes with frame-stepped mage, Rootkeeper and five-companion animation
- [x] Distinct visual resolution and evolving procedural music for each ending variant
- [x] Credits sequence, Journey Complete screen, skip/continue controls and save-aware completion flag
- [x] Journal replay controls for the three recovered hidden memories
- [x] Eleventh post-ending Afterglow Chamber with a final page, gated entrance and return route
- [x] Save compatibility: original eleven rooms, three slots, six inventory cells and relic data preserved
- [x] Post-finale main menu with Continue, Ending Gallery, Memory Archive, Afterglow Trials, Statistics and Achievements
- [x] All three endings can be unlocked in one save and replayed from the gallery
- [x] Three persistent Afterglow secret trials with sequence, companion-bond and all-endings gates
- [x] Five post-finale companion dialogue paths with unique shared memories
- [x] Per-slot statistics and achievement unlocks, including reconstruction from legacy journal flags


## Milestone 6 — New Game+ and Afterglow
- [x] New Game+ unlock after all three named endings, with per-slot cycle count and preservation of existing keepsakes, bonds, endings and achievements
- [x] Three additional secret rooms: Fivefold Crossing, Mirror Orchard and Heart of Afterglow
- [x] Five distinct companion memory trials, including the Hush Moth's three-part echo sequence
- [x] Persistent difficulty selection: Story, Standard and Eclipse, each with a different guardian pattern
- [x] Symbolic Afterglow guardian encounter with persistent sequence progress and cycle-specific reward
- [x] Afterglow Crown cosmetic and repeat-cycle reward shards
- [x] Expanded companion pixel animation overlays and cycle-specific room palettes / procedural themes
- [x] Save migration and room-index compatibility extended to fourteen rooms without changing the three-slot / six-cell limits
- [ ] Verify all New Game+ routes, companion trials, difficulty patterns and reward persistence in Godot Editor
- [ ] Test old save migration and all three save slots on Android


## Milestone 7 — Title screen, cycle journal and Sixth Light
- [x] Launch title screen with three-slot selection, Continue, New Game and gated New Game+
- [x] Confirm-before-reset for New Game; reset only the selected slot
- [x] Preserve original endings, hidden memories, relics, equipment, bonds, journal and achievements between NG+ cycles
- [x] Separate New Game+ task journal with companion, mirror and guardian hints
- [x] Three guardian pattern variants layered over Story / Standard / Eclipse difficulty
- [x] Five distinct companion blessings with pixel overlays and persistent reward shards
- [x] Sixth Light secret ending gated behind the third cycle and full postgame completion
- [x] Add the Sixth Light to the ending gallery and achievements
- [ ] Verify all 14 room transitions in Godot Editor
- [ ] Test old-save migration and all three save slots in Godot Editor
- [ ] Test title-screen scaling, journal scrolling and touch input on Android
- [ ] Run Godot parser/runtime and Android export checks


## Milestone 8 — Detailed gothic Pixel Art pass
- [x] Establish the new art direction: rich multi-tone palettes, crisp outlined silhouettes and high-detail dark-fantasy pixel textures.
- [x] Add deterministic room-aware surface detail: chipped tile edges, mineral flecks, hairline cracks, inlaid glints and biome accents.
- [ ] Replace remaining primitive-only room props with dedicated layered pixel-art assets.
- [ ] Upgrade the mage and five companion sprites to detailed directional animation sets.
- [ ] Redesign the Afterglow guardian as a multi-layer boss sprite with distinct animation states.
- [ ] Add room-specific texture atlases and verify nearest-neighbour import settings in Godot.
- [ ] Capture and review actual Godot screenshots on desktop and Android.


## Milestone 9 — Mage and companion sprite overhaul
- [x] Add a detailed four-direction, four-frame mage sprite atlas.
- [x] Replace five primitive companion bodies with individual illustrated pixel sprites.
- [x] Preserve movement/facing animation, creature AI, trust, dialogue and reward overlays.
- [ ] Review sprite scale, silhouettes and animation timing in Godot at native 480×270.
- [ ] Add distinct frame-by-frame companion animations rather than subtle pose motion.
