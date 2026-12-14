# Regulars: style guide

The running record of the game's look. Each time the concept artist delivers a sheet, the
images go in `docs/art/` and this file gets: what was delivered, the artist's own
comments, the style rules we take from it, and anything that differs from the brief
(`docs/ART_BRIEF.md`) or from the game as built.

**Reading the sheets.** The art is produced by an image model, so layouts, labels and
sizes are sometimes wrong and comments sometimes contradict the drawing. Treat every sheet
as inspiration, not an exact spec. Where a sheet contradicts a locked rule or the brief, the
rule wins. The conflicts that matter are settled in "Resolved conflicts" below.

**Freedom to depart.** Everything here, locked rules included, serves the game. An
implementer may stray from any concept, sheet or rule where it works better in the engine
or for play (readability, performance, feel, a better idea). Make the change, keep the spirit
(toy diorama, readable at 60 px and 20 px, the palette roles), and note the departure in this
guide so the record stays true.

Rules marked **locked** come from the artist's stated decisions. Rules marked
**observed** are read off the images and still need the artist to confirm.

## Resolved conflicts

Decisions that settle places where the sheets disagree with each other or with the brief.
Implementers should follow these, not the individual drawings.

| Topic | Decision |
| --- | --- |
| Legs and arms | **Legless, glide and bob** (sheet 2). Legs, shoes and attached arms drawn in sheets 1, 4, 5 and 6 are ignored. Hands are floating mittens. |
| Sleeves | None. Outfits come from the four patterns on sheet 4 as material swaps or thin trim on the standard body. Cap sleeves seen on the sheet 2 figure are not part of the base. |
| Base under the body | A smooth rounded base, not a separate peg. Seated guests perch on the chair seat. |
| Faces | The eight faces on sheet 3 are the game's face set. The more detailed faces on sheet 4 are a variety study only. |
| Wall cross-section | Dark trim brown `#3a2c22`, as the artist's comments say, even though the frames show cream tops. |
| Serving pass colour | Coral (sheet 8 and the brief). The teal pass in the sheet 1 frame is not followed. |
| Guest palette | Cool, muted colours only. Never coral, green, yellow or red on guests. Yellow mittens on dishwashers are allowed as staff gear. |
| Chef | Tall puffed toque, white jacket, player-colour trim only (P1 coral, P2 teal, P3 yellow, P4 green). The "co-op chef" drawn in a server's waistcoat on sheet 5 is ignored. |
| Queue | Five guests, per the brief and the artist's comment. |
| Outlines and grain | The game uses flat colour with no outlines. Dark outlines and painted wood grain on the concept sheets are drawing style. Floors may have a faint grain. |
| Doneness display | The radial dial from sheet 9 replaces the horizontal bar. It sits above each burner, not hidden behind hanging cabinets. |
| Palette values | Sheet 7's sampled hex values (in its table) are a **suggestion**, not a requirement. The game's current colours are fine to keep; adopt the sampled ones where they look better. |
| Wall cabinets and range hood | Optional kitchen dressing. They must never hide the stove or its dial from the fixed camera. |

## Decisions and open items

**Decided**
- **Logo:** the peg-doll direction, ideally the bottom-left version on sheet 15 (the badge-shaped
  one: gold and orange letters, chef hat and guest heads on the letters, teal shield, burger and
  a wooden "TOWN DINER" banner). The top-right peg-doll version is the alternative.
- **Name:** "Regulars" for now.

**Open, to be decided later**
1. **Title screen.** The artist promised a composition but only delivered logos. A placeholder
   is in the game (see "As built"); the composition is still open.
2. **Colour-blind support.** Player identity, anger (red) and disgust (green) rely on colour.
   Adding a number on each chef or a shape on each mood is suggested but undecided.
3. **Subtitle.** "Town Diner" appears on the logos and may become a per-theme subtitle.

## As built

- Desk tool drawings (EPIC-185 T3): each tool row on the post page and the Staff tab carries a flat 20 px icon (`HudWidgets.Icon`, no token) between the tick and the name, chosen by `Icons.duty_icon`. Cooking and pour lines reuse the `job_*` icons, Take orders `order`, Serve tables `tray`, Plate up `food`. New flat icons in the same style: `duty_till` (steel register, coral drawer), `duty_bin` (green lidded bin), `duty_sink` (steel basin, tap, foam), `duty_clear` (plate with crumbs on a table edge), `duty_mop` (coral mop bucket), `duty_sponge` (yellow with a green scourer side), `duty_scraper` (steel blade, wooden handle) and `duty_spill` (red kit, cream cross). A column with no tools shows one soft-grey line (60% alpha) saying why. Screenshot: `REGULARS_DEMO=desk_post` or `desk_post_empty`, at 3 s.

- Wear pip (T-168): the red pip of a worn tool is a `WearPip` node seated on the tool, not at a fixed point in the item's space. On a sponge, scourer, scraper or spill kit it rests just on top (`BuildFood.HAND_TOOL_TOP`); on a mop it sits against the head. It follows the tool in hand and on a counter. Colours unchanged (`#e0463a`, white highlight). Screenshot: `REGULARS_DEMO=held_cup_sponge`, at about 3 s.

- Tool on a counter (T-167): a tool stands on its counter and the two stay separate. The counter is drawn exactly as a bare counter (base, pass look, drawers, fridge door) on its own node turned by its own `base_facing`; the tool is drawn bare on top, turned by its own facing. Turning, lifting or hovering a tool never changes the counter, and the hover ghost is only the tool.

- Options cog (T-149): the cog sits in the top-right corner row (centre `(x, 18 + r)`), Back directly left of it, so nothing hangs into the goals card. The reputation board hangs left of the cog (`HudButtons.update` sets its offsets from the cog's left edge, 224 px wide) so the cog never covers REPUTATION or the meter.

- Difficulty card (T-148): the "How hard?" card is laid out in columns, not rows: Easy, Medium and Hard are equal-width, equal-height coral buttons side by side (name over goals, centred, wrapped), Back full width below. The card widens past its 360 px minimum to fit them, never past the viewport; under 600 px wide the text drops from 20 to 15. The framed pointer goes round the selected column; Left/Right move between them.

- Thought bubbles (T-141): a waiting guest's order shows as a row of bubbles, one per unserved item, instead of sheet 13's single-icon bubble, so the side and drink are seen before the main is served.

- Open counters and glass fridges (T-188; fridges retired by supply blocks below): a counter holding stock loses its doors and shows its crates in the hollow body (back and floor dark, crates at 0.5 scale, floor y 0.16); the under-counter fridge's door is now translucent glass in a white frame and shows its crates behind it; the glass tall fridge is hollowed the same way. Pass lengths do the same. Screenshots: `REGULARS_DEMO=storage`, `storage_fridge`, `boxes_open`, `loose_box`, at 3 s.
- Floor crate (T-140; replaced by supply blocks below): a chilled or frozen box set down out of its fridge while the kitchen is rearranged stands on its floor cell as the same crate an open counter holds inside (`BuildStations.station` at `Station.CRATE_SCALE`, 0.72, so it reads at about 20 px), with no shadow tricks or tag; it does not block walking. The held box's ghost hovers 0.86 over a counter and 0.4 over bare floor. Screenshot: `REGULARS_DEMO=box_floor`, at about 3 s.
- Supply blocks (Dec 2026): a food box stands on its own floor cell, drawn as its box art (`BuildStations.station(.., as_box)`) at 1.2 scale, a second kind stacked 0.62 above it (sacks and baskets sit 0.24 lower so they rest on the box below). No counter, cabinet or fridge body under it. Counter height (owner's request, Dec 2026): the lower box stands on a plinth of its own colour with a darker toe-kick, so its top, where the food shows, is at the worktop's 0.9 (a sack or basket on a wooden stand 0.9 high); the upper box keeps its place 0.62 above it. The stove (and its range tree) shows one burner and one knob; the two-hob range keeps two. Screenshots: `REGULARS_DEMO=loose_box`, `storage`, `box_floor`, `wall`, at 3 s.

- Tall wall meeting a knee-high wall (T-138): the tall slab stops 0.02 m short of the low wall's street face and a coral cut face fills that gap, its outer plane 0.005 m inside the end, so nothing shares a plane or pokes past; the low wall's cream cap is then flush with its body (no overhang) so it cannot show as a lip.

- **Graphics quality option.** Options, Graphics tab: Quality High / Medium / Low (`GameWorld.apply_quality`, saved as `quality`). High is the look this guide describes (4x MSAA, high SSAO, ultra-soft shadows on an 8192 map, glow). Medium uses 2x MSAA, low SSAO, medium-soft shadows on a 4096 map. Low drops MSAA, SSAO and glow and uses low-soft shadows. Measured at 2880x1800: about 14, 9 and 6 ms a frame. Screenshot: `REGULARS_DEMO=options_gfx`, at about 2 s.

- Won card (T-118): the closed-down tent card with a coral "FIVE STARS" ribbon, the same ornament rules and centred lines, and the town grade as a 64 px coral-dark letter over "TOWN RATING: n"; the closed-down card shows the same grade.

- **Hob keeps one pan (T-117).** The stove is named "Hob" and keeps its sheet-8 steel body for every heat job: grill, fry and boil all sit in the one pan at `Build.PAN` under the hob's own dial (boil keeps its ring gauge). It never takes a fryer's well, basket or drain rack. Screenshot: `REGULARS_DEMO=hob_fry`, at about 3 s.
- **Service runs into night (T-114).** The day's light follows `day_progress()` through morning, noon (0.3), sunset (done at 0.75) and dusk, and is fully the build phase's moonlit night at 1.0 (`GameAudio.night_amount`, shared by the lights and `Game._night`, so the hand-over to build and the next morning ease have no jump). The HUD clock now runs 8:00 to 23:00 and its window turns to the moon from 0.88 of the day.
- **Reach lean (T-101).** While Reach is held (RT, Alt, the touch button) the chef tips back 9 degrees (`Player.REACH_LEAN`, whole body, eased in about 0.2 s and out the same way), standing, aiming or walking; walking it replaces the forward run lean and the stride bob stays. The fall and help poses win over it.
- **Hand tools.** A sponge, scourer, grease scraper or spill kit is drawn at the shared size (see "Loose items, one size"), so it does not change size when moved. The starter sponge is kept on the jar shelf over the sink (else in a starter wall cabinet), never on the sink. Prompts say "Put sponge down" everywhere; a hand tool has no home. (Replaces the T-98 `HAND_TOOL_SIZE` of 1.2.)
- **Render scale (T-94).** The room's 3D is drawn at no more than 2880 x 1800 pixels (`Game.BASE_3D_PIXELS`), so a default window on a 2x display renders at scale 1.0 with bilinear (a no-op). Past that budget `scaling_3d_scale` is sqrt(budget / pixels), floored at 0.25, and the mode is FSR 1 so edges stay sharpened instead of soft. Both follow the window on every resize (`Game._fit_3d`).
- **Lot edge and buyable blocks (EPIC-99).** `GameLotView` (`game/main/lot_view.gd`), build phase only and only while a chef stands outside the restaurant (on a cell with no floor: pavement, doorway, bare lot); it fades in and out over 0.2 s, and a chef inside cannot buy a block. The owned lot's outline is a thin flat strip on the ground (5 cm wide) in `PAPER` at 30% alpha, drawn only along sides with no owned neighbour, one cell at a time, and skipped wherever the cell inside has floor (a room wall stands on that edge, so the line never shows over the restaurant). Each buyable block is a fainter (12%) `PAPER` outline inset one tile, a big `PAPER` "+" in its middle and its price in `TRIM` lettering beside it with a smaller "hold <shop key>" under that (price dims when it cannot be afforded). Labels are billboards drawn through furniture like the guests' name tags. Holding the shop key (0.8 s) at or facing a block buys it; short of money a toast says so and the shop does not open. Screenshot: `REGULARS_DEMO=build_lot` at 3 s.
- **Use key on prep gauges (T-90).** `HudPrepKey` (`game/hud/prep_key_ui.gd`): one prompt-sized keycap per chef playing a prep minigame, the prompt's `key` sheet holding that chef's Use glyph (E, A or the touch word), placed beside the tool's gauge so it covers neither gauge nor prompt bubble. `GamePrepGames.key_cue` says how it moves: tap tools (chop, saw) press down once while the press is wanted; mash tools (slice, blend) bounce quickly; hold tools (pour, grate, juice) sit pushed down with a small ink bar under them while Use is held and spring up with a `Build.WARN` pop when the fill is in its good band; steam pops in its band. A real press dents the cap (0.9 for 0.08 s). Auto pieces show none. Screenshot: `REGULARS_DEMO=prep_chop` at 2 s.
- **Plates and cups that read.** Plates and cups were hard to pick out at the far camera. A serving plate is about 9% wider (0.5 of a cell), its rim a little higher, with a teal band (`PLATE_BAND`, `#2b7f89`) over the rim inside a cream lip, so it reads on a cream worktop, a wooden table and the teal floor alike, and the plates in the dish rack can be counted. An empty cup is about 20% bigger with a deeper coral band under the rim; drinks in their glasses grow 1.2x to match. Departure: sheet 9's plates are plain cream. Screenshots: `REGULARS_DEMO=messy` (sink) and `held_cup_sponge` (rack, cup in hand).
- **Loose items, one size (EPIC 158, replaces T-87's 1.2x and T-98's `HAND_TOOL_SIZE`; one scale from T-150).** Everything loose (food, plates, cups, hand tools, whether on a station, in a chef's or helper's hands, on a table, in a sink or in flight) is drawn at one scale, `BuildFood.ITEM_SCALE`, 0.46 / 0.37 (a 0.37 piece is 0.46 of a cell). A serving plate is modelled `PLATE_MODEL` (0.40), so it is `PLATE_WIDTH`, 0.5 of a cell, a little wider than the food it holds. Nothing is fitted per item and nothing rescales when plated or picked up: a cup is about 0.2 wide and 0.26 tall, and a drink in its glass is drawn `DRINK_SIZE` (1.2) over its modelled size, a patty keeps its size on or off a plate. Mops keep `MOP_SIZE`; stations, furniture and pegs keep their own size. *Carried layout* (`BuildFood.carried`): two dishes sit one over each mitten, centres `CARRY_GAP` (0.34, the carry hands' spacing) apart. Four dishes go two by two on a tray board, `TRAY_GAP` and `TRAY_ROW` apart (a plate and 0.04), the board `TRAY_BOARD` (about 1.06 square) grown 0.1 round them, none overhanging. *In the hands* (`Player.set_held`): whatever is carried is held level (no tilt toward the camera, and the chef's run lean is undone), so nothing looks about to slide off; it is built in the chef's body frame, so it turns with the chef and never swings off the hands; one item is centred over both mittens (0, 0.42, 0.34), a hand tool (sponge, scourer, grease scraper, spill kit) is gripped in the right mitten (x = 0.17); a mop is leant on at the side. *Table layout* (`BuildFood.meal`, `Guest._set_meal`): the setting is a strip 1.0 across and 0.5 deep along the guest's half of the table tile, from the edge by their chair; the main (0.49 wide) is on the left, the side (0.27) in the middle and the drink (0.22) on the right, so a guest's setting never reaches the opposite guest's. The side and drink are smaller than the main (about 16 to 20 px at the close camera) on purpose. *Hands*: chefs and helpers have wooden mitten hands so cream plates and white cups stand out against them. Departure: the menu screen's order preview (`BuildFood.tray`) uses a board the size of the setting strip.
- **Single dining pieces (EPIC 85).** *Table tile* (`BuildStationBody._table_tile`): today's slab top with a small bevel on a slim teal pedestal. Tiles that touch draw one continuous top: a joined side runs on past the cell edge so its bevel hides under the neighbour's flat top, and only open sides keep a bevel and overhang. One candle per table, on the tile nearest its middle (offset toward the middle on an even run), not per tile. *Chair* (`BuildStations._chair`, `centred`): coral cushion on dark wood legs, back at 0.9 m, alone on its cell, back away from its table. *Booth seat* (`_booth_seat`): one teal bench with a coral cushion and back on a dark plinth; booth seats side by side facing the same way draw as one long bench, capped only at the open ends. `GameTables.rebuild` hands each tile and booth seat its joined sides with `Station.set_joined`, so placing, lifting or selling a piece redraws its neighbours. Tiers add the gold slab as before.
- *Undo disc* (`HudButtons`, id `undo`, icon `undo` in `game/icons.gd`): a paper-and-wood disc exactly like Shop and Dishes (same size, same slide-in rustle and tick out), stacked in the right column above the menu (flyer) disc and Shop. It shows only in the build phase, with nothing in hand, while the undo stack (`GameUndo`) has a step. It covers purchases and upgrades as well as placing, moving, selling and the plan. The glyph is a counter-clockwise curved arrow, an open arc with the head at the upper left, so it differs from Back (U-turn band) and Turn (three-quarter ring). Keycap: `Ctrl+Z` (`⌘Z` on a Mac), `LS` on a pad (provisional), none on touch.
- *Redo disc* (`HudButtons`, id `redo`, icon `redo` in `game/icons.gd`): identical to the Undo disc (same paper-and-wood disc, size, slide-in rustle and tick out), stacked directly above Undo. It shows only in the build phase, with nothing in hand, while the redo stack has a step, and ticks out when a new action empties it. The glyph is Undo's arrow mirrored: a clockwise open arc with the head at the upper right. Keycap: `Ctrl+Shift+Z` or `Ctrl+Y` read as `Ctrl+Y` (`⇧⌘Z` on a Mac), none on touch (label `Redo`). **Open:** no pad button is bound to redo; the pad's free buttons are an open decision, so do not pick one.

- *Wainscot meets a knee-high wall*: a dining wall's wainscot (or seaside clapboard) and rail stop at the room face of a knee-high wall that meets them, instead of sinking into its cap; at a tall corner or an opening they run as before.

- *Wall hook removed*: the sponge and other small tools are no longer drawn on a hook at the wall; they sit centred (x = 0, z = 0) in their cell on a wall shelf, in a wall cabinet, or on a counter, pass or sink, turned with the piece.

- *Dispensers on the plain counter*: the soda and two-tap fountains, coffee machine, wine barrel, wine rack and beer tap stand on the same teal-cabinet counter as every other tool, not a coral or wooden cabinet of their own. The machines are unchanged.

- *Glowing menu board* (`MenuBoard.glow`, `HudBoardKey`, `hud.board_key_ui`): the A-frame's slate wears a breathing `Build.WARN` halo built like the door card's (radial quad, unshaded, additive, 0.5 s fade in, 1 s sine breathing, 0.4 s fade out), in the build phase only. Just above the board sits a prompt-sized keycap (the "E OPEN UP" prompt's key sheet and 24 px label) holding `controls.glyph("menu")` (N, a pad button or the touch word). Halo and key breathe brighter while tonight's menu has no main and dimmer once it has one, and the key swells once, hard, when the door card refuses for want of a main. It replaces the two "board by the door" notes on night zero.

- Washing up at the sink shows its progress in the prompt chip ("Washing N%"), the way scrubbing does. There is no hold bar and no plate-and-fork icon above the sink; the arm scrub and bubbles stay.
- **Split head (departure from the whole-head tint rule).** The "Mood tint" rule says the whole head takes one colour. The game instead gives each feeling its own colour (red anger, green disgust, rosy delight), and when a guest is both angry and disgusted the head splits: red from the forehead, green from the chin, with a soft line. The person approved the split. The face reads both feelings: anger on the brows and eyes, disgust on the mouth and nose.
- **Shadows.** Floating effects (grime motes), labels (name tags, money popups) and gauges cast no shadow; only solid pieces do.
- **Dish rack.** The four always-there coral trays are gone; the wooden rack stays and `BuildStations.rack_load` stands up to eight cream plates on end in its slots (the rack is the plate store; the plate stack is gone), so how full it is can be counted at 20 px.

The first art pass is in the game. This is where it follows the guide loosely or not at
all, and why. Screenshots: see `CLAUDE.md` for the `REGULARS_SHOT` and `REGULARS_DEMO` variables.

- *Seat-count card* (`BuildSeatCard`, managed by `GameTableCards`): a cream paper tent card (`PAPER`, a darker folded foot) with a dark trim-brown numeral (`#3a2c22`), leaning back a little on a soft plum-brown blot of shadow, at the centre of every table (the seam of a joined pair): 4, 2, 1. Real paper, not a HUD label: it has thickness and sits in the room. Shown in the build phase and on free tables in service; it folds flat (0.15 s) when a group sits or plates are left on any half, and pops back with a small squash once the table is free and clear. Screenshot: `REGULARS_DEMO=seat_cards`, at about 4 s.

- *Counter foot*: the pass (`BuildStations._pass`) draws its toe-kick in `_shade(CABINET)`, the same dark teal as every plain and cabinet-bodied counter, not coral. A mix of pink and blue feet under one run read as a mistake.
- *Messy pieces* (`Station._show_grime`): a table with plates, a piled sink and an overflowing bin show the floor's heaviest grime motes (`FloorDirt.motes`) rising over them. The bin's green wisps are gone, and the build phase has no "Still dirty" note.
- *Shop and tree previews of counter-top pieces* (`HudWidgets.ModelView.show_piece`): the plate, cup and tray stacks and every tool that stands on a counter (slicer, board, grater, blender...) are shown as themselves, with no cabinet or worktop (the node carries meta `bare`, which `BuildStations._counter` reads; appliance bodies in steel stay). The stacks carry their full load of plates, cups or trays. The piece is dropped by the worktop height and scaled 1.7 to fill the card. Pieces placed in the room keep their counter.

**End-of-day clipboard fits the screen**
- The clipboard (receipt, town book, last review) never grows past the screen: its height is
  capped to the screen less about 24 px top and bottom. The paper (receipt and clipping, gossip
  note, town page) sits in a `ScrollContainer` (`HudReceipt.paper_box`/`fit_paper`) under the
  clamp; the Town book / Set up / Back buttons and the co-op ready row stay pinned below it.
  A day that fits looks as it always did, with no scrollbar. Refits when the window resizes.
- Scrollbar: a thin ink grabber (6 px, rounded) on a clear track over the wood; no default
  Godot grey. Mouse wheel, touch drag, and on a pad the stick or D-pad scroll it.

**Controls taught in place (epic "Replace the bottom controls bar")**
- The bottom controls bar is gone: no build slip of key words at night, no corner key line
  by day (one chef or co-op). What stays at the bottom: the night cleaning note, the restock
  note, the lifted piece's strip, the co-op ready marks and the shop's own key line.
- Icon buttons (`game/hud/icon_button.gd`): paper-and-wood buttons for the shop and the menu; the menu button wears an opened flyer (two cream panels, a fold, coral bands).
  Tapped on touch; on desktop and pad they wear their key (Tab, N, or whatever is bound).
- Head keycaps: WASD floats over the chef until all four keys have been pressed; E already
  shows over the chef in range of something to use.
- Door card glow: the CLOSED / OPEN card glows faintly at night so it reads as something to
  flip, instead of a line telling the player to.
- Basket stock tag: tomorrow's stock is a basket of produce with the cost over it and a minus,
  the money the night's restock takes.

**Design review (18 November 2026)**
- Beards sit lower, on the chin and jaw, not the "full beard" of sheets 2 and 4: seen
  face-on in a portrait (a CV, the critic's byline) the full beard and a hat hid the eyes
  and smile and read as the back of a head. Portraits also lean to face level.
- Forty townsfolk a theme: the fourteen drawn ones keep their sheet looks; the rest are
  made from the same kit (`Peg.look_for`), one hook each, and never a beard under a hat
  or a fringe.
- New flat pieces: the reputation meter on the board's card (a bar green, gold or coral
  by level, with notches and its number), a red wear pip on a dirty mop or sponge, a
  four-arrow "move" icon on the shared hold bar, and silhouettes (the model darkened and
  dimmed) for pieces above the player's level in the shop and on the trees.

**Stock you can see (playtest fixes, 17 November 2026)**
- A counter (single, double or long, with or without a tool on it) that holds stock has
  its front doors taken off: an open cubby with a dark back and floor, and the stored
  crates (the same crate the storage card shows) stand inside it side by side a slot
  each, scaled to fit (`Station.INSIDE_SCALE`). The worktop stays clear, so a carried item
  never lands on a basket. Emptied, the counter gets its two doors back.
- An under-counter fridge has a clear glass door (pale frost-blue, white frame and handle)
  that still swings on use, with its crates inside behind it; the glass-door tall fridge
  shows its crates behind its glass. A chilled box out of the cold keeps its red ink.
- A plain tall fridge and the wall cabinet keep their opaque hinged door (`Build.hinge`)
  and the icon card over them; stock in a cabinet hung over a counter keeps its card
  while the counter's own stock goes inside.

**The wall layer (PRD 8.5)**
- The starter kitchen has no hood: the canopy shows only once the player buys one.
- The kitchen's wall cabinets and jar shelf (and any bought hood) are placed pieces now, one cell
  each: two hoods side by side read as the one long canopy (a square frustum squashed to
  0.56 m deep, with a duct to the top of the wall), two teal two-door cabinets, and an
  open shelf of jars over the sink. High pieces hang between 1.38 m and 2.32 m, back on
  the wall, on full-height back walls only (none behind a window or in a doorway).
- The kitchen's sconce went with the fixtures (the PRD's "or goes"); the dining sconces stay.
- A low shelf is half depth, open, on dark wooden sides; a high shelf over it adds teal
  side panels to the floor, a back and a wooden cornice, so the two read as one closet.
- A tall fridge, glass fridge or freezer is the white tall body from 8.3; nothing hangs
  over it.
- A wall piece's ghost hangs where it would go, with a pale green band (ruled top and
  bottom) on the wall marking the layer it takes: the high band for a hung piece, the
  low band for a shelf standing low, the whole height for a tall piece. The prompt reads
  "Hang" and sits above it.

**The upgrade tree (PRD 8.3)**
- A wooden tray like the shop's, but the paper is blueprint blue (`#2c5c8c`) with a faint
  24 px grid and white lines and type; the chosen card is outlined in gold. Cards beyond
  reach are dimmer, with a dashed inner rule. Line kinds read by shape: an efficient step
  is a straight line with a chevron, a specialist an elbow with a white diamond at the
  fork. Quality pips read by shape, not colour. Job icons are new flat icons
  (`job_grill`, `job_fry`, `job_boil`, `job_chop`, `job_slice`, `job_pour`,
  `job_store`, `job_chill` in `icons.gd`). A departure from paper-and-wood, on purpose:
  blueprint says "plans for this piece", not "buy something new".
- Tree steps on a tool are marks on the parent's model, not new models (kept at the art
  pass, 8.7, because each reads at 20 px and keeps the family look): a brass stud on the
  worktop edge per efficient step, grill bars on the char grill, a second pan on the
  two-hob range, a second basket handle on the twin fryer, a motor on the auto slicer,
  an end-grain block for the butcher block, a white fridge body on all four sides under the worktop (a steel-bodied tool such as the stove or fryer is whitened too, so no side reads as steel), with a white door set flush in the body front inside a thin even grey seam, for the under-counter fridge,
  a second tap on the two-tap fountain and the wine rack, and on the rotary grater a
  steel drum with a long crank and a coral knob standing clear of the grater's top.
- A tool on a counter is framed closer on its tree card than the shop's default (camera
  size 1.45, not 2.6), so the part a step changes reads at card size; counters, wall and
  tall pieces and tiered pieces keep the default.

**New tools and food (PRD 8.6, art pass 8.7)**
- Each new tool has its own silhouette at 20 px, on the counter it stands on: the grater
  a tall steel box grater with a handle and a yellow heap at its foot; the bread knife a
  long dark board, a scored loaf and a serrated knife; the juicer a citrus press (coral
  base, steel bowl and ribbed cone, a raised lever with a coral knob, an orange beside
  it); the blender a dark base with a coral dial and a tall glass jug; the steamer two
  bamboo baskets (woven bands, upright slats) and a domed lid on a steel pot, on a steel
  counter; the coffee machine a cream espresso body with a group head, a mug and cups on
  top, on a plain counter; the beer tap a brass tower with two wooden handles and a pint,
  on a plain counter.
- A drink's box follows how it is made: a poured drink (soda, wine) is its dispenser, but
  a juiced or blended one (orange juice, fruit smoothie) is a crate of its fruit
  (`Build._store_kind` uses `Pantry.is_poured`, not `is_drink`). Made-from kinds
  (lemonade, milkshake, steamed corn) have no box of their own.
- New food keeps the 20 px rule, raw and made reading by shape: cheese a holed block,
  then a fluffy heap of strands; sourdough and the crusty loaf a slashed loaf, then two
  thick slices leaning together; breadcrumbs a stale heel, then a golden heap; mussels
  closed blue-black shells, then opened on orange meat; oranges (or a lemon), then juice
  in a tumbler with a fruit wheel on the rim; berries, then a fluted glass with cream, a
  cherry and a straw; ice cream a scoop in a tub; coffee a mug with steam; ale a pint.
- Each new job has a flat icon (`job_grate`, `job_saw`, `job_juice`, `job_blend`,
  `job_steam`) and a short gauge in the prep widget, in the same frame as the first five.

**Floor mess (PRD 9, art pass 9.6)**
- Floor dirt: see "Floor dirt (PRD 9)" in the table below. Shape carries the level.
- A guest who slips lies on their back across the cell, the puddle in front, with dizzy
  stars going round over them and a help bar (hidden until someone helps) filling while
  they are helped up. A guest helping stands beside the middle of the body on the side
  away from the camera, bent over, so the one on the floor stays in view.
- The mop bucket is a yellow pail on castors with water in it and a grey wringer box.
  Its mop stands head up, handle down in the pail, leaning on the rim. A departure (9.6):
  head down in the pail, every mop on the tree looked the same and its dirt was hidden.
  The wringer bucket adds a big coral press with a long steel lever.
- Each mop has its own head, told apart by shape at 20 px: the mop's cotton strands; the
  sponge-head mop's yellow block in a steel clamp with a green stripe; the flat mop's
  wide blue pad on a swivel; the wringer mop's strands under a coral collar. The floor
  scrubber is a coral motor on a round grey deck with a T-handle, parked beside its
  pail and pushed at the chef's side. A dirty head goes from its colour to grey-brown;
  dirty strands also droop and drip.
- There are no wall hooks: small tools sit centred on a wall shelf, in a wall cabinet, or on a counter, pass or sink. The tools: the
  sponge (yellow, green scourer on top); the scourer (a steel-wool pad on a sponge); the
  grease scraper (a wide steel blade on a wooden handle); the spill kit (a coral pouch
  with a white band and a red cross). In a closet the mop stands in the corner and a
  hand tool sits on the low shelf. A tool left on the floor lies flat, the scrubber
  standing.
- The robot sweeper is a flat cream disc with a coral bumper, a dark sensor dome, a
  green light and a spinning side brush; its dock is a dark plate with a cream back post
  and a green charge light.
- The extractor (the hood's tree step) keeps the hood's canopy, adds a coral band at its
  lip, and swaps the square duct for a dark fan box with its blades showing, under a
  short round steel duct. A hood beside an extractor still reads as one line of canopy.
- A treatment's box is a kraft crate of two jugs in the treatment's colour, with a white
  diamond chemical label on the front. A treated cell has a film just under any dirt:
  a cleaner a cool wet blue, a primer a dull matte grey, a finish a warm shine with
  glint streaks (more on high gloss). At night a cell that will not be re-laid (switched
  off, or no box stored) is dimmed.
- Screenshots: `dirt`, `slip`, `mop`, `robot`, `mop_night`, `mop_line` (the whole bucket
  tree in a row, the small tools on shelves, a hood beside an extractor, the chef pushing
  the scrubber), `treat`, `treat_day`, `tree_box`, `tree_food_box`, `tree_bucket`, `tree_sponge`.

**Staff (PRD 10, art pass 10.8)**
- No concept sheet draws the desk, the CVs or staff at work; sheet 5's three staff roles
  were a guess at a feature that turned out differently. Departure (10.6, kept in 10.8):
  a hire is a townsperson in their own look, not a teal-and-brown role uniform, because
  the player hires *people* (Mabel, Otis) and has to tell them apart. A white work apron
  wrapped round the barrel, with a coral waist tie and a small bib, says "staff" from any
  side at 60 px; nothing else changes with the post. The row "Hired staff" under "Rules
  so far" is replaced by this.
- The desk is a small wooden writing desk: a dark drawer pedestal on the left with brass
  pulls, two legs on the right, a teal blotter, a coral pencil pot and a coral-tabbed card
  standing at the back, so it reads as the staff desk and not another counter. The CV
  pile sits on the blotter, a cream sheet per CV up to six, each a little askew.
- Applicants stand in the street's line outside the door at night, like guests waiting,
  so the player sees who applied before reading the pile.
- The desk screen is the menu screen's paper on wood, with coral tabs (CVs, Job posts,
  Staff). Once anyone is hired the Staff tab carries the night's total wages as a big
  figure ("$42") beside it; the staff list has no footer text or controls line. A CV is a cream card pinned at two corners: the face as a peg portrait, the
  name, the post, three rows of stars (Cooking, Serving, Cleaning) and the overall
  rating, and the ask with a coin. Dragged, it tilts and fades toward pale green (hire)
  or pale coral (dismiss) as it nears the swipe point. Haggling swaps the buttons for minus, the figure,
  plus and Offer, with a coral line when an offer is refused.
- The staff list: one paper row per hire with a small face, the post and wage, the
  duties in words, the week as five numbered boxes (a day off crossed in coral), a
  satisfaction meter with a face (happy, flat, cross) in green, tan or coral and a word,
  and the three skills as stars. A named raise is a yellow note with a coin; firing
  turns the footer into two fire buttons beside "Keep them".
- In service a helper chatting shows a cream speech balloon with three dots; one alone
  on a break shows a coral mug. They slip like anyone (lying across the cell, dazed
  stars, the help bar) and a helper with the help-up duty bends over them, as a guest
  does. Helpers carry, cook and clean with the chef's hands and held items, so nothing
  new had to be drawn for their work.
- Wages show as a STAFF line on the restock note (in "more") and on the receipt, with a
  small coral line under it when a wage went unpaid.
- Guests' tolerances (10.1) have no art of their own: the guest card adds a hint line in
  coral ("Hates to wait") or plain ink ("Doesn't mind a mess") once a strong reaction
  reveals it. No numbers are shown.
- Art pass 10.8: every PRD 10 visual checked in both themes at 60 px (people) and 20 px
  (icons). Nothing needed redrawing. Two demos added: `desk_fire` (the fire buttons out)
  and `helpers_slip` (a helper down and another helping them up). `desk_haggle` and
  `desk_restock` already existed and are now listed in `CLAUDE.md`.
- Screenshots: `tolerance`, `desk_line`, `desk_post`, `desk_cvs`, `desk_haggle`,
  `desk_staff`, `desk_raise`, `desk_fire`, `desk_restock`, `desk_wages`, `helpers`,
  `helpers_break`, `helpers_slip`, `helpers_home`, `staff_only` (run each once per theme).

**Paying the bill (PRD 11)**
- No sheet draws paying. The bill bubble is a cream paper slip with a torn zigzag foot,
  three ink lines and a gold coin at its corner, so it reads as "the bill" by shape and
  not as a plate or the order pad (which has a coral binding and a pencil). A guest who
  calls waves with it; a guest queued at the till shows it all the time.
- The printed slip in hand is a small paper card tipped up to the camera, ink lines and
  a coral total. Handing it over shows a bar wider and taller than a patience bar, with
  the slip icon at its left end, over the table, so the two never read as one another.
- The bill screen is plain paper, a coral "THE BILL" ribbon and paper buttons; a table
  picked and an item ticked get a coral border, a table whose slip is out is greyed.
  As built (T-89): the slip is small (400 px wide, courses stacked, ribbon 20, items 16) in the
  top-right corner, 22 px from the edge like the cork board and guest card, over them while
  open. There is no dim layer and the room takes input around it, so other chefs keep playing.
  It pops in from its top-right corner and scrolls its item list if the screen is short.
- Leaving without paying stamps an open coin purse (coral, the gold clasp swung apart)
  beside the receipt's LEFT UNPAID line, one per party up to five, never a strike mark.
- Screenshots: `pay_call` (8), `pay_till` (8), `pay_bill` (3), `pay_hand` (3), `pay_wrong`
  (4), `pay_server` (about 4.5: the server handing the slip over, bar filling; the walk
  from the till is only a cell or two, so the PRD's "walking a slip" moment is brief).
  Checked once per theme.

**How it is made**
- Nothing is modelled in Blender yet. Every mesh is generated in GDScript: chamfered
  boxes (the 3 cm bevel), lathed shapes (bodies, plates, pots, hats) and flat cut-out
  cards (dial, bubbles, effects). The shapes follow the rules, so pieces can be replaced
  by Blender models one at a time.
- Icons and effect frames are polygon artwork in `game/icons.gd`, shared by the world and
  the HUD. Effects are four frames, flat colour, hard edges, no alpha.

**Anchor pass (12 Nov 2026).** The midday style frame (`01_style_frame_midday.jpg`) is the
anchor for the environment and sheet 2 for the character; where they disagree with a rule
or a later sheet, they win. What changed:
- Every box is a rounded box with smooth normals (4.5 cm radius, was a 3 cm flat chamfer).
- Palette moved to the anchor: deep teal `#1f6470` cabinets and tiles against cream, coral
  `#f07a63`, warmer oak planks, greige backdrop `#d9cfc1`, grey paving.
- Walls are 30 cm thick soft cream slabs with no dark trim cap. The knee-high cutaway is
  coral with a cream cap. This overrides "Resolved conflicts: dark cap, no coral face".
- The pass is the anchor's teal counter with the same dark-teal foot as every counter (was a coral block; its coral foot was dropped so a run of counters reads as one set). Tables are
  soft-cornered square tops on teal pedestals (were round); chairs are rounded coral.
- Pegs follow the turnaround: turned wooden foot, darker hem with a yellow stripe, capped
  sleeves, cream mittens with cuffs, a head 12% larger, a tiny coral nose, a soft paint sheen.
- Lighting: a soft key and a high, tinted fill, so nothing is harsh. Cast shadows are soft and only 60% dark; the sun's path is described below. Service runs morning, high noon (about 0.3 of the day), an orange sunset with mauve shade (the sheet 1 evening frame, done by 0.75) while table lamps and sconces come up, then dusk into the moonlit night, complete as service ends; the build phase keeps that night. Filmic tonemapping. The camera needs tight clip planes (1 to 80) or an orthographic view gets no sun shadows, and the sun needs small shadow biases or shadows drift away from their casters.
- Diorama: there is no base board. Floors, paving, road and walls are thick pieces of their own material that rest straight on a large sheet of paper (the theme backdrop colour), which catches the cast shadows as in the sheet 1 frames. There is no garden: the lawn, hedges and picket fence are gone. The road, pavement and street furniture stay, along the right-hand side.
- Street rule: the street runs the length of the entrance wall. Its near end stops flush with the near edge of the floor. Its far end runs on past the tall wall that heads toward the street, to where the street's edge sits on the line of that wall's top edge as the camera sees it (wall thickness plus wall height times 14/15).
- Sun: a real arc, whatever the room's shape. It rises on the right of the screen and sets on the left, leaning 24 degrees toward the camera, so shadows run across the picture: leftward in the morning, short at noon, rightward by evening; at dusk it hands over to the moonlight direction (arc 128 degrees) without a swing.
- Tilt-shift: a screen-space blur (`game/shaders/tilt_shift.gdshader`) on a canvas layer between the world and the interface. The sharp region is the room itself: the convex hull of the room's box (floor corners and wall tops, from `plan.bounds()` and `Scenery.WALL_H`) projected to the screen, updated every frame as the camera eases and the room grows (`GameAudio.update_lens`). Blur is 0 inside it and grows smoothly with screen distance outside it (aspect-corrected, so even left/right and up/down), starting just outside the walls, so the street, pavement and backdrop go soft while the whole room, back walls included, stays crisp. It replaced a depth-of-field blur, which blurred by distance from the camera and so cut off at object edges (the door frame blurred while the pavement beside it stayed sharp). The interface is not blurred. The options screen (O) turns it off; `TILT_SHIFT` in `game/main.gd` is the default.
- Shading: every solid surface uses one cel shader (`game/shaders/cel.gdshader`): three gentle light steps blended with a soft falloff, smooth cast shadows, and a fine procedural grain on warm wood. The ink line is a second pass (`game/shaders/ink.gdshader`) that draws each solid again, slightly swollen and inside out, tinted by its surface colour. The hull is pushed out along a smooth direction: lathed meshes (`Build.lathe_mesh`) split NORMAL at crisp rims for the cel shading, so they also carry one averaged direction per position in CUSTOM0, which the ink pass uses (other meshes fall back to NORMAL), keeping the line unbroken at rims. A screen-space outline was tried and dropped: it gave dashed lines where two edges ran close together.
- Red ink on a box out of the cold (T-162; no longer drawn: a supply block keeps its box cold): a chilled or frozen box that sits where it is not kept cold (on the floor, on a bare counter, in a fridge when frozen) is drawn with `Build.danger_ink`, which swaps each cel material for a cached twin whose ink pass is `Build.DANGER` and 0.03 wide (default 0.011). A box tag card (cabinets, fridges) gets a `DANGER` rim in place of the ink one. Same rule as the door's "out of the fridge" line (`Kitchen.out_of_cold_at`). Screenshot: `REGULARS_DEMO=loose_box` at 3 s.
- Proportions: pegs are drawn at 1.3 times their built size (`Peg.SCALE`), about 1.5 m, so they stand head and shoulders over a counter as in sheet 1. Tables, chairs and worktops are thicker to match (table top at 0.74 m, chair backs to 0.9 m). The grid is unchanged.
- Roundness: every lathed shape has the gentle bends of its profile turned into curves, so bodies, hats, pedestals and lamp shades have round silhouettes. The chef's toque is a soft crown with five billowing lobes. The default furniture bevel is 5 cm and the entrance arch's is 5 cm. Walls are crisp: 2.5 cm.
- Street props follow sheet 12b: a lamp post with a stepped foot and a four-sided lantern; a bench of thick slats on dark chunky legs with a leaning back; a teal bin with a thick dark rim; a wooden balance bike (wooden wheels, dark tyres, coral frame, wooden saddle and handlebar); a tree with a chunky trunk, branch stubs and a lobed crown in a stone surround with grass.
- Outside bin (EPIC-20): the sheet 12b teal drum stands on the kerb side of the pavement just past the doorway (world x `Game.KERB_X + 0.5`, z `DOOR.y + 0.5`; `Scenery.outside_bin_at()`), on the far side of the door from the queue line, so no guest stands on it. The diner's bench moved up the street to make room. The seaside has its own copy by the boardwalk rail, at the same spot, between two rail posts. Its lid is a hinged node (`Scenery.flip_bin_lid()`): it flips up, waits a beat and drops shut with an elastic bounce, like the door card. The pavement is now three tiles deep: a chef walks the two open rows (columns `W`, `W + 1`, `Game.PAVEMENT`) to either end of the street and steps up beside the bin; the back tile (`Game.KERB_X`) is closed to everyone and holds every street prop (diner and seaside alike, planter included), painted as a paler kerb row. The menu board's cell (`Game.BOARD_CELL`) is closed to walking.
- Room: arranged as in the sheet 1 frames, as an L. The kitchen's back wall stands two rows forward of the dining room's, with a short jog wall between. The entrance and the street are on the right-hand side (the low coral wall with the arch); the near-left side has no wall, the floor simply ends. The cooking line (two stoves, bin, counter) runs down the left wall under a hood with wall cabinets beside it; the fridge, a round-topped doorway, the plate stack and the sink are on the kitchen's back wall; the pass runs front to back with a till on its far end. Tables have a slab top with a small bevel on a slim pedestal; chairs stand on four dark wooden legs. The first room is still 10 x 7 with the 4 x 2 corner behind the kitchen left as bare ground; the player can floor it.
- Walls follow the sheet 1 frame, not sheet 11: plain cream with flat tops and no dark cap. Each run is a union of overlapping slabs, so corners and openings have no seams. Where a tall wall is cut short the cut face is painted coral (sheet 11's cutaway rule). The diner's windows are real openings lined with a rounded coral frame, no glass or sill. The seaside theme keeps a solid wall with portholes. Windows are bought in the shop, one per 1 m wall length on any full-height wall, and none appear by themselves. Departure: each is drawn 0.8 m wide (frame 0.94 m; the porthole ring 0.88 m across) and centred on its length, narrower than the old 1.3 m, so two side by side read as a pair, not one merged hole. The kitchen's round-topped opening is gone: the player now builds the room (below).
- Built rooms: walls are drawn from the floor plan by one rule, after sheet 1 and sheet 11's cutaway. A wall with floor in front and bare ground behind (the back and left of any room) is a full-height cream wall; every other wall, those between two floors and those on the street side, is the knee-high cutaway with a coral face and cream cap; on the near side the floor simply ends. Dining (plank) back walls get wainscot or clapboard and a sconce near each end; tiled walls stay plain. Doors in a tall wall have a coral frame and a teal door standing ajar; in a knee-high wall they are a pair of teal cafe doors on coral posts. Archways are round-topped in a tall wall and two cream posts with coral ball caps in a low one. One that cannot be used turns grey under a gold road-sign warning card (a new icon, `warning`). Build tools show as green squares or bars on the floor, coral where refused or being removed.
- Kitchen models: a single sloped hood canopy over the stoves with a run of tall wall cabinets beside it; the stove follows sheet 8 (raised back, four burners with the pan on the back one, a knob row, an oven door with a window and bar handle); the bin is sheet 8's dark tapered tub with a steel rim; the pass has one unbroken teal body and worktop (the frame's colours, not sheet 8's coral front).
- Dining: long floorboards running front to back in a calmer brown; a small candle in a glass on each table in place of the mushroom lamp. The framed prints and the coat stand are gone; sconces and the jar shelf stay; the rug is now a piece the player places. Pavement slabs are 1.5 m. The paper darkens gently toward its corners.
- Finishes and rugs (13 Nov 2026): parquet is a basket weave of honey-toned slats, four squares of three per cell, turned alternately; marble is a glossy slab per cell, pale stone and grey-green in a checker with two dark veins each. Wall finishes are a thin sheet on the room face, above the wainscot on a dining back wall and full height elsewhere, cut round windows and doors; on a knee-high wall they cover both faces under the cream cap. Sage paint is flat `#a8c6a0`; striped paper is cream with 10 cm coral-pink stripes every 25 cm; rose paper is deep rose `#7e3a4c` with small gold diamonds on a 30 cm half-drop. The rug keeps sheet 10's look (cream, coral and teal bands, fringe) at 2.8 x 1.7 m on a 3 x 2 cell footprint, now a piece the player places rather than fixed scenery. Departure: none of these finishes are on the concept sheets; they were picked to read at the fixed camera against the cream walls and the oak planks.
- Cash register (13 Nov 2026): the till on the pass is a proper register, after sheet 1: a cream body on a coral cash drawer with a brass pull, a sloped deck of chunky cream and dark keys with a long coral total key, a dark display pod with a lit amber window, a coral price flag popped up on a stalk, a receipt curling out of the back, and a brass crank on the side that faces the camera. At 20 px it reads as a cream block with a dark band and a coral drawer.
- Chairs (13 Nov 2026): the legs are dark wood (`WOOD_DARK`), not pale, so they read against the plank floor. The front legs splay slightly at the foot, a stretcher runs between each pair, and the back legs carry on up as two posts holding a low coral back panel under a wooden top rail (0.92 m), with a thin wooden seat frame under the coral cushion. One helper, `Build._chair`, draws every chair; it takes the same arguments as the booth branch's helper, so the four-seat table gets the same chair once merged. Departure from sheet 10: the back is a panel between posts, not a solid coral slab, so the chair reads as wood and coral rather than a coral block.
- Street dressing (13 Nov 2026): a raised two-tone stone kerb in 1 m blocks along the road, dark drain grates in the gutter, a zebra crossing between two road dashes by the lamp, a coral pillar box with a mail slot and a stubby teal hydrant with brass caps on the kerb row, small coral, cream and yellow flowers in the tree's grass square. Seaside: a stack of fish crates, a wooden lobster pot with teal bands, a coil of rope, a coral and cream life ring on a post by the rail, a coral rowing boat and a coral buoy with a lit top on the water. Everything stands on the kerb row (the rail side on the pier), on the road or in the sea, never over the queue line along the shop wall. Departures from sheet 12: the pillar box, hydrant and crossing are not on the sheet; the boat is kept on the water so it hides no pavement. The parked car on the far lane was removed (23 Nov 2026).
- Recipes and the menu (PRD 1, 13 Nov 2026). The fridge, the plate stack and plates are gone; cooking is ingredient stations, tool stations, tickets and trays. Screenshots: the `ticket`, `tray`, `prep_*`, `menu`, `restock`, `night0`, `walkon` and `orders_card` demos.
  - *Ingredient stations* (`Build._ingredient_station`; since PRD 8.4 their tops are the boxes of stock, see "As built"): sheet 8's counter unit, one per ingredient, its top showing what it hands out, raw, so it reads at 20 px. The body follows the ingredient: a cold cabinet for patties and cheese, a slatted wooden crate for vegetables and buns, a slumped burlap sack (on a wooden counter: belly, folded rim, a rope round the tied neck, a stitched patch, its own raw food spilling over the mouth) for potatoes and onions, the soda fountain (on the plain counter, like every drink dispenser: a coral tower with a paper band, two steel taps and a steel drip tray), and for the seaside a sea-blue icebox (lid propped open at the back, crushed ice, the catch on top) for fish and calamari, a low wicker bread basket with a coral-checked cloth, and a wine barrel on its side with steel hoops, a brass tap and a filled glass beside it. Ready-made: a steel counter with an open steel tub (floor, four thin walls, a paler rim, no lid) heaped with the prepped food, so the tub reads by what it holds, and a green tag. Departure from sheet 8: its cream retro fridge is not used; meat sits in a plain cold cabinet, because there is now one station per ingredient and a row of fridges hid the stoves.
  - *Seating branches* (EPIC-87; `BuildStations._chair`/`_chair_fast`, `BuildStationBody._table_tile`, picked from `Upgrades.seat_path`/`seat_steps`): hard and soft read at a glance, in both themes. **Fast** is bare light wood with no cushion: a ladder-back chair with a plank seat (step 1), a backless stool (step 2), and a table on a plain square post with no cloth and no candle. **Comfortable** is dressed: Chair 2 and 3 have a plumper coral cushion (Chair 3 adds a second back cushion; the back stays under 0.9 m so faces show), and the Comfortable table has a cream cloth with a coral band hanging at its open edges and keeps its candle. The Booth seat keeps its teal booth back. Plain Chair 1 and Table 1 are unchanged. Colours are the shared palette, so both themes use the same pieces on their own floors. Demo: `REGULARS_DEMO=seating` (shoot at 3), a guest at every piece.
  - *Tool stations*: the fryer (a steel unit with a deep well of golden oil, a basket hung on the back and a drain rack on the right where fried food rests), the stock pot (a big steel pot on a ring burner, lid tipped back), the chopping board (a thick honey board on a worktop with a big kitchen knife) and the slicer (a deli slicer: a round steel blade on a coral base with a sliding carriage). The stove is unchanged. None of these are on the sheets; they keep the stove's steel and the counters' teal so the kitchen reads as one set.
  - *Plates, cups and trays* (17 Nov 2026, replaces the tray-per-order look): food goes out on cream plates again (sheet 9 restored), one plate per menu item, and drinks in cups. There is no plate stack (T-50): plates stand in the dish rack. The cup stack is the same counter with pale tumblers (a coral rim band) upturned in two rows; the tray stack (bought, optional) the same counter with wooden serving trays. Before plating, food combined on a worktop stands as a loose stack in the order the menu item lists it, so a bun wraps the patty however it went on; a single made thing alone looks as it always did. An empty cup is a pale tumbler; a filled one is the drink's own glass or mug. Carried, two dishes sit side by side in the hands, or up to four two-by-two on a tray board. At the table each served plate is set in front of its guest as it arrives (the main on a plate, the side on a smaller one, the drink beside them). A dirty plate is smeared with gravy and crumbs; a dirty cup has a last drop and a bent straw; both stand on tables; in the sink plates lean in the basin and cups stand upright at its right-hand end (straw and rim showing, above the foam when piled), four dishes drawn at most with at least one of each kind whenever both soak. Departure from the PRD 1 trays: an order is now several dishes, not one tray, so the ticket's slip colour no longer appears on anything carried.
  - *Food*: diner: lettuce (a round head, then a ruffle of five glossy leaves), tomato (a red ball with a green stalk, then three slices), onion (a ball, then three rings), cheese (a block, then a slice turned 45 degrees), potato (a lumpy matte brown spud of three merged balls with dark eye dots, then a heap of pale cut sticks on the board; fries are pale sticks in the basket raw, a loose heap of golden sticks once fried, and stand in a coral carton once plated), corn (a cob in green husks, then bare), soda (a coral cup with a straw). The patty keeps its five looks. Seaside: see the bread roll, fish fillet (after sheet 9b's salmon: a salmon block with fat lines raw, a golden crust with two grill marks done), calamari (a pale squid on its side, then a heap of three battered rings), lemon wheels, courgette rounds, red pepper strips, new potatoes (glossy with parsley once boiled), green beans (a tied bundle, then loose and brighter) and white wine (a stemmed glass, the wine deepened to `#e8cf5e` to read on the pale glass). Departure: the fish is salmon, not a generic white fillet, so it reads as fish at 20 px.
  - *Dish icons* (`Icons._dish`): a drink is a coral cup in the drink's colour, wine a stemmed glass; anything else is its ingredients as colour bands, bread as a dome on top and a heel below (sheet 9's "stack of distinct colour bands reads best small"). A dish in a bread roll is drawn side on instead: the back crust with three scored lines, the filling lying across it and poking out at both ends (a fish as a salmon-coloured fish with a tail and an eye), and the front of the roll over its lower half, so a Fish roll never reads as a burger. Used in thought bubbles, on tickets, on the board and the menu screen.
  - *Ticket rail* (now the order column): a column down the left edge (22 px in, 210 px wide), from 320 px down to 290 px above the bottom so it clears the calendar, money tag, toast and the touch stick. Oldest note at the top; every open ticket is in it. Each is a cream paper ticket with the guest's token (a disc in their shirt colour with their initial), each item's icon and name, and a ring per ingredient that fills green with a tick once its item has been served (shape and colour). It scrolls with the mouse wheel, a mouse or finger drag, or a small white chevron (cream-white fill, ink rim) at the top or bottom that shows only when notes are hidden that way and glides one note in 0.2 s. Scroll bars are hidden. Only the column and chevrons take input. Not on the sheets; built from sheet 14's paper labels.
  - *Prep gauges* (`game/prep_widget.gd`): flat cut-outs over the tool, sized like the cook dial (sheet 13's style). Chop: a wooden bar with a notch in the middle and a steel knife sweeping across it, and three slots under it that fill with a green disc and star (hit) or a coral cross (miss). Slice: a row of six pips that fill as you press, the last one a star. Pour: a pale glass filling with the drink's colour, an ink line with a gold star at 85% (good from there to the brim); an overflow spills over the rim. Boil: a dark ring of twelve segments round a steel pot that fills as it cooks; once done, the lid rattles. Fry rack: a steel rack with golden drops counting down the rest. The grill keeps the doneness dial. The result pops over the tool: good is a gold star that spins up, plain a paper dot, bad a coral cross that wobbles (shape and motion differ, not only colour).
  - *The chef's burst and penalty* (`game/player.gd`): a burst draws three paper speed lines trailing behind the chef and a small gold star spinning over the head; a penalty a pale blue sweat drop and a wobble of the whole body. Sounds: `zoom` and `wobble`. Not on the sheets (sheet 6's poses suggested the lean).
  - *Menu screen* (`game/menu_screen.gd`): a cream tent card with coral trim, in the receipt's family. The list: three columns (Mains, Sides, Drinks), each item a cream paper button with its icon, name, one to three coin marks for the price level (the rest faint) and the dollars; an item that cannot be made tonight is greyed with the reason in words. Below, tomorrow's stock: a switch per kind of ingredient station and the night's cost. An item's page: a live 3D picture of the item on a tray, turning slowly; "From the kitchen" chips, one per ingredient, ticked on or off (a ticked chip has a coral rim and a drawn tick in place of the "+"; the stack keeps pantry order, bun at the bottom, so there is no up, down or out); the name field; Cheap, Fair and Dear chips (the chosen one with a coral rim); "Off tonight" and Delete. On a pad, naming uses a letter grid. Not on the sheets.
  - *Build-phase notes*: night zero's hint and the restock note are taped paper notes over the build slip; the restock note shows tomorrow's total and lists its lines when clicked.
  - *Menu board* (`game/menu_board.gd`): tonight's item names chalked in cream on the street side of the A-frame on the pavement by the door, up to five names then "and N more". Guests stop there to read it; one who walks on thinks "Nothing I liked on the menu" and turns away.
  - *The critic's clipping* (PRD 2, `Hud.clipping`, 13 Nov 2026): a newspaper cutting beside the end-of-day receipt on the clipboard, in grey-cream newsprint (`#ede5d0`) scissor-cut a little crooked, with a soft shadow and a faint ink edge, tipped 1.5 degrees. Masthead "THE TOWN CRIER · DAY N" over a double rule; a headline picked by stars; five stars, earned ones solid gold with an ink rim and the rest hollow outlines; four rows, each a token icon (speed: the hourglass; cleanliness: a teal four-point sparkle; food: a silver cloche on a plate; variety: a menu card with a coral band), the word and five pips, earned ones solid coral discs with an ink rim and the rest thin open rings (shape, not only colour); the confirm-or-contradict line in quotes; the byline: the critic's peg, head and shoulders, leaned back so a hat brim does not hide the face, a quill and "Name, our critic" (the first adds "Yes, that Name"). After the reveal a cream quill with an ink nib sits by the critic's name in the town book and on their guest card (with the word "Critic"); the town book gets a "Last review" button that shows the clipping alone. Not on any sheet.
- Still short of the anchor: no range hood, and nothing is modelled in Blender.

**Departures**

| Topic | What the game does | Why |
| --- | --- | --- |
| Faces | Built from small sculpted dots and strokes on the head, not textures. Nose dropped everywhere (the small-size rule). | Stays crisp at any zoom; no texture pipeline. |
| Mood tint | Each feeling has its own head colour: red for anger (deepening as patience runs out, replacing the old orange), green for disgust (by stage), a warm rosy glow for delight. When anger and disgust are both felt the head splits: red from the forehead, green from the chin, with a soft line between. See "As built". | Flat colour only; reads the same at 60 px. |
| Patience | A chunky patience meter stays under the thought bubble. | The face and tint alone were too slow to read across six guests. |
| Names | A small ink name tag stays over each guest. | "Named townsfolk" is the point of the game; prompts say "Serve Mabel". |
| Thoughts | Other states show one bubble (Zzz, heart, bill); a waiting guest shows a row of thought bubbles, one dish icon per item still to come (main, side, drink), side by side along the camera's right and centred over the head; with two or more they shrink to 0.24 from 0.3. Serving an item removes only its bubble; the rest do not re-pop. Disgust has its own smaller bubble beside it (below). A guest waiting to order shows a notepad: a cream pad with an ink rim, coral binding, three ink lines and a gold pencil (not on the sheets); once ordered, the row shows what they ordered. The written thoughts are still recorded in `sim/` but no longer shown. | Sheet 13. |
| Popups | "+$12" stays as ink text beside the coin. "ready!", "burnt!" and "walked out" became stars, flames and the anger mark. | Amounts matter; the rest reads without words. |
| Felix and Nell | Looks invented from the kit (auburn side-sweep and cream collar; top-knot and periwinkle dungarees). | Never drawn. |
| Logo (title screen) | A placeholder drawn in code (`game/title.gd`) after the bottom-left peg-doll logo on sheet 15: gold and orange letters with an ink outline, four peg heads on them (chef, two buns, red cap), a teal slab on a wooden rim with a chequered dome behind, a burger at the foot. No "Town Diner" banner. | The subtitle is undecided. A drawn logo should replace it. |
| Stove | Steel body, one large burner with the frying pan always on it. | One cooking slot per stove; a pan over four small burners looked wrong. Steel keeps it distinct from the teal counters. |
| Patty looks | "Nearly there" and "dry" are looks only. The game has three item kinds (raw, prepped, burnt); how well it was cooked is the ingredient's quality (good, plain, bad). The fish fillet has the same five looks. | No gameplay change from the looks. |
| Controls | The chef turns to face the way it moves (eight ways), and uses whichever neighbouring station is most in front, preferring one with something to do. | One key moves diagonally across the grid from this camera, so the chef almost never faced a station squarely. |
| Dial | Shown while a patty cooks; hidden once it burns (flames take over). | The burnt state needs no gauge. |
| Fridge | Removed with PRD 1. Meat and cheese come from cold-cabinet ingredient stations (see As built). | One station per ingredient. |
| Station states | Sink: dirty plates lean in the basin; at 6 (10 with a dish rack) a lumpy white foam dome rises over the rim with pale teal bubbles above. Bin: a mound of scraps rises with each one; full, a dull green bag (`BAG`) bulges over the rim with scraps on top and three on the floor. (Messy pieces show the floor's grime motes; see "As built".) Washing plays the bubble effect. | The sheet's crumpled paper is kept as scraps; the green bag is added so the overflow reads at 60 px against the brown tub. Screenshot: `REGULARS_DEMO=messy`, at about 10 s. |
| Floor dirt (PRD 9) | Greasy brown, lying flat on the floor, each level its own shape: 1 three round drops; 2 one puddle of overlapping blobs with a dark ink rim; 3 a bigger lobed puddle, rimmed, with a pale wet glint and stray drops; 4 the whole cell, a rimmed rounded square with a long glint. Footprints (two pairs of soles and heels, heading the way they walked) on cells dirt was tracked onto: dark, or pale over a big puddle. (`game/floor_dirt.gd`) | Shape carries the level, so it reads without colour; the rim keeps it readable on planks as well as tile. Screenshot: `REGULARS_DEMO=dirt`, at about 7 s. |
| Outer walls | Stand just outside the floor instead of centred on the grid edge. The front cutaway is centred on its edge. | Keeps the back row of stations and the floor whole. |
| Cutaway | Wall colour with a dark trim cap, including the right-hand wall, which had no wall before. | "Resolved conflicts": dark cap, no coral face. |
| Kitchen dressing | Wall cabinets on the left wall, jar shelf by the stoves, no range hood. | Nothing may hide a stove or its dial. |
| Four-seat table | Sheet 10's square plank top on four square legs, with a chair on each side: two coral, two wood (darker legs), same size and back height as the table for two's. | One piece per cell: the chairs stand on the seat cells. |
| Booth | Teal benches with a coral seat cushion and two coral back cushions on a dark wooden plinth, facing across a narrow plank table on a dark pedestal. Seats one guest per bench, not sheet 10's two; backs stop at the chairs' height. | Fits one cell like the other tables; a four-seat booth would need two cells. |
| Lighting | Sconces on the far walls, a mushroom lamp on each table, a street lamp. No floor lamp. All come up as the sun goes down. | Every corner in the room is walkable. |
| Shopfront | The hanging burger sign sits on the coral door frame. No awning or upper wall. | Those only show in title and photo views, which do not exist yet. |
| Camera | Same angles. Between days the view is wide so the whole slab and its edge are in frame. While the chefs play (service and the build night) it follows them: as close as it can while every chef and 2.5 cells of floor round each stay on screen, out to a limit (size 7 to 14, `GameCamera` in `game/main/camera.gd`). One chef alone sits at about size 8 (characters about 120 px tall). | Players could not see detail wide; a big room cannot fit on screen anyway. |
| Palette | Brief values nudged toward sheet 7; the dining floor is less saturated than either. | Under warm light the sampled orange glowed. |
| Font | Patrick Hand (open licence, `assets/fonts/`), set in capitals on the interface. | The sheets use hand-drawn rounded capitals. |
| Service HUD | A square desk calendar (coral "DAY" header, binder rings, wooden back) with a wooden clock beside it: 8 am to 8 pm over the day, with a window showing the sun or the moon. The money tag hangs from the calendar on a string and swings as a pendulum. Walkouts are on a pinned cream card on a framed cork board that hangs on two ropes from the top of the screen. The prompt is one wood-edged tab holding the keycap and the word. The controls line shows on day 1 only. | Replaces sheet 14a's plaque and sun dial at the user's request. |
| HUD motion | Every prop moves, with a sound: the clock rolls out from behind the calendar (roll). A new day: the clock rolls back, the calendar lifts with a soft shadow left on the desk (lift), jiggles (rattle), turns a page over the top (page), thumps down (thump) and the clock rolls out. End of day: the tag is torn off (rip), flutters (flutter) and lands on the receipt's right edge (rustle); the board is pulled up on its ropes (rope). Building: the old tag drops away and a new one falls from behind the calendar and dangles (rustle). Service: the board drops in on its ropes. A walkout: a rubber stamp comes down and thumps the next slot (stamp); the ink is glossy, creeps slightly and dries darker over about two seconds, with gaps and specks from the rubber. | The new tag drops when building starts, not at the next service, because money is needed while building. Sounds are made by `tools/make_sfx.py`. |
| Receipt and game over | Receipt rows are capitals with colons and no icons, a coin stack by the total, and a taped yellow "TOWN GOSSIP:" note. The game-over card is a tent card on a wooden stand with a dark ribbon reading "CLOSED DOWN" (the sheet says "GAME OVER") and three centred lines between ornament rules. | Sheets 14b and 14c. |
| Options | O opens a clipboard card with Audio (SFX and music volume) and Graphics (tilt-shift on or off) tabs. The game pauses behind it. | Not on the sheets. |
| Pause card: Chefs | A Chefs section under the PAUSED ribbon, above Resume: one row per seat up to `MAX_CHEFS`. Filled: the `ChefTag` disc (32 px, the chef's trim, the digit on it) and the device in words at 18 px (Controller, Keyboard, Touch), with "Hold Start to leave" at 15 px in that player's glyphs (pad only, none for the last chef). Empty: a hollow ring (`SeatRing`) and "Press Start on a controller to join". Holding Start fills a coral ring round the disc over a second. Rows pop in like the card. | Shape says it as well as colour: the digit, and the ring for an empty seat. Rows are not buttons; the pointer stays on Resume, Options and Quit. Screenshot: `REGULARS_DEMO=pause_coop REGULARS_INPUT=pad`, at 3 s. |
| World-space bars | Cooking dials and patience bars always draw on top of the room. The order bubble sits above the patience bar. | They were hidden behind the kitchen and each other. |
| Disgust stages | Nothing shows until disgust reaches Ick. Ick: two wavy stink lines. Disgusted: three lines and a puff. Revolted: the sheet 14 green cloud. The icon shows in a second, smaller bubble up and to the right of the last order bubble, so the guest's request stays visible; it takes the main bubble's place only when no order bubble is up. | Sheet 13 effect, split into three stages to match the rules. |
| Resting faces | Guests look content from a lower joy (0.4) and only look impatient or angry late (patience under 0.35 and 0.15). | The default read as scowling. |
| Themes | Chosen with `REGULARS_THEME=seaside`. Seaside swaps walls (clapboard), windows (portholes), wall art (life ring and paddle), floors, pavement (boardwalk with rope bollards) and road (sea with foam). Stations are untouched. | Sheet 16. No picker yet because the title screen is open. |
| Town book | A second page on the end-of-day clipboard (T): the gossip-note yellow paper, a dark ribbon, each townsperson's name with five ink-rimmed pips and an up or down arrow for today's change. Standing reads by pip count and a word, never by colour alone. Clicking or tapping a row (faint ink band and pointing hand on hover) opens that person's page on the same clipboard: a dark name ribbon, their peg (head and shoulders), the same pips and arrow with the status word, visits, friends, what they order, "Expects a deal" in dark coral, and a Back button; never their tastes. The critic's quill and "Critic" show only after the reveal. | Sheet 14 suggested the gossip note as the home for reputation; a full list needed its own page. |
| Receipt and door card | The receipt has "Town book" and "Set up for day N". There is no "Open" button: an OPEN (leaf green) / CLOSED (dark coral) paper card hangs on two strings from a nail under the door lintel, facing the street, and E at the doorway spins it on its string with a swing from the nail. It reads by colour at 20 px; the lettering is a bonus. | Not on any sheet |
| Half price | Uses the keycap prompt ("HALF PRICE FOR GUS"), a small star burst and the heart bubble. No new art. | Not on the sheets. |
| Shop | Opened with Tab between days. A wooden tray with a paper inset along the bottom. On a kraft mat, one row of pieces (a live render of each model with its price underneath, no card behind it) slides left and right so the selected piece is always in the middle, over a white disc with a blurred edge. The pieces either side are small (42% of the middle one) and close together, about five each way, fading out toward keycaps at the ends that point left and right. As a piece comes into the middle it grows to full size, lifts, tips toward the camera and starts to turn slowly. Under the row: the name and a few plain words on what the piece does (no punctuation), then the ink-rimmed cream search box on the left, the coral category tabs centred, and the key reminders on the right. No level readout. Nothing is drawn in the middle of the screen, so the room stays in view. Models are drawn in their own little world from the game camera angle, without SSAO or tilt-shift. Flyers are a stack of printed sheets under Extras. Every move has a sound: `slide` (tray in and out), `tick` (piece to piece), `tab` (category), `flip` (door card). | Not on any sheet |
| Reach marks | Carrying a fern or any decor piece, the bin, a fine floor, paint, wallpaper or a rug marks every seat, drawn over furniture so chairs never hide them. Four levels, each a different shape: *on* (all the joy) is a `GOOD` green square with a `PAPER` rim, so it still reads on the green ghost of a floor being laid; *beside* a big `GOOD` disc; *in view* a small pale one; *not reached* a `DANGER` red disc. A seat already at the decor cap gets a *full* tick: a white check outlined in `TRIM`, the same size on every mark. The fern, bin and rug also lay a pale white square for their reach; floors and finishes do not, having no single centre. | Not on any sheet |
| Guest card | Click a guest during service: a cream label card under the punch-card with the name, standing and visit number, what they are doing, once served a teal "Paying $N · ordered extras" (or "in a hurry") line in words, four ink-rimmed meters read by length, and their last six thoughts, newest first. | Sheet 14 has no inspect panel; built from its label card. Nothing marks the chosen guest in the room yet. |
| Placement ghost | The real piece bobs just off the floor under the mouse. Where it cannot go the piece is hidden and a red cross lies on the spot, drawn through any furniture already there. | Shape, not colour, says yes or no. As built: on E or a click the cross wobbles about 0.25 s and a toast says why; the "E Put down" prompt turns muted tan (`#c9b9a3`) while the spot is refused. |
| Player-built partitions | The sheet 11 partition, 1.0 m at tier 1 and 10 cm taller per tier. Higher-tier furniture keeps the yellow skirting bands. | Tier dressing is a placeholder. |
| Floor lamp (PRD 7) | A slim brass post on a dark disc foot under a warm, faintly glowing drum shade with a coral rim; the game hangs a light over it, so it glows at night like the table candles. | Sheet 10b's corner floor lamp, simplified to one shade. |
| Flower stand (PRD 7) | A three-legged wooden stand with a shelf, a coral pot and a posy of cream, yellow and coral flowers over leaves. | Not on a sheet; built in the fern's spirit (coral pot, leaf greens). |
| Coat stand (PRD 7) | A dark wooden post on a cross foot with four pegs, a coral coat with a collar and buttons, and a teal hat with a coral band on top. | Sheet 10's coat stand; the coat and hat make it read at 60 px. |
| Gumball machine (PRD 7, diner) | A coral fluted foot, a red box with a chrome dial and coin slot, a glass globe of five-coloured gumballs and a red cap. | Not on a sheet. The only glass in the room; the balls carry it. |
| Jukebox (PRD 7, diner) | A teal cabinet under a coral arch with glowing bands across it (one more a tier), a dark record window with a disc, a wooden grille and two glowing bubble tubes. | Not on a sheet; the diner's showpiece in the palette roles. |
| Potted palm (PRD 7, seaside) | A sand-coloured pot with a seafoam band, a ringed two-tone trunk and seven drooping fronds of flattened leaf balls; taller each tier. | The seaside's fern. |
| Ship's lantern (PRD 7, seaside) | A brass-caged glowing glass with a hanging ring, on a rope coil on an iron-hooped barrel. | Not on a sheet; brass from the seaside wall art. |
| Aquarium (PRD 7, seaside) | A wooden cabinet holding an opaque blue tank in steel corner posts with a teal lid; weed and fish (one more a tier) sit on the two faces the camera sees. | Glass was tried and washed out from the fixed camera, so the water is opaque. |
| Counter stool (PRD 7) | A small round table on a dark pedestal with a candle, and one chrome stool with a coral cushion on the seat cell, where a chair would be. | Kept at chair height so a seated guest sits right; "high" in name only. |
| Dish rack (PRD 7) | A worktop with a dark wooden rack of coral and cream trays standing on end. | Trays, not plates (PRD 1 retired plates). |
| Second bin and sink (PRD 7) | The same models as the first; both are now ordinary catalog pieces. | |
| Theme card (PRD 7) | After Play, the title card turns over: "Which restaurant?", a row a theme with a swatch of its room (back wall with the cutaway stripe and a window, the kitchen's chequered tiles, the dining planks, ink-edged) beside a coral button with the name and a line on what it serves, then Back. The same ink frame and pointer tab as the title. | Not on a sheet; built from the title card. |

| Player tag (PRD 4) | A disc in the player's trim colour, inked rim, the player's number in cream; a ticked cream disc beside it when that player is ready, an empty ring while waiting. On prompt bubbles, hint lines, build-slip rows, the receipt and under the door card. | The number makes two players differ by shape, not only trim colour. |
| Prompt tab (T-103) | The prompt bubble's wood rim is the chef's trim colour (3 px, coral when playing solo) instead of ink, and the tab is about half its former size (`PROMPT_SCALE` in `day_ui.gd`; fonts floor at 12 px, the co-op number tag at 16 px). | Tells co-op prompts apart at a glance and stops them covering the restaurant. |
| Co-op station cursor (PRD 4) | The amber frame becomes each chef's trim colour, with one small tab on its near corner per player number. | Amber stays with one chef. |
| Aim marker (T-100) | A small flat amber square (about 0.35 of a cell, alpha 0.4; the chef's trim colour in co-op) on the cell Aim or Reach points at, fading and scaling in over 0.12 s and gliding between cells. On a controller its size follows the trigger depth: about 0.55 of full at the half pull that starts Aim or Reach, full size at a full pull, smoothed (Shift, Alt and the touch buttons are always full). At wall-shelf height while reaching. Much quieter than the station cursor, which it sits inside. | Not on a sheet. |
| Door card, half turned (PRD 4) | With two chefs, the first to use the card turns it half way (edge-on to the street); the second turns it the rest. | |
| Tools on counters (PRD 8.2) | A tool is a top on a counter and keeps its own body, so a stove, fryer or pot on a counter turns it steel and a board or slicer keeps the teal cupboard. A tool set on the pass replaces that length of the teal run; lifted off, the pass look comes back. | The tool replaces the counter's look rather than sitting on a separate worktop. |
| Double counter (PRD 8.2) | One cell, same height: a column of three drawers with brass pulls down each side (one side shows from any turn), and a bare one swaps its two front doors for two rows of drawers. A tool on it keeps the side drawers. | More storage, said by drawers, not by height, so items still sit at worktop level. |
| Boxes and storage tags (PRD 8.4) | A box of stock is the old ingredient station's top lifted onto a low body of its own: a wooden crate, a white cold box with a frost-blue band (patty, cheese), the sea-blue icebox (fish, calamari), a sack or bread basket, or an open steel tub heaped with the prepped food and a green tag (Prepared). Placed in a counter or under-counter fridge it stands inside it (doors off, or behind the fridge's glass); in a tall plain fridge or wall cabinet it is not drawn, and a row of camera-facing tags over the cell names what it holds, each a cream card with the raw food in front: round with an ink rim for plain kinds, square with a frost-blue rim for chilled ones, a green dot for Prepared. In the shop a box is shown at about twice its size. | Tags only where there is no room to show the box. |
| Marinated box (EPIC-132) | The kind's own box with a dark glossy tray laid over the top, a low wooden rim round it, and a paper tag flecked with herbs on the front (`Stations._marinated_trim`). Marinated food wears a faint amber sheen with three herb flecks on top (`BuildFood.glaze`), on a lone item at 0.14 and on the top of a dish's stack. In the box's tree the Marinated card carries a small plus pip (better) beside its nightly fee; the Prepared card shows its prep tool crossed out (the work is done). | Shape and a warm glaze, not a new colour, so it reads at 20 px without changing the silhouette. Screenshot: `REGULARS_DEMO=tree_food_box`, at about 4 s. |
| Hired helpers (PRD 10.6) | A townsperson in their own look with a white work apron wrapped round the barrel, a coral waist tie and a small bib, so they read as staff from any side at 60 px. A cream speech balloon with three dots when two chat; a coral mug when alone on a break. At night they collect their things at a desk: a small bag (a box in their own outfit colour) in the hand, kept until they have walked out. | No sheet draws staff; the apron is ours. |

**Not yet done:** Blender kit, co-op chefs 3 and 4 (trim colours exist in
`Peg.PLAYER_TRIM`), sheet 9's future dishes (steak, eggs, pasta), title screen, colour-blind
support.

## Rules so far

| Topic | Rule | Status | From |
| --- | --- | --- | --- |
| Edges | Every 90-degree corner has a thick, visible bevel that catches a soft highlight. | locked | Sheet 1 |
| Shadows | Soft and diffused, close to ambient occlusion. No hard, high-contrast cast shadows. | locked | Sheet 1 |
| Lighting feel | A well-lit miniature set in a cosy room. | locked | Sheet 1 |
| Cutaway walls | Thick solid blocks. Exposed cross-section in dark trim brown `#3a2c22`. | locked | Sheet 1 |
| Diorama edge | A clean, thick floating slab. Pavement ends abruptly at the block edge. No fade. | locked | Sheet 1 |
| Camera | 37 degrees down, rotated 45 degrees, orthographic. | locked | Brief, confirmed in sheet 1 |
| Materials | Painted wood and soft vinyl. Matte with a gentle sheen; faint wood grain on floors only. | observed | Sheet 1 |
| Character body | One shared base: huge sphere head, short barrel body, no neck, no legs. Sheet 2 replaces the legged bodies seen in sheet 1. | locked | Sheet 2 |
| Movement | Characters glide and bob. No walk cycle. | locked | Sheet 2 |
| Arms | Floating mitten hands, not attached arms. Hands can carry an accent colour. | locked | Sheet 2 |
| Head | Sits in a shallow dip between rounded shoulders. Always the largest shape. | locked | Sheet 2 |
| Carrying | Items are held forward of the body and tilted up 20 to 30 degrees so the top faces the camera. | locked | Sheet 2 |
| Proportions | Head is a little under half the total height and wider than the body. | observed | Sheet 2 |
| Faces | Dot eyes, tiny nose dot, small mouth, round blush cheeks that never go away. Brows appear only for negative moods. | observed | Sheets 1, 2, 3 |
| Mood colour | One colour per feeling: red for anger (deeper as patience runs out), green for disgust by stage, rosy glow for delight. Both anger and disgust split the head: red from the forehead, green from the chin, soft line. | observed | Sheet 3 |
| Small-size faces | At game size the nose is dropped and lines are thicker; eyes, brows and mouth only. | observed | Sheet 3 |
| Guest outfits | Cool, muted colours only: blues, teals, purples, browns, creams, charcoal. Never coral, green, yellow or red on guests. | locked | Sheet 4 |
| Player chef | Only playable chefs wear the tall puffy toque (about 25% taller silhouette) and a bright white jacket and hat, so the player is always the lightest, tallest thing in a crowd. | locked | Sheet 5 |
| Co-op colours | Four players differ by trim only (toque band, neck scarf, jacket trim, buttons): P1 coral, P2 teal, P3 yellow, P4 green. Jackets stay white. | locked | Sheet 5 |
| Hired staff | Hires keep their own townsperson look and wear a white work apron with a coral tie (PRD 10.6). Sheet 5's teal-and-brown role uniforms are not used; see "Staff" under "As built". | as built | Sheet 5 (departed) |
| Posing | Emotion and action are carried by tilting the whole body (lean 20-25 degrees into a run, slump when bored, pitch back in disgust), squash and stretch, and floating hands. | locked | Sheet 6 |
| State tells | Negative states pair motion with a cue: steam or flame for panic, hand-blur arcs for tapping, head colour (red anger and storming out, green disgust, a split head for both). | locked | Sheet 6 |
| Social | Friends at a table turn heads inward and wave with their outer hands. | locked | Sheet 6 |
| Finish | Mostly matte. Roughness 0.85-0.95 for walls, fabric, skin, plastic; 0.55-0.65 for wood and metal; 0.35-0.45 for tile and food. No mirror chrome. | locked | Sheet 7 |
| Gradients | Flat colour fills only. Allowed: a 10-15% darkening on the bottom 15 cm of walls, cabinets and character bases, and the mood colours on heads (including the red/green split). | locked | Sheet 7 |
| Shadow colour | Warm plum-brown `#5a423a`, never black or cool grey. Darkens at most 35-45%, soft wide edges. | locked | Sheet 7 |
| Bevel | Every structural edge and prop corner gets a uniform 3 cm bevel. | locked | Sheet 7 |
| Stations | Each station owns a distinct top-plane silhouette. Fridge 1.7 m tall; stove, sink, counters and the pass all share a 0.9 m surface height so carried items sit flush. | locked | Sheet 8 |
| Station states | Fridge shut/open (red meat inside); sink empty / dirty plates leaning and dirty cups standing upright / full of suds (raised bubbles, cups still above them); stove off, cooking (orange ring, white steam, pan), burning (toy flames, dark smoke); plate stack at 4/2/0 with a coral mat showing at 0; bin empty/overflowing with crumpled paper. | locked | Sheet 8 |
| The pass | Five squares in coral with 1 m slot dividers on top. | locked | Sheet 8 |
| Patty stages | Raw: plump pastel-pink puck. Nearly there: tan with a golden seared ring. Perfect: rich mahogany, sear marks, a steam puff. Dry: thinner, flatter, pale and chalky. Burnt: jagged charcoal "hockey puck" with grey smoke. Failure stays funny, not grim. | locked | Sheet 9 |
| Plates | Plated burger shows colour bands (bun, green lettuce, yellow cheese, patty); half-eaten has a crescent bite; dirty plate is flat with a brown sauce swirl and triangle crumbs. | locked | Sheet 9 |
| Doneness dial | Replaces the horizontal bar with a chunky radial ring gauge: cream warm-up arc, green sweet-spot with a star at Perfect, shrinking through yellow into red. A thick white needle sweeps clockwise. | locked | Sheet 9 |
| Future dishes | Steak and fries, pan salmon, eggs and bacon, tomato pasta all share the same chunky beveled toy style and read at 20 px. | locked | Sheet 9 |
| Lighting | No hanging lamps. Use wall sconces on the two back walls (primary), low mushroom table lamps (0.24 m tall), and narrow corner floor lamps in non-walkable corners (accent). | locked | Sheet 10 |
| Seating | Chair and booth backs stop at 0.62 m (seat 0.20 m) so a seated guest's whole head stays visible from the camera. | locked | Sheet 10 |
| Dining props | Round two-seat table, four-seat table, booth, woven rug (0.015 m thick), potted ferns S/M/L, coat stand, menu A-frame board, wall art. | locked | Sheet 10 |
| Cutaway | Any wall facing the camera drops to a 0.55 m knee-height cutaway capped with dark trim brown. No transparency. | locked | Sheet 11 |
| Wall kit | Full walls 2.4 m, low partitions 1.0 m, 0.24 m thick, centred on 1 m grid edges, 3 cm bevels, symmetrical ends so pieces chain and rotate freely. Pieces: plain, window, door, corner, low partition, kitchen-dining doorway. | locked | Sheet 11 |
| Finishes | Kitchen floors: teal and cream checker, cream mosaic tile, coral and cream tile. Dining floors: warm oak planks, light beech parquet, dark walnut planks. Walls: off-white plaster, teal wainscoting, coral stripe wallpaper. | locked | Sheet 11 |
| Doorway | 1 m wide with a flat 0.01 m wooden threshold that hides the seam between any kitchen and any dining floor. | locked | Sheet 11 |
| Exterior | The restaurant stands alone on a plot, no tall neighbours. Boundaries are low hedges and a 0.55 m wooden fence. Both pavement and a two-lane road end cleanly at the slab edge. | locked | Sheet 12 |
| Shopfront | Striped coral and cream awning, hanging wooden burger sign, coral-trimmed door, twin front windows, 0.55 m wooden planters. Awning and upper frames show in title and photo views; in play the front wall drops to the cutaway. | locked | Sheet 12 |
| Street furniture | Lamp post, bench, bin, bike and tree sit on the outer road-side curb only, never over the five-guest queue line. | locked | Sheet 12 |
| Effects | Camera-facing toy billboards: flat cut-out cards, four-frame sequences, crisp edges, no soft alpha feathering. | locked | Sheet 13 |
| Heat ladder | Steam is off-white, cooking smoke warm grey-cream, burning smoke charcoal with red sparks, so a pan and a fire read differently at a glance. Sizzle spatter is yellow droplets. | locked | Sheet 13 |
| Rewards | Perfect: gold and white four-point stars. Payment: a chunky gold coin that pops before banking into the HUD. Washing: translucent teal and white bubbles. | locked | Sheet 13 |
| Thought bubbles | Two small lead-in dots into a thick-rimmed cream cloud holding one bold icon: burger (wants food), dark dots and Zzz (bored), green odour cloud (saw something gross), coral heart (loved it). | locked | Sheet 13 |
| Mood effects | Disgust is rising green wisps growing into a green puff; walkout anger is a red vein-pop symbol with small puffs. | locked | Sheet 13 |
| Interface | Diegetic paper and wood: cream paper (`#fff6e6` / `#f4ead8`) on 3 cm-bevelled warm wood or dark trim, plum-brown drop shadows, dark brown ink for all text. Coral, green, yellow and red are kept for live status stamps and icons. | locked | Sheet 14 |
| Service HUD | Top-left: wooden "DAY n" plaque with a circular sun-sweep dial, plus a cream price-tag with a coin for money. Top-right: a punch-card with three slots, each walkout stamped with a red angry face. The station prompt is a keycap tile and paper label over the station the chef faces ("[E] COOK"). | locked | Sheet 14 |
| Cards | End of day: a torn diner receipt on a wooden clipboard (meals, sales, tips, walkouts, total earned) with a pinned town-gossip note. Game over: a folded coral-trimmed menu card (days survived, total earned, best run). | locked | Sheet 14 |
| Icons | Eight wooden-enamel icons with a dark brown rim and a 3 cm bevel, readable at 24 px: money (coin), tip (notes and coin), walkout (red angry token), patience (hourglass), disgust (green cloud), joy (heart), food quality (star), day (sun card). | locked | Sheet 14 |
| Logo | Peg-doll letters, bottom-left version (see Decisions). Chunky bevelled toy look, dark brown borders, coral, yellow and teal accents; must read at 64 px. | decided | Sheet 15 |
| Themes | A theme is a re-skin of the same kit: gameplay grid, station shapes, heights and bevels stay identical; walls, windows, floors, wall art and the slab edge swap. First proof: seaside pier shack. | locked | Sheet 16 |
| Guest hooks | Each regular has one top-down read: a hat, a hair shape or a bold shirt. | locked | Sheet 4 |
| Kit | 5 skin tones, 8 hair shapes, 6 hats, 2 face extras, 10 outfit colours, 4 outfit patterns. | locked | Sheet 4 |
| Assembly | Hair and hats share one scalp socket on the head. Outfits are material swaps or thin trim on the standard body. | locked | Sheet 4 |
| Hair | A solid sculpted cap in one colour, wrapping the head like a hood with the face left bare. | observed | Sheets 1, 2 |

---

## Sheet 1: style frames

**Delivered.** Two frames of the same scene, lighting only differs.

| File | Variant |
| --- | --- |
| `docs/art/01_style_frame_midday.jpg` | A: midday, bright and neutral |
| `docs/art/01_style_frame_evening.jpg` | B: evening, low sun and warm lamps |

### Artist's comments (verbatim)

> Here are the initial style frames for Sheet 1! I've established the core look with the
> 37°/45° isometric camera, chunked-out character proportions, and the "painted wood/soft
> vinyl" diorama aesthetic.

> - **How rounded are edges?** Every sharp 90-degree corner (on counters, tables, and
>   walls) has a thick, visible bevel. This does two things: it sells the "chunky, safe
>   wooden toy" feel, and it catches soft specular highlights to help distinct shapes pop
>   at that tiny 20px–60px scale.
> - **How strong are shadows?** They are soft, diffused, and act mostly like ambient
>   occlusion. Harsh, high-contrast cast shadows create noise and ruin readability on small
>   screens. We want the lighting to feel like a well-lit miniature set in a cozy room.
> - **What do cutaway walls look like?** They are rendered as thick, solid blocks. I used
>   the dark trim brown (`#3a2c22`) for the exposed "cross-section" of the walls. This
>   creates a bold, dark frame around the playable area that visually contains the diorama
>   without distracting from the bright interior floors.
> - **How does the diorama end?** It's a clean, thick floating slab. Fading the street out
>   feels too ethereal and breaks the physical "toy" illusion. By ending the pavement
>   abruptly at the block's edge, it feels exactly like a modular toy set you could pick up
>   and put on a table.

### What the frames show

Colours below are described by eye, not sampled.

**Scene**
- The restaurant sits on a thick slab with a wooden edge, floating on a plain backdrop.
  A strip of grey paving slabs runs along the front.
- Far walls are full height, cream, about a third of a grid square thick, with rounded tops.
- The front wall is cut to knee height: coral face, cream cap. A coral door frame stands
  full height in it.
- Window openings have thick coral frames. A deep teal skirting band runs along the base
  of the dining room walls.

**Kitchen**
- Deep teal cabinets above and below, darker than the game's current teal, each door with
  a small brass handle.
- Warm tan worktops. A steel-grey range with a hood above it and a frying pan on the hob.
- Teal and cream checker floor.
- The serving counter is deep teal with a tan top, not coral. A cash register sits on it.

**Dining room**
- Warm wood plank floor with a faint grain.
- Square tan tables on a single teal pedestal. Coral chairs with wooden legs and a back.
- Table clutter: plates, a ketchup bottle, crumpled napkins, cutlery.

**Characters**
- About three heads tall. The head is the largest shape.
- Short arms ending in mitten hands; short legs and brown shoes. Seated guests bend at the knee.
- Faces: dot eyes, brows, blush cheeks, a small mouth. One guest is plainly cross, read
  from the brows alone.
- Clothes are a plain jumper and trousers in muted coral, sage green or navy.
- The chef is all white with a tall puffed hat.

**Food**
- The burger is a tall stack (bun, patty, cheese, lettuce) on a white plate, larger
  relative to a character than in the game now.
- The patty cooks in a frying pan with wisps of steam.

**Lighting**
- Midday: neutral, even light, pale grey-beige backdrop, soft contact shadows.
- Evening: low orange light from the right, long soft shadows, dusky mauve backdrop.
  Warm practical lights inside: a glow under the kitchen wall cabinets and a candle on a table.

### Differences from the brief and the current game

| Topic | Brief or game | Style frame | Effect on the game |
| --- | --- | --- | --- |
| Character body | Peg: cylinder, floating hands, no legs | Arms, legs, shoes, hair | Needs modelled and animated characters, not primitives |
| Tables | Round, two seats facing across | Square, pedestal base | Small model change |
| Serving counter | Coral | Deep teal with tan top | Colour change; coral moves to walls, chairs and frames |
| Kitchen | Counters only | Wall cabinets and a range hood | New props; check they do not hide the stove timer |
| Cooking | Patty sits on the burner | Patty in a frying pan | New prop and carry item |
| Front wall | Low cream wall | Low coral wall with cream cap, tall door frame | Model change |
| Windows | Blue panes on a coral band | Open cut-outs with coral frames | Model change |
| Guests in frame | Six, including one walking in and one impatient | Six, matches | None |
| Interface elements | Patience bars, order icons, name labels | None shown | Still to be designed (sheets 3 and 14) |


---

## Sheet 2: character base

**Delivered.** One turnaround of the shared body: front, side, back, and a view from the
game camera, with a height ruler down the left side.

| File | Content |
| --- | --- |
| `docs/art/02_character_turnaround.webp` | Front, side, back and 37-degree view |

### Artist's comments (verbatim)

> Here is Sheet 2, establishing our universal character base!
> To make sure these characters read perfectly at 60 pixels tall and fit our toy-box
> world, here is how I answered the design constraints for this rig:

> - **The Leg Decision:** I went with no legs (glide and bob). The cylinder body simply
>   rounds off at the bottom into a smooth base. Adding stubby feet or a skirt introduced
>   unnecessary noise to the silhouette. A bobbing animation loop will sell the movement
>   perfectly while keeping the geometry cheap and the read crystal clear.
> - **How do arms work?** Floating mitten hands. Trying to attach short sleeves or thin
>   arms created awkward negative space and got muddy at a small scale. Floating hands are
>   an established trope in cozy games, and they allow us to pop the bright accent colors
>   (like the coral) away from the body for distinct actions without clipping issues.
> - **How does the head join the body?** No neck. The massive sphere head nestles directly
>   into a shallow depression between the rounded shoulders. This emphasizes the
>   "bobblehead/wooden peg" toy look and ensures the head (which carries the vital mood
>   expressions) remains the absolute largest, most readable shape from the top-down camera.
> - **How is an item held?** The floating hands position the item (like a burger or dirty
>   plate) extended slightly forward and tilted upward. Because our camera points down at
>   37 degrees, if characters held plates perfectly flat against their chests, the camera
>   would just see the rim of the plate intersecting the belly. Tilting the item upwards by
>   about 20-30 degrees ensures the flat top of the plate squarely faces the player.

### What the sheet shows

Described by eye; the ruler has tick marks but no numbers.

**Proportions**
- The head is a near-perfect sphere, a little under half the total height, and wider
  than the body.
- The body is a short barrel with rounded shoulders, slightly wider at the hips.
- Under the body is a short, narrower wooden peg that the figure stands on.

**Head and face**
- Bare wood-toned face with visible grain. Two small dark dot eyes set wide apart, a tiny
  nose dot, a short smile, and round coral blush cheeks.
- A blue cap covers the top, back and sides of the head like a hood, leaving an oval
  face opening. From behind the head is a plain blue ball.
- Features sit in the lower half of the face.

**Body and clothes**
- Coral waistcoat with a blue centre panel, one button, a blue hem band with a yellow
  stripe, and a pale dotted pattern on the chest.
- Yellow cap sleeves at the shoulders.
- Cream mitten hands with a separate thumb, hanging at hip height just clear of the body.

**From the game camera**
- The head covers the shoulders and most of the chest. What reads is the cap colour, the
  face, the hands, and a band of body colour below.

### Differences from the brief, sheet 1 and the current game

| Topic | Before | Sheet 2 | Effect on the game |
| --- | --- | --- | --- |
| Legs | Sheet 1 guests had legs and shoes | No legs | Sheet 1 characters are superseded. Close to what the game does now. |
| Arms | Sheet 1 guests had arms | Floating mitten hands | Matches the game's floating hands; needs mitten shapes. |
| Body shape | Game: plain cylinder with a dome top | Barrel with shoulders on a short peg | New character model. |
| Head | Game: sphere a bit wider than the body | Much larger sphere with a hood-like cap | New model; hair and hats become cap variants. |
| Face | Game: two dot eyes | Eyes, nose, mouth, blush | Face needs a texture or decal, not just spheres. |
| Carrying | Game: item held flat in front | Tilted up 20 to 30 degrees | Small change to the held-item transform. |
| Rendering | Brief: no outlines, flat colour | Drawn with dark outlines and painted grain | Drawn style only; the game keeps flat colour, no outlines. |


---

## Sheet 3: faces and expressions

**Delivered.** One sheet of heads, each drawn large ("concept view") and again small
("60px game size view"), with a column of the smallest versions down each side.

| File | Content |
| --- | --- |
| `docs/art/03_faces_expressions.jpg` | Eight faces, large and small |

### Artist's comments

None supplied with this sheet.

### What the sheet shows

Eight faces can be made out. The printed labels are unreliable (see below), so the names
here are by what each face looks like.

| Expression | Eyes | Brows | Mouth | Head colour |
| --- | --- | --- | --- | --- |
| Neutral | Round dots | None | Small "w" | Plain |
| Content | Closed upward arcs | None | Gentle smile | Plain |
| Delighted | Dots with a white sparkle | Short raised dashes | Open smile with tongue | Plain, pinker cheeks |
| Impatient | Half-lidded dots | Flat lines pressed on the eyes | Straight line | Plain |
| About to snap | Dots | Steep angled wedges | Wavy line | Red flush, deepening as patience runs out |
| Disgusted | Squeezed shut, "> <" | Angled | Wavy line | Green, by stage; split with red from the chin when also angry |
| Angry | Narrowed | Heavy angled wedges | Downturned arc | Red; split with green from the chin when also disgusted |
| Chewing | One open, one winking | One raised | Puffed cheek to one side, with motion ticks | Plain |

**Shared traits**
- The head is a wood-toned ball with faint horizontal grain.
- Coral blush cheeks stay on every face.
- All features are the same dark brown as the outline.
- Features sit in the lower half of the head, as the brief asked for a camera looking down.
- The small versions keep eyes, brows and mouth, drop the nose, and thicken the lines.

### Differences from the brief and the current game

| Topic | Brief or game | Sheet 3 | Effect on the game |
| --- | --- | --- | --- |
| Count | Eight named expressions | Eight faces, matching the list | None |
| Game size | Each must read at 20 px across | Small versions are shown, but not at a stated pixel size | Needs checking in engine |
| Mood read | Game: floating patience bar | Face plus head colour | Bar could be dropped or kept as a backup once faces are in |
| Face build | Game: two sphere eyes | Drawn features that swap per mood | Needs face textures (an atlas of eight) on the head |
| Head colour | Game: fixed skin tone | Red for anger, green for disgust, rosy for delight; split when both | A tint parameter on the head material |


---

## Sheet 4: townsfolk

**Delivered.** Two images: the modular kit (4B) and a line-up of twelve named regulars (4A).

| File | Content |
| --- | --- |
| `docs/art/04a_townsfolk_lineup.jpg` | Twelve regulars in two rows |
| `docs/art/04b_townsfolk_kit.jpg` | Skin tones, hair, hats, face extras, outfit colours and patterns |

### Artist's comments (verbatim)

> Here is Sheet 4, broken into the 12-Regulars Line-Up and the Modular Kit they are built
> from. Every character uses the universal legless cylinder rig and high-set facial layout
> from Sheets 2 and 3, with strong top-down silhouette hooks so players can spot regulars
> at a glance.

> - **Top-Down Silhouette Hooks:** Because the camera looks down at 37°, each regular
>   relies on an unmistakable crown or shoulder read—like Hattie's wide sun hat, Ingrid's
>   tall blonde updo, Otis's glossy bald head and white beard, or Leopold's black bowler.
>   Remaining roster names like Felix and Nell slot straight into this kit (e.g., Felix
>   with the wavy crop, glasses, and charcoal stripe; Nell with twin buns and a cream
>   collared top).
> - **UI-Safe Outfit Palette:** The 10 base clothing swatches stick strictly to cool
>   blues, deep teals, purples, browns, creams, and charcoals. Keeping coral (`#e56b5d`),
>   green (`#5fd38d`), yellow (`#ffd34e`), and red (`#ff6b5e`) completely off guest shirts
>   guarantees that floating UI markers, plates, and mood flushes never get lost against
>   a crowd.
> - **Blender Assembly Rules:** All 8 hair shapes and 6 hats share a single spherical
>   scalp socket on the 0.55 m head, while the 4 outfit patterns (`STRIPE`, `APRON`,
>   `COLLAR`, `DUNGAREES`) map cleanly onto the standard 0.4 m x 0.6 m body cylinder via
>   simple material/UV swaps or thin extruded trim meshes.

### What the sheets show

**Kit (4B)**
- **Skin tones (5):** pale, light peach, golden tan, medium brown, deep brown. Each has
  its own face-marker set (eyes, brows, blush, mouth) tuned to read on that tone.
- **Hair (8):** bald, short side-swept, black bob with fringe, low bun, tight curls,
  twin buns, high top-knot bun, wavy crop.
- **Hats (6):** flat cap, blue beanie, wide sun hat, black bowler, bobble hat, purple beret.
- **Face extras (2):** round glasses, full beard.
- **Outfit colours (10):** navy, royal blue, periwinkle, deep teal, slate, lilac, plum,
  brown, cream, charcoal.
- **Outfit patterns (4):** stripe jumper, apron over a top, collared top, dungarees.

**Line-up (4A)**
- Mabel: grey bun, lilac collared top, wrinkles.
- Otis: bald, white beard and moustache, dungarees.
- Priya: twin buns, deep skin, teal top with a cream band.
- Gus: flat cap, navy apron.
- Ingrid: tall blonde bun, striped periwinkle jumper.
- Tobias: wavy brown hair, round glasses, brown shirt.
- Wren: blue beanie, striped top.
- Hattie: wide sun hat, grey curls, plum dress.
- Leopold: black bowler, grey hair, round glasses, charcoal coat.
- Suki: black bob, blue dungarees.
- Barnaby: beanie, full beard, slate jumper.
- Odette: purple beret, curls, purple apron.
- Felix and Nell are named in the comment only; the line-up has twelve and these two
  were not drawn.

### Differences from the brief, earlier sheets and the game

| Topic | Before | Sheet 4 | Effect on the game |
| --- | --- | --- | --- |
| Legs | Sheet 2: none | Line-up shows legs, feet and arms | Conflicts with sheet 2; sheet 2 wins (see Resolved conflicts) |
| Hands | Sheet 2: floating mittens | Mittens, but attached at the sides | Minor; follow sheet 2 |
| Skin tones | Game: four | Five | Add a fifth |
| Outfit colours | Game: seven shirt colours incl. coral, green | Ten cool colours, no coral, green, yellow or red | Replace the shirt palette |
| Hats and hair | Game: none | Six hats, eight hair shapes | New modular parts |
| Extras | Game: none | Glasses, beard | New parts |
| Names | Game roster: 14 names | Twelve drawn, Felix and Nell described | Draw the remaining two later |
| Eyes | Sheet 3 faces | Brows and mouth vary more here; faces are more detailed | Faces here are a variety study, not the final face set |


---

## Sheet 5: chef and staff

**Delivered.** One sheet: the player's chef and hired staff on the top row, four co-op chef
colour variants on the bottom row.

| File | Content |
| --- | --- |
| `docs/art/05_chef_and_staff.jpg` | Chef, server, co-op chef, two dishwashers, host, and the four player colours |

### Artist's comments (verbatim)

> Here is Sheet 5, establishing the player's Chef, the three unlockable Staff Roles built
> on the universal peg-doll rig, and the 4-Player Co-op Chef Variants.

> **What Makes the Player Instantly Findable in a Crowded Room**
> - **Exclusive Vertical Silhouette (The Tall Toque):** Guests and hired staff keep low,
>   rounded crown profiles—bald heads, buns, flat caps, or bowlers. Only playable chefs wear
>   the tall, puffy toque, extending their silhouette height by roughly 25% so they poke
>   cleanly above crowded tables from the 37° top-down camera.
> - **Maximum Luminance Contrast (Pure White):** Townspeople wear muted mid-tone blues,
>   purples, browns, and charcoals against warm wood (`#d9a066`) and teal-checker floors.
>   The chef's crisp, bright white jacket and hat act as the single highest-value light
>   block moving through the scene, preventing the player from ever blending into a cluster
>   of seated diners.
> - **Reserved High-Chroma Co-op Trim:** Because coral (`#e56b5d`), yellow (`#ffd34e`),
>   and green (`#5fd38d`) were strictly excluded from regular guest outfits, assigning those
>   saturated hues (plus bright teal) to the chef's toque band, neck scarf, and
>   double-breasted trim lets up to four co-op players track themselves at 60 pixels tall
>   without muddy full-body recolors.
> - **Architectural Palette for Hired Staff:** The Server, Dishwasher, and Host use the
>   restaurant's deep teal (`#3f7f86`) and dark trim brown (`#3a2c22`) with flat-topped
>   silhouettes and role-specific props (serving tray, yellow wash mittens, menu board).
>   Visually tying hired staff to the kitchen's cabinet palette lets the eye read them as
>   steady background helpers while the bright white chefs command immediate foreground
>   focus.

### What the sheet shows

**Top row**
- **Chef:** tall puffed toque, orange-brown face, white double-breasted jacket with round
  buttons, red-coral neckerchief, white trousers.
- **Server:** deep teal waistcoat over a white shirt, bow tie, dark trousers, a round tray
  held out to the side.
- **Co-op chef:** the same body as the chef with dark hair, teal waistcoat and a tray
  (reads as a server, not a chef).
- **Dishwasher (two versions):** headband on one, dark curls on the other. Teal apron
  with a chest pocket, yellow rubber mittens.
- **Host:** brown suit, white shirt, name badge, a menu board under one arm.

**Bottom row: player colours**
- Four distinct colour sets, all on the same white chef: coral, teal, yellow, green.
- Each colours the toque band, neckerchief, jacket hem and cuffs, and button dots.
- Two of the six slots repeat (teal and yellow appear twice).

### Differences from the brief and the current game

| Topic | Before | Sheet 5 | Effect on the game |
| --- | --- | --- | --- |
| Chef hat | Game: small dome hat | Tall puffed toque, 25% taller | New hat model, new silhouette |
| Chef body | Game: white peg | Double-breasted jacket, scarf, trousers and shoes | New outfit; shoes and legs conflict with sheet 2 |
| Co-op colours | Brief: four colour variants | Coral, teal, yellow, green on trim | Four materials for trim |
| Staff roles | Brief: server, dishwasher, host | Same three, one with two designs | Not used: hires are townspeople in an apron, any mix of duties (PRD 10) |
| Server tray | Not in game | Held out to one side | Fits the sheet 2 "tilted item" rule |


---

## Sheet 6: key poses

**Delivered.** Two sheets: chef poses (6A) and guest poses (6B). Inspiration for the
animation list; legs and shoes drawn here are ignored in favour of the legless rig.

| File | Content |
| --- | --- |
| `docs/art/06a_chef_key_poses.jpg` | Idle, running, carrying plate, carrying patty, putting down, flipping meat, washing up, panicking |
| `docs/art/06b_guest_key_poses.jpg` | Walking, queueing, bored in queue, sitting down, tapping impatiently, served, paying, eating, storming out, recoiling in disgust, friends noticing |

### Artist's comments (verbatim)

> Here is Sheet 6, split into Chef Key Poses and Guest Key Poses & Social Interaction so
> all twenty animation states read clearly from the 37° top-down camera.

> **Animation Readability & Rig Notes (60px Scale)**
> - **Exaggerated Torso Pitch & Squash-and-Stretch:** Because the characters have no legs
>   or elbows, locomotion and emotion rely on tilting the entire 0.4 m × 0.6 m body
>   cylinder. Running and Storming Out lean 20°–25° forward on the movement vector, Bored
>   in Queue compresses vertically with a slumped head tilt, and Recoiling in Disgust
>   pitches sharply backward away from the table.
> - **Upward-Tilted Carry & Action Silhouettes:** In Carrying Plate, Carrying Patty, and
>   Putting Down, the floating mittens push props forward and tilt them 25°–30° toward the
>   camera so the circular plate or patty silhouette never clips into the white chef
>   jacket.
> - **High-Contrast State Tells:** Urgent or negative states pair silhouette motion with
>   instant visual cues—white steam/flame puffs for Panicking, rapid hand-blur arcs for
>   Tapping Impatiently, and full-head color shifts (red for Storming Out, sickly green for
>   Recoiling in Disgust).
> - **Two-Character Social Framing:** For Friends Noticing, both seated regulars rotate
>   their heads 45° inward across the corner of the table and raise their outer mittens
>   into a synchronized wave, creating a symmetrical double-wave silhouette that stands out
>   immediately in a busy dining room.

### Ideas worth taking

- **Chef:** panicking has both hands up and wide eyes, with flames on the pan; flipping
  meat tosses the patty out of a frying pan; washing up shows suds and flying bubbles;
  carrying a patty holds a spatula out with the patty on it, tilted to the camera.
- **Guests:** served is a small tap or hop on the table; paying places a coin on the table;
  eating holds the burger up with one hand and a plate in the other, cheeks full;
  storming out has puffs of steam at the feet and a fully red head; disgust is a green head
  with hands pulled in toward the face.
- **Seating:** seated guests sit on a chair with the table between them and the camera, a
  clear way to show who is sitting where.
- **Social:** friends noticing is a mirrored double wave across the table corner.

---

## Sheet 7: colour and material key

**Delivered.** The final palette as swatches, eight material balls, and a bevel reference cube.

| File | Content |
| --- | --- |
| `docs/art/07_colour_material_key.jpg` | Palette, material balls, 3 cm bevel cube |

### Artist's comments (verbatim)

> **Shader & Surface Rules (Blender / Engine Spec)**
> - **Matte vs. Glossy:** The world is predominantly matte to satin-matte so the 37°
>   top-down camera never suffers from harsh specular glare.
>   - Fully Matte (`Roughness 0.85–0.95`, zero specular): Wall, Fabric, Skin, and Plastic
>     (painted wood and soft vinyl toy finish).
>   - Satin-Matte (`Roughness 0.55–0.65`, broad soft roll-off): Wood (lacquered beech/oak
>     furniture) and Metal Appliance (brushed satin steel/enamel—never mirror chrome).
>   - Controlled Semi-Gloss (`Roughness 0.35–0.45`, small soft highlight): Tile and Food
>     (glazed burger buns and sizzling patties), giving interactive kitchen floors and tiny
>     20px food props a crisp top highlight that reads at a glance.
> - **Gradients:** Flat solid color fills only—no procedural noise, painted wood grain, or
>   multi-tone surface gradients on base meshes. The only two permitted gradients are:
>   1. A subtle 10–15% vertical ambient-occlusion darkening at the bottom 15 cm of walls,
>      cabinets, and character bases to anchor them to the floor.
>   2. Dynamic radial mood flushes on character heads (blending base skin into `#ff6b5e`
>      red for anger or sickly green for disgust).
> - **Shadow Depth & Colour:** Shadows are never pure black or cool grey. They use a warm
>   plum-brown tint (`#5a423a`) and are capped at a 35%–45% maximum value drop with soft,
>   wide penumbras. Keeping shadow contrast shallow prevents dark corners from swallowing
>   tiny plates, coins, or patties on the 1 m grid.
> - **Edge Rounding Rule:** Every structural edge and prop corner receives a uniform `3 cm`
>   (`0.03 m`) single-segment bevel. Standardizing on a `0.03 m` bevel in Blender
>   eliminates razor-sharp 90° edges that alias at 1440 × 900, keeps polygon budgets low,
>   and catches a consistent, toy-safe rim highlight across every asset.

### Palette

The sheet shows swatches but no hex codes, so these values were sampled from the image
(a small average around each swatch centre). They are a touch lighter and more saturated
than the brief's placeholder values, which is likely the image's rendering; round to the
brief's value where the two are close.

| Role | Sampled | Brief placeholder |
| --- | --- | --- |
| Backdrop | `#f5dfb8` | `#f0dfc4` |
| Walls | `#f3ebe0` | `#fff6e6` |
| Kitchen tile, teal | `#99c3b5` | `#8fc7c3` |
| Kitchen tile, cream | `#f2ead4` | `#f4ead8` |
| Dining wood | `#dc9d4e` | `#d9a066` |
| Accent (coral) | `#f67a60` | `#e56b5d` |
| Cabinets | `#30676c` | `#3f7f86` |
| Good | `#96cfac` | `#5fd38d` |
| Warning | `#ffd452` | `#ffd34e` |
| Danger | `#e83d36` | `#ff6b5e` |
| Dark trim | `#473123` | `#3a2c22` |
| Chef white | `#fefefe` | none |

### Material balls

Wall (matte off-white), wood (warm with faint rings), tile (teal and cream checker, glossy
top highlight), metal (light grey with a soft highlight), plastic (coral), fabric (deep
teal with a fine weave), food (glossy bun), skin (peach).

---

## Sheet 8: kitchen props

**Delivered.** Two sheets: appliances and sink (8A) and counters, plate stacks, bin and serving pass (8B).

| File | Content |
| --- | --- |
| `docs/art/08a_kitchen_appliances_sink.jpg` | Fridge shut and open, sink empty and full of suds, stove off, cooking and burning |
| `docs/art/08b_kitchen_counters_pass.jpg` | Plain counter, plate stack at 4, 2 and 0, bin empty and overflowing, five-square serving counter |

### Artist's comments (verbatim)

> **Top-Down Readability & Blender Spec Notes**
> - **Top-Surface Station Identity:** Because the 37° camera primarily reveals top faces,
>   each station owns a unique top-plane silhouette and material contrast:
>   - **Fridge (`1.7 m` tall):** Nearly double counter height with a clean off-white
>     (`#fff6e6`) cap that stands out immediately against the teal-and-cream checker floor.
>     Opening the door swings out a bold white slab and exposes saturated red meat blocks
>     inside.
>   - **Stove (`0.9 m` tall):** Brushed satin-steel top with four high-contrast dark
>     circular burners—unmistakable beside smooth wooden prep counters. State changes use
>     layered vertical cues: glowing orange ring + white steam puffs for Cooking, and tall
>     red-orange toy flames + dark smoke puffs for Burning.
>   - **Sink (`0.9 m` tall):** Deep recessed steel basin with a curved top-mounted faucet.
>     When Full of Suds, raised white-and-sky-blue bubble spheres fill the basin above the
>     rim so dirty-dish readiness reads from across the room.
> - **Uniform `0.9 m` Counter Standard & Stacking:** Plain Counter, Plate Stack, and the
>   5-square Serving Counter ("The Pass") share an exact `0.9 m` surface elevation and
>   `3 cm` edge bevels so carried items snap cleanly onto any counter top without vertical
>   offsets. Even at 0 Plates, a recessed coral circular mat marks the plate-stack station
>   so players never mistake it for a plain prep counter.
> - **The Pass & Waste Readability:** Painting the 5-square Serving Counter in the
>   signature coral accent (`#e56b5d`) with 1-meter top slot dividers visually anchors the
>   kitchen-to-dining handoff zone, while the Bin pairs a dark-trim open void (Empty)
>   against an unmistakable heap of white crumpled paper balls (Overflowing).

### What the sheets show

- **Counter:** deep teal body with two cabinet doors and brass handles, tan top with a
  bevelled edge.
- **Plate stack:** the same counter with a stack of cream plates on top, shorter as it
  empties.
- **Fridge:** a rounded retro cream fridge with two doors and grey handles; open, it shows
  shelves of red patties, bottles and a crisper drawer.
- **Stove:** teal body with a grey top, four dark burners, three knobs and an oven door.
  Cooking shows a glowing ring and a pan with a patty; burning shows flames and smoke.
- **Sink:** counter body with a steel basin and curved tap, filling with bubbles.
- **Bin:** a square brown bin with a grey rim, empty or heaped with paper and scraps.
- **Pass:** a long coral block with a tan top divided into slots, and a teal base strip.

### Ideas worth taking

- Frying pan on the burner as the cooking vessel, with the patty visible in it.
- Cream retro fridge with rounded corners as the tall landmark in the kitchen.
- Bubbles rising above the sink rim as a readable "dirty dishes waiting" cue.
- The coral mat under an empty plate stack so the station stays recognisable.

---

## Sheet 9: food and carried items

**Delivered.** Two sheets: patties, plates and the doneness dial (9A), and future dishes with their raw ingredients (9B).

| File | Content |
| --- | --- |
| `docs/art/09a_patties_plates_dial.jpg` | Five patty stages, clean plate, plated burger, half-eaten, dirty plate, doneness dial |
| `docs/art/09b_future_dishes.jpg` | Raw steak, salmon, egg and bacon, pasta and tomato; cooked steak and fries, pan salmon, eggs and bacon, tomato pasta |

### Artist's comments (verbatim)

> **20px Readability & UX Breakdown**
> - **Unmistakable Patty Progression:** Because cooked meat sits at roughly 20 pixels wide
>   on screen, each stage pairs a distinct color shift with a clear silhouette and height
>   change:
>   - **Raw:** Tall, plump pastel-pink puck with soft rounded edges and pale fat dots.
>   - **Nearly There:** Warm tan base ringed by a golden-brown seared crust so players can
>     anticipate the flip or pull.
>   - **Perfect:** Rich mahogany-brown puck with the controlled semi-gloss highlight defined
>     in Sheet 7, crisp crosshatch sear marks, and a clean white steam puff.
>   - **Dry:** Noticeably thinner, flattened pale-brown disc with chalky, matte edges—
>     signaling lost juiciness without looking ruined.
>   - **Burnt:** A shrunken, jagged charcoal-black cartoon hockey puck trailing gray smoke
>     puffs, keeping failure states funny and toy-like rather than grim.
> - **Plate & Burger Silhouettes:** The Plated Burger stacks high-contrast color bands
>   (golden bun, `#5fd38d` ruffled lettuce, `#ffd34e` cheese corners, and dark patty) so a
>   finished dish never blends into an empty off-white Clean Plate. The Half-Eaten state
>   cuts a sharp, comical crescent bite out of the stack, while the Dirty Plate swaps the 3D
>   stack for a flat brown sauce swirl and triangular crumbs.
> - **Upgraded Stove UI (`Doneness Dial`):** A thin horizontal bar with a tiny needle gets
>   muddy above a 1 m stove when multiple burners are active. Replacing it with a chunky
>   radial ring gauge gives the player peripheral readability: a thick white wedge sweeps
>   clockwise through a neutral cream warm-up arc into a high-contrast `#5fd38d` green
>   sweet-spot sector (crowned with a pop-up star when `Perfect`), before rapidly shrinking
>   through `#ffd34e` yellow into `#ff6b5e` red right before burning.
> - **Style Stretch Across Future Menu Items:** Pairing raw and cooked silhouettes for
>   Steak & Fries (T-bone cutout vs. yellow block fries), Pan Salmon (striped coral fillet
>   vs. green broccoli dome), Eggs & Bacon (white oval + wavy strip vs. bright yellow yolk
>   dome), and Tomato Pasta (straight yellow bundle + red sphere vs. coiled noodle bowl)
>   confirms that the chunky `3 cm`-beveled wooden toy language scales cleanly to new
>   recipes without relying on fine texture detail.

### What the sheets show

- **Patties:** a five-step row from pink puck to charred lump, each at the same footprint,
  with a tiny game-size burnt patty beside it.
- **Plates:** a plain cream plate; a tall burger with golden bun, lettuce, cheese and
  patty; the same burger with a bite out of it and crumbs; a smeared dirty plate.
- **Doneness dial:** a dark-brown round gauge with a cream arc, a green sector with a star,
  a yellow and then red sector, and a thick white needle in the middle; a 20 px version
  sits beside it.
- **Future dishes:** raw T-bone steak, salmon fillet, egg and bacon, pasta bundle with a
  tomato; cooked steak with fries and sauce, breaded salmon with broccoli and lemon, fried
  egg with bacon, and a bowl of spaghetti with tomato sauce and basil.

### Ideas worth taking

- Burger is much taller and more colourful than the current game burger; a stack of
  distinct colour bands reads best small.
- The doneness dial could sit above each burner as a ring that fills as the meat cooks.
- Raw ingredients each have their own silhouette, which suits a fridge that shows what
  is inside.
- A second future dish tier (steak, salmon, eggs, pasta) is ready to model when the menu grows.

---

## Sheet 10: dining room props

**Delivered.** Two sheets: seating and rugs (10A) and decor, plants and lighting (10B).

| File | Content |
| --- | --- |
| `docs/art/10a_dining_seating_rugs.jpg` | Round two-seat table, four-seat table, dining booth, woven rug |
| `docs/art/10b_dining_decor_lighting.jpg` | Ferns (S/M/L), wall art, coat stand, menu board, wall sconce, low table lamp, corner floor lamp |

### Artist's comments (verbatim)

> **Camera-Safe Lighting & Seating Readability Rules**
> - **Why Hanging Lamps Fail & Which Fixtures Work:** Because the orthographic camera looks
>   down at 37° rotated 45°, any pendant lamp suspended at ~1.8 m–2.2 m projects diagonally
>   across the floor grid and parks its shade directly over guests seated one to two squares
>   behind it. Three fixture types solve this without blocking gameplay reads:
>   1. **Wall Sconces (Primary Pick):** Mounted along the two tall far-back walls, sconces
>      sit completely behind all walkable and seated grid tiles, casting warm pools of light
>      into the room with zero silhouette occlusion and zero floor footprint.
>   2. **Low-Profile Table Lamps (Secondary Pick):** Capped at `0.24 m` tall (`1.14 m` total
>      elevation on a `0.9 m` tabletop), a tiny mushroom-dome lamp sits below a seated
>      guest's chin and cheek line, illuminating the table surface and burger without
>      overlapping faces from above.
>   3. **Corner Floor Lamps (Accent Only):** Placed strictly in non-walkable back corners or
>      against far-wall dividers with a narrow `0.35 m` shade, ensuring no guest can ever
>      path behind the shade relative to the camera vector.
> - **Chair & Booth Backrest Height Constraint:** Standard dining chairs and booth benches
>   cap their backrests at `0.62 m` off the floor (`~0.20 m` seat height plus a `0.42 m`
>   backrest). Because a seated character's `0.6 m` torso cylinder and `0.55 m` spherical
>   head sit cleanly above that lip, even guests seated on the camera-facing side of a
>   Round Table, Four-Seat Table, or Dining Booth keep their entire head and high-set
>   facial expression unobstructed.
> - **Floor & Perimeter Props:** The Woven Rug is modeled as a thin `0.015 m` beveled pad so
>   gliding characters never clip into raised edges, while the Potted Ferns (S / M / L),
>   Coat Stand, and Menu Board rely on distinct vertical silhouettes (foliage spheres,
>   turned wooden pegs, and a dark-trim A-frame) that read cleanly on `1 m` border squares.

### What the sheets show

- **Round table:** warm wood top on a dark pedestal, two coral chairs with wooden legs, one
  seated peg guest shown for scale.
- **Four-seat table:** square wooden table with four chairs, two coral and two wood.
- **Booth:** two teal bench seats with coral cushions facing across a wooden table.
- **Rug:** cream woven rug with coral and teal stripes and fringe.
- **Ferns:** three sizes in coral and striped pots.
- **Wall art:** two framed abstract prints (coral, teal and cream) on a wall panel.
- **Coat stand:** turned wood pole with a blue coat.
- **Menu board:** wooden A-frame with a chalkboard.
- **Lighting:** a wall sconce with a coral shade and warm glow; a small coral mushroom table
  lamp on a teal block; a tall floor lamp with a cream cylinder shade.

### Ideas worth taking

- Wall sconces as the main dining light, which also gives evening glow without blocking guests.
- The mushroom table lamp as the candle-like glow on each table.
- Coral chairs and teal booth seats, which tie the room to the brand colours.
- Chair and booth backs kept low (0.62 m) so faces stay readable from above.

---

## Sheet 11: architecture kit

**Delivered.** Two sheets: modular wall pieces with the cutaway rule (11A) and floor and wall finishes (11B).

| File | Content |
| --- | --- |
| `docs/art/11a_modular_walls.jpg` | Plain wall, window, door, corner, low partition, kitchen-dining doorway, cutaway rule |
| `docs/art/11b_floor_wall_finishes.jpg` | Three kitchen floors, three dining floors, three wall finishes |

### Artist's comments (verbatim)

> **Player-Built Tiling & Cutaway Spec (Blender / Engine Rules)**
> - **The Cutaway Rule (`0.55 m` Knee-Height Cut):** Rather than hiding near walls
>   completely or making them semi-transparent (which creates muddy alpha sorting over
>   characters), any exterior or room-dividing wall facing toward the camera automatically
>   switches to its knee-height cutaway mesh (`0.55 m` tall) capped with the solid dark trim
>   brown (`#3a2c22`) cross-section. At `0.55 m`, the player can still read their exact
>   floorplan, doors, and windows at a glance while keeping `0.9 m` counters and `1.25 m`
>   characters completely unobstructed.
> - **Seamless `1 m` Grid Tiling & Symmetry:**
>   - **Grid-Edge Straddling:** All full walls (`2.4 m` tall), Low Partition Walls (`1.0 m`
>     tall), and Corner Pieces sit centered on `1 m` grid edges with a uniform `0.24 m`
>     thickness and `3 cm` bevels, leaving the full `1 m × 1 m` walkable floor tile clear
>     for furniture and pathfinding.
>   - **Symmetrical Joinery:** Every wall segment uses symmetrical left/right end caps so
>     Plain Walls, Windows, Doors, and Corners can be rotated or chained in any order
>     without visible UV seams or protruding trim.
>   - **Kitchen-Dining Doorway Transition:** The interior Kitchen-Dining Doorway (`1 m`
>     wide) features a flat `0.01 m` beveled wooden threshold saddle at floor level,
>     cleanly masking the seam wherever any of the 3 Kitchen Floor Finishes meets any of
>     the 3 Dining Floor Finishes.

### What the sheets show

- **Walls:** cream plaster blocks with a thick dark brown cap; the window has a rounded
  coral frame, the door a coral frame with a wooden door, the corner is an L.
- **Low partition:** teal panelled base with a tan wooden cap and a thin coral line.
- **Doorway:** open wooden frame between a teal checker kitchen floor and a wood dining floor.
- **Cutaway:** an L-shaped wall where the camera-facing arm drops to knee height; the cut
  ends are coral.
- **Floors:** each a slab with a visible edge, in the finishes listed in the rules above.
- **Wall finishes:** cream plaster, teal panelled lower wall with a wood rail, coral and
  cream vertical stripes.

### Ideas worth taking

- The cutaway wall: the near walls simply shrink to knee height, so no transparency is
  needed and the floorplan stays readable.
- Thick dark-brown wall caps that frame the room, matching the artist's first style frame.
- Rounded coral window and door frames as the signature accent.
- Floor finishes as swappable tiles for the later Sims-style building system.

---

## Sheet 12: exterior and street

**Delivered.** Two sheets: shopfront, queue and road (12A) and street furniture with the standalone plot (12B).

| File | Content |
| --- | --- |
| `docs/art/12a_shopfront_queue_road.jpg` | Shopfront, five-guest queue, pavement and road, floating slab edge |
| `docs/art/12b_street_furniture_edge.jpg` | Lamp post, bench, street bin, bike, tree, and the standalone plot with hedges and fence |

### Artist's comments (verbatim)

> - **What Is Beyond the Edges of the Scene:** Locking in the floating tabletop slab
>   established in Sheet 1, the entire diorama terminates abruptly in a thick,
>   `3 cm`-beveled cross-section block resting on the solid warm cream backdrop (`#f0dfc4`).
>   Neither the pavement nor the two-lane grey asphalt road fades into distance fog; cutting
>   both off cleanly at the slab's perimeter preserves the tactile "modular wooden playset"
>   feel and prevents players from reading dead off-screen space as playable territory.
> - **Standalone Plot vs. Neighbours:** The restaurant stands alone as a single hero
>   building on its diorama plot. Placing full-height neighbouring shops on the left or
>   right flanks would occlude the 37° orthographic camera angle and pull eye-tracking away
>   from the playable restaurant grid. Adjacent property boundaries are instead signaled by
>   low, non-occluding perimeter cues—trimmed green hedges and a `0.55 m` wooden fence
>   border—so the building's silhouette stays completely clear from every corner.
> - **Shopfront Details & Live-Play Occlusion Rule:** The street facade showcases the
>   brand's signature coral (`#e56b5d`) and off-white (`#fff6e6`) palette via a striped
>   awning, chunky wooden hanging sign, coral-trimmed front door, twin picture windows, and
>   `0.55 m`-tall wooden flower planters. Because the restaurant's front wall sits on the
>   camera-facing cutaway edge in standard play, the full awning and upper window frames
>   appear in exterior/title framing and photo mode, while live service drops the front wall
>   to the `0.55 m` knee-height cutaway—leaving the doorway threshold, planters, and all five
>   queueing pavement squares unobstructed.
> - **Street Furniture (`1 m` Curb Grid):** The Lamp Post, Bench, Street Bin, Bike, and
>   Street Tree snap onto `1 m` curb tiles along the outer pavement edge. Keeping tall
>   vertical silhouettes (the lamp post and layered-sphere tree) strictly on the outer
>   road-side curb ensures they frame the street nicely without ever overlapping the
>   5-guest queue line or the dining room interior.

### What the sheets show

- **Shopfront:** a small cream building with a flat roof edged in thick dark brown, a coral
  and cream striped scalloped awning, coral-framed windows and door, and a wooden hanging
  sign carrying a burger.
- **Queue:** six regulars standing in a line along the pavement (Mabel, Otis, Suki and
  others), each with their own silhouette.
- **Street:** grey pavement slabs, a grey road with white dashes, all sitting on a thick
  dark-brown slab that floats on the backdrop.
- **Props:** an old-style lamp post with a warm glow, a slatted wooden bench, a teal bin,
  a coral bike, a layered-sphere tree in a stone surround.
- **Plot:** the shop with hedges and a low picket fence around it.

### Ideas worth taking

- The hanging burger sign and striped awning as the shop's face and logo hint.
- The dark thick slab as the diorama base, with pavement and road cut clean at the edge.
- Lamp post and bench as the first street props; a bike or tree as later unlockable decor.
- Wooden planters at the doorway to frame the entrance.

---

## Sheet 13: effects

**Delivered.** Two sheets: cooking and reward effects (13A) and mood effects with thought bubbles (13B).

| File | Content |
| --- | --- |
| `docs/art/13a_cooking_reward_effects.jpg` | Steam, cooking smoke, black burning smoke, sizzle spatter, perfect sparkle, coin pop, sink bubbles (four frames each) |
| `docs/art/13b_mood_thought_bubbles.jpg` | Disgust effect, walkout anger, thought bubble shape, and four icon bubbles at large and 20 px |

### Artist's comments (verbatim)

> - **Camera-Aligned Toy Billboards:** Every 4-frame particle sequence uses flat, unlit or
>   lightly shaded cutout cards oriented toward the 37° orthographic camera with rounded
>   `3 cm`-style toy silhouettes and zero alpha-gradient feathering—keeping particles crisp
>   at `1440 × 900` without soft-particle sorting artifacts.
> - **Instant Heat & Hazard Separation:** Steam (`#fff6e6` off-white curls), Cooking Smoke
>   (soft warm grey-cream puffs), and Black Burning Smoke (charcoal `#3a2c22` clouds flecked
>   with `#ff6b5e` sparks) step down sharply in luminance so players can distinguish an
>   active pan from an imminent stove fire in peripheral vision. Sizzle Spatter adds
>   high-frequency `#ffd34e` yellow droplets on active burner contact.
> - **Reward & Utility Readability:** Perfect Sparkle pairs four-point `#ffd34e` gold and
>   white stars over newly plated dishes, Coin Pop bounces a single chunky `#ffd34e` coin on
>   payment before it banks into the HUD, and Sink Bubbles float translucent `#8fc7c3`
>   teal-and-white spheres above the basin rim while washing up.
> - **Thought Bubble Silhouette & Icon Contrast:** The Thought Bubble Shape pops open over 4
>   frames using two ascending lead-in dots into a thick-rimmed `#fff6e6` cloud that
>   isolates interior icons from busy wood and checker floors. Each state icon relies on a
>   single bold shape and color cue—golden-brown burger (Wants a Burger), dark trim
>   `#3a2c22` ellipsis and `Zzz` (Bored), sickly green odor cloud and splat (Saw Something
>   Gross), and saturated `#e56b5d` coral heart (Loved It).

### What the sheets show

- **Cooking:** steam curling up from a stove, a grey-cream smoke puff growing and fading,
  a dark smoke cloud with orange sparks, a pan with yellow spatter flicking upward.
- **Rewards:** gold stars bursting then dissolving; a coin that hops, spins, glints and
  lands; teal bubbles growing and popping into a ripple.
- **Mood:** green wisps rising into a green cloud; a red four-armed anger mark with small
  puffs; a bubble forming from dots into a cloud.
- **Icons:** burger, "..." with zZ, green blob, red heart, each also shown at 20 px.

### Ideas worth taking

- Four frames per effect is a good sprite budget: fast to make, easy to play as a short loop.
- The thought bubble forming from dots is a nice entrance animation, and the cream cloud
  keeps icons readable on any floor.
- The anger mark above a walkout guest is a clear, funny "about to leave" tell.
- Coin pop could end by flying up to the money counter.

---

## Sheet 14: interface

**Delivered.** Three images: the service screen over the style frame (14A), the end-of-day and game-over cards (14B), and the icon set (14C). This completes the 14 sheets of the brief.

| File | Content |
| --- | --- |
| `docs/art/14a_service_screen.jpg` | Service HUD mockup over the restaurant |
| `docs/art/14b_end_of_day_game_over.jpg` | End-of-day receipt on a clipboard, game-over menu card |
| `docs/art/14c_icon_set.jpg` | Money, tip, walkout, patience, disgust, joy, food quality, day |

### Artist's comments (verbatim)

> **UI Materiality & Readability Spec (Engine / HUD Rules)**
> - **Diegetic Tabletop Paper & Wood System:** Rather than floating translucent bars, every
>   HUD panel uses off-white/cream paper stock (`#fff6e6` / `#f4ead8`) mounted on
>   `3 cm`-beveled warm wood (`#d9a066`) or dark trim (`#3a2c22`) backing cards with soft
>   plum-brown drop shadows (`#5a423a`). Printing all numerals and labels in dark brown ink
>   (`#3a2c22`) keeps text crisp against the cream cards while leaving high-saturation
>   `#e56b5d` coral, `#5fd38d` green, `#ffd34e` yellow, and `#ff6b5e` red strictly reserved
>   for live status stamps and icons.
> - **Service Screen Hierarchy (`1440 × 900`):**
>   - **Day & Shift Progress (Top-Left):** Pairs a chunky cream wooden plaque (`DAY 4`) with
>     a circular sun-sweep dial so players feel closing time approaching without reading tiny
>     numbers.
>   - **Cash Tally (Top-Left):** A compact cream receipt tag anchored by the embossed gold
>     coin icon (`$142`) that pulses with the Coin Pop animation whenever a table pays.
>   - **Three Walkout Markers (Top-Right):** Styled as a physical cardboard loyalty/strike
>     punch-card with three recessed slots—each walkout slams a red `#ff6b5e` angry-face ink
>     stamp into the next slot so remaining strikes read peripherally.
>   - **Contextual Station Prompt (`[ E ] COOK`):** Rendered as a small tactile keycap tile
>     plus paper label hovering directly over the active `1 m` station tile the chef faces,
>     keeping eyes locked on the kitchen action rather than screen corners.
> - **End-of-Day Receipt & Game-Over Cards:**
>   - **End-of-Day Card:** Formatted as a zigzag-torn diner receipt clipped to a wooden
>     clipboard (`MEALS SERVED`, `SALES`, `TIPS`, `WALKOUTS`, and bold `TOTAL EARNED`),
>     finished with a pinned yellow-cream note strip featuring a single Town Gossip quote
>     from that day's regulars.
>   - **Game-Over Card:** Formatted as a folded coral-trimmed tabletop menu card summarizing
>     `DAYS SURVIVED`, `TOTAL EARNED`, and `BEST RUN` in bold dark brown type.
> - **Unified Wooden-Enamel Icon Set (`24px` Minimum Read):** All eight icons (`MONEY`,
>   `TIP`, `WALKOUT`, `PATIENCE`, `DISGUST`, `JOY`, `FOOD QUALITY`, `DAY`) share the same
>   rounded `3 cm` bevel language, dark brown outer rim (`#3a2c22`), and distinct
>   silhouette/hue coding—mirroring the exact visual language of the Thought Bubbles and
>   Mood VFX from Sheet 13.

> That wraps up all 14 sheets in the brief! Let me know if you'd like any revisions, extra
> variants, or a consolidated asset checklist before kicking off 3D modeling in Blender.

### What the sheets show

- **Service screen:** the day plaque and sun dial top left with a money tag hanging below,
  a walkout punch-card top right with one red stamp, and an "[E] COOK" keycap label above
  the stove.
- **End of day:** a cream receipt with a coral "END OF DAY" ribbon, rows of figures in a
  hand-lettered face, and a taped yellow gossip note, all on a wooden clipboard.
- **Game over:** a folded menu-card stand with a dark ribbon title, three icons separating
  the lines, and a curled page corner.
- **Icons:** thick wooden-enamel tokens drawn in the same chunky style as the props.

### Ideas worth taking

- Paper and wood panels, not translucent bars, so the interface feels like part of the toy world.
- The sun dial as the day timer: the whole shift reads as a sun crossing the sky.
- The punch-card for walkouts, with a red stamp slamming into the next slot.
- The gossip note on the end-of-day receipt is a good home for the town-reputation system later.
- Still outstanding from the brief: the title screen composition from sheet 15.

---

## Sheet 15: logo directions

**Delivered.** One sheet of three logo directions for the working title "Regulars", each large and at 64 px. The title screen composition promised in the comment did not come with it.

| File | Content |
| --- | --- |
| `docs/art/15a_logo_directions.jpg` | Three logo directions |

### Artist's comments (verbatim)

> Here is Sheet 15, establishing three distinct branding directions for the working title
> "Regulars" alongside a cohesive title screen composition. Both sheets maintain our
> 37-degree orthographic view, beveled toy-materiality, and rich warm-to-cool palette.
>
> **Sheet 15A: Logo Directions.** This sheet explores three stylized logo options, showing
> each both large and in tiny 64px scale. All three directions embrace the chunky,
> round-bevel wooden-toy look with dark brown borders (`#3a2c22`) and high-contrast
> coral/yellow/teal accents:
> 1. **"Table & Diner" (Traditional & Cozy):** Playful, hand-carved lowercase letters in
>    warm cream and gold, nestled under a coral-and-white awning on a wooden menu board,
>    flanked by a tiny bowl and burger.
> 2. **"Character Peg-Doll" (Character-Centric):** Tall, spirited gold/orange letters with
>    tiny chef hats and guest-stylized silhouettes integrated directly into the word,
>    backed by a robust teal and wood shield.
> 3. **"Stamp & Badge" (Diner Patch):** A circular, stamped enamel badge featuring a
>    smiling guest peg-doll, a burger, and a "TOWN DINER" subtitle banner, heavily
>    utilizing the signature coral (`#e56b5d`) and teal (`#3f7f86`).

### What the sheet shows

- **1. Awning (cosy):** "REGULARS" in cream capitals on a dark brown sign under a striped
  coral and cream awning, with a burger on one side and a bowl on the other.
- **2. Peg-doll (playful):** big gold and orange letters, with a chef hat, a bun-haired
  guest, a straw hat and a blue cap perched on the letters, on a teal and wood backing.
  The 64 px version shortens to "FR".
- **3. Badge (retro):** a round teal checker disc with a guest peg-doll on top, a coral
  ribbon reading "REGULARS", a burger, and a wooden "TOWN DINER" banner underneath.

### Ideas worth taking

- The peg-doll direction is closest to the characters in the game, and its hats on
  letters echo the townsfolk kit.
- The badge works well as a small app icon or loading mark, and ties to the diner theme
  and teal checker floor.
- The awning sign is the most readable at small size and matches the shopfront.
- "Town Diner" works as a subtitle for this first theme; later themes could swap it.

---

## Sheet 16: second theme (seaside pier shack)

**Delivered.** The style frame redone as a seaside pier shack with the same layout and characters, to prove the kit stretches to new themes.

| File | Content |
| --- | --- |
| `docs/art/16_second_theme_seaside_pier.jpg` | Pier shack style frame |

### Artist's comments (verbatim)

> **How the Modular Kit Stretches to a Seaside Pier Shack**
> - **Zero-Change Gameplay Grid & Silhouettes:** The `10 × 7` floorplan (`4 × 7` kitchen on
>   the left, `6 × 7` dining room on the right), `0.9 m` counter elevation, and `3 cm` edge
>   bevels carry over unchanged. Every functional station—fridge, four-burner stove, sink,
>   and the 5-square coral serving pass—keeps its exact top-plane geometry so players read
>   the kitchen instantly without relearning station shapes.
> - **Surface & Prop Swaps on the Architecture Kit:** Standard off-white plaster walls swap
>   to painted coastal clapboard panels, rectangular windows swap to round portholes on the
>   same `1 m` wall socket, and wall art swaps to a nautical life-ring and wooden paddle.
>   The dining floor shifts to sun-bleached driftwood planks while keeping the `0.55 m`
>   knee-height front cutaway rule intact so seated guests and dirty plates stay
>   unobstructed.
> - **Floating Pier & Water Slab Edge:** Replacing the grey concrete pavement and asphalt
>   road with weathered pier boardwalk planks, rope-and-post bollards, and a turquoise ocean
>   water strip along the front slab edge transforms the setting while preserving the
>   bounded tabletop toy look.
> - **Preserved Character & UI Contrast:** Keeping the chef in pure white with coral trim
>   and townsfolk in muted blues, purples, and browns ensures characters, steamed patties,
>   and red anger flushes pop cleanly against the coastal wood and seafoam-and-cream checker
>   tiles.

### What the frame shows

- Same kitchen and serving pass; the dining room walls are pale seafoam and white
  clapboard with round brass portholes and a red and white life ring.
- Grey driftwood plank floor, weathered chairs and tables.
- A pier boardwalk with rope and post railings along the front, and a strip of turquoise
  sea with white foam at the slab edge.
- The same guests, queueing along the pier.

### Ideas worth taking

- A theme is a swap of surfaces and a few props over one set of stations, so new
  locations stay cheap to add.
- Portholes, a life ring and a rope railing are a quick way to say "seaside" without
  changing the layout.
- The water strip is a good alternative to the road for the slab edge.

- **Beauty plaque (EPIC-160-T3).** In the night build view a cream paper tag on wood (`HudBeauty`, top centre) shows the grade name, "points / next grade", a coral bar to the next grade (read by length) and "Prices x1.5". It follows `decor.beauty_points()` each frame: a change gives a 0.15 s scale pop, up or down. Reaching a new grade presses a tilted coral grade stamp onto it (from 1.3x) with the "ding" chime pitched up. Hidden with the build bar in `Hud.hide_build`.

- **Wages card (T-177).** Opening up with money short of stock plus wages shows a paper card (`HudWages`, built like the pause confirm card: `Sheet("paper")`, `SHADOW` dim at 0.45, pop-in, framed pointer, key line hidden on touch). Title "Not every wage can be paid."; one tappable row per hire (peg face, name, "post, $wage", a drawn `DeskScreen.Tick` and a small coral "Not paid" when ticked; 60 px, 72 px on touch); coral "Leave $N more unpaid." and a dimmed Open up while the unticked wages do not fit; Back shuts the card. Sounds: `tick` on ticking, `fail` on a refused Open up, `page` on Back. Screenshot: `REGULARS_DEMO=desk_unpaid`, at 3 s.
