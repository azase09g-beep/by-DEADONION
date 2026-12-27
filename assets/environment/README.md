# DEADONION Environment Atlas

Source: `deadonion_environment_atlas.svg` — 512×704 px, crisp pixel-art, 16 columns × 22 room rows, each cell 32×32 px.

The atlas is preloaded by `scripts/main.gd` and rendered with source-rect sampling on the 640×360 logical canvas. Room rows match the `ROOM_NAMES` array indices 0–21.

Column map (0-based):
- 0: primary floor stone
- 1: chipped floor variant
- 2: transparent floor rune inlay
- 3: wall masonry
- 4: pillar capital
- 5: pillar shaft
- 6: pillar base
- 7: left arch support
- 8: arch crown
- 9: right arch support
- 10: door / portal panel
- 11: altar / reliquary
- 12: roots / foliage
- 13: crystal cluster
- 14: furniture / sarcophagus / cabinet
- 15: wall crest / ornament



## Room detail atlas

`deadonion_room_detail_atlas.svg` — 256×704 px, 8 columns × 22 room rows, each cell 32×32 px. Each row uses a room-specific palette and contains:
- 0–1: unique signature props / wall ornaments
- 2–3: two foliage animation frames
- 4–5: two crystal shimmer frames
- 6–7: two torch-flame frames

The atlas is preloaded by `scripts/main.gd`. `_draw_room_details()` draws the room-specific props and animated details. `_draw_pixel_light()` adds stepped, hard-edged pixel light pools around sconces and crystals. Ambient motes use deterministic paths. No collision, navigation, puzzle, combat, or save data is attached to these decorative sprites.


## Interactive object atlas

`deadonion_interactive_atlas.svg` — 192×704 px, 6 columns × 22 room rows, each tile 32×32 px. Columns 0–5: rune/sigil, companion seal, mirror gate, altar/reliquary, story memory/artifact, portal seal. Every row uses its matching room palette. `scripts/main.gd` samples this atlas through `_draw_interactive_sprite()`; these visuals do not define collision or interaction logic.
