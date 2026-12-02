# Where the test suite spends its time (spike T-183)

Measured on a CI box (Godot 4.7.2, `--headless`, software GL, no display), 2026-12. This box is
about 3x slower than the "~45 s" laptop figure in AGENTS.md, so read the **shares**, not the
absolute seconds. Re-run on your machine with the script below; shares should agree.

## How to re-run

```bash
godot --headless --import                      # once, fresh checkout
godot --headless -s tools/profile_tests.gd     # about 40 s; `-- runs=60` for more boots
godot --headless -s addons/gut/gut_cmdln.gd -gexit   # suite wall time, repeat 3x, take the median
```

`tools/profile_tests.gd` boots the game scene the way `test/helpers/game_case.gd` `before_each`
does (`load` + `instantiate`, `add_child` which runs `Game._ready`, then the set-up lines, then
frees it as autofree does) with `Time.get_ticks_usec`, and prints the median of each phase over
N boots. It then rewrites the six `game/build*` scripts **in memory** (never saved: each
`static func f` gets a timing wrapper that adds the time of the outermost call into a counter)
and boots again to get the `game/build/` share. It also counts test files and methods by
scanning `test/unit/`. Nothing under `game/`, `sim/` or `test/` is touched.

## Numbers

| Quantity | Value | How |
|---|---|---|
| Test methods / files | 1,533 methods in 156 files | script scans `test/unit/` |
| Files extending `game_case.gd` | **94** (confirmed) | script |
| Methods running its `before_each` | **699** (46%), not 657 | script (`func test_` in those 94 files) |
| Suite wall time | 135.5, 140.6, 142.7 s: **median 140.6 s** | 3 runs of `gut_cmdln.gd -gexit`, `/usr/bin/time` (GUT's own "Time" says 130.9 / 135.9 / 138.0 s) |
| GUT + engine start-up | 1.1 s (0.8%) | GUT run on a dir with no tests, 3 runs, all 1.08 s |
| Cold-cache first boot | +1.3 s once per process (1.36 s vs 0.044 s) | first boot in the script; the static mesh/material caches in `Build` stay warm after it |
| One boot (median of 30) | **43.6 ms** = load 0.3 + instantiate 0.1 + `_ready` of Game 34.7 + game_case set-up 8.3 | script, uninstrumented |
| One teardown (`free`) | 7.0 ms | script |
| Scene boot, whole suite | 699 x 43.6 ms = **30.5 s (21.7%)** | per-test x count |
| Scene teardown, whole suite | 699 x 7.0 ms = 4.9 s (3.5%) | per-test x count |
| Tests themselves | 140.6 - 1.1 - 1.3 - 30.5 - 4.9 = **102.8 s (73.1%)** | by subtraction: includes the 834 methods that do not boot a scene and every `_run`/`game.step` loop |
| `game/build/` in a boot | **13.5 ms of 46.5 ms instrumented = 29%** (31% of the 43.6 ms plain boot; wrappers add ~3 ms); 747 outermost build calls per boot | script, boots 2..N |
| `game/build/` in the suite | 699 x 13.5 ms = **9.4 s = 6.7%** | per-test x count |

Caveats. (a) The per-boot figure comes from a quiet standalone loop; inside GUT, with memory
growing, it may differ by some percent. (b) The build time counted is what the six build scripts
and the `Build.*` helpers they call spend; other generated visuals (`Scenery`, `Peg`, `Guest`,
HUD widgets, ~21 ms of `_ready`) are not in it. (c) I did not time builds that happen inside test
bodies (placing stations, spawning guests), so the 103 s is not split further. (d) The request's
"657" is 699 today.

## Fix 1: a headless-test flag that skips visual generation

*Saving.* The ceiling is the whole `game/build/` share: **9.4 s (6.7%)** here, about 3 s on the
laptop. A flag would not remove all of it (stations still need a node, a collider and the
metadata other code reads), so expect **4 to 8 s (3 to 6%)**.

*Tests that must keep full visuals.* Anything that reads meshes, materials or the node tree
from build code, found by grepping `test/unit/` for `MeshInstance3D`, `.mesh`, `surface`,
`Build*.`, `find_children`, `get_node`/`has_node`, `get_children`:
- All `test_build_*` (9 files: counter_foot, dispenser_counter, fridge_body, ink, no_zfight,
  notes, ready_tub, sink, tool_on_counter) and `test_game_build.gd`, `test_game_build_perf.gd`.
- 31 `game_case` files read generated nodes, most heavily `test_game_food_size`,
  `test_game_seat_looks`, `test_game_critic`, `test_game_place_feedback`, `test_game_town_page`,
  `test_game_tool_on_counter`, `test_game_menu`, `test_game_shop_preview`, `test_game_marinated`,
  `test_game_render_cost`, `test_game_receipt_fit`; then paying, nightfall, lot_buy, kit_shelf,
  aim_mark, won, tickets, sponge, reach_prompt, order_column, night_clean, lot_roam, goals_ui,
  floating_shadows, endless, door_glow, dish_storage, `test_game`.
- Non-`game_case` files that build visuals: `test_game_loose_boxes`, `test_kitchen_game`,
  `test_peg_hands`, `test_save`, `test_scenery` (and the `test_build_*` files above).

*Logic in Game that reads generated nodes (would break or need stubs).* `Station` relies on
nodes `BuildStations.station` creates (`till`, hinges, the cards and labels read by
`has_node`/`get_node`); `game/fx.gd`, `game/floor_dirt.gd`, `game/save.gd`, `game/player.gd` and
`game/main/placing.gd` use `find_child`/`get_node`/meta on built children; `table_cards.gd`
keeps `BuildSeatCard` nodes in a dictionary and reads them every tick. Each needs a null guard
or a stub, spread over about 6 files in `game/`, which is the expensive part of this fix.

## Fix 2: build the scene once per file, reset between tests

*Saving.* 94 builds remain instead of 699: (699 - 94) x (43.6 + 7.0 ms) = **30.6 s (21.8%)**
at best. The reset replaces the set-up already inside the 43.6 ms (8.3 ms) and must also undo
whatever each test did, so realistically **20 to 28 s (14 to 20%)**.

*State that would leak.*
- The ~120 `var`s on `Game` (`game/main.gd`): phase, ledger, arrivals, `stations`, `grid`,
  `menu_stock`, kitchen contents, `floor_dirt`, `town` people (tastes and tolerance are
  rewritten by `game_case`), rngs, and `Player` state (position, facing, hands, holds).
- `static var`s that already outlive a scene: `Game._title_seen`, `_resume_data`, `_difficulty`,
  `_difficulty_picked`, `_theme_picked`, `_kept_seats`; `Scenery.theme_id` (reset in
  `after_each` today) and its bin lid/tween; `HudOptions` static (plus `options_path`);
  `FloorDirt` and `Icons` caches; the `Build` caches (safe: pure caches).
- Tweens (73 `create_tween` calls in `game/`) and timers/deferred calls bound to the RefCounted
  parts (about 80 `create_timer`/`call_deferred`/`.bind` sites in `game/main`, `crew`, `desk`):
  today the scene dies with the test and takes them with it; with a shared scene they fire in
  the next test. `_step_tweens` tests advance every processed tween, so they would see others'.
- Files `game_case` deletes before each test: `user://regulars_options_test.cfg`,
  `regulars_theme_test.cfg`, and the best-score file at `best_path`.
- Anything a test adds or frees (`_clear_dining`, `_add_table`, placed stations,
  `queue_free`d nodes, `session.open_build()` phase changes, `get_tree().paused`).

*Likely order-dependent or flaky.* Tests that change the day phase or ledger and the `test_game_*`
files for save/load, restart and scene reload (`_resume_data`, `_kept_seats`), options and theme
(`test_game_options*`, seaside), the critic and day-flow files that call `start_day`, build and
placing tests that edit the room, and the tween/animation tests. A reset that is correct for
all of these is close to rebuilding the scene, which is why the suite builds fresh today.

## Recommendation

Neither fix is worth doing as a general change. Scene boot is 25% of the suite (35 s of 141 s)
and `game/build/` only 6.7% of it, so fix 1 caps at about 6%, needs null guards in about six
`game/` files and a list of tests to keep full visuals. Fix 2 can reach about 15 to 20%, but
the leak list above is long and the failures it would cause are order-dependent, the worst kind.
The other **73% (about 103 s) is the test bodies**, mostly `_run`/`game.step` loops, which neither fix touches.

Do this instead, in order:
1. **Time the test bodies** (per file, via GUT's per-test timing or a `Time.get_ticks_usec`
   wrapper in a scratch copy of `game_case`) and cut the biggest few: fewer simulated seconds
   per `_run`, or a larger `dt`. This targets 73%, not 25%.
2. Then an **opt-in `before_all` variant** of `game_case` (`game_case_shared.gd`) for the files
   that only query state (menu, town page, food size, seat looks, the `test_game_build*` family
   reading meshes), with a leak check (`assert` that statics, tweens and `user://` files are as
   fresh). Those files keep the default `before_each` otherwise. Expected saving: 5 to 10 s here.

### Follow-up ticket outline

*Profile and trim the test bodies* (3 pt). Files: `test/helpers/game_case.gd` (`_run`, scratch
timing only, not committed), a new `tools/profile_tests_by_file.gd`, and the 5 to 10 slowest
`test/unit/test_game_*.gd` files it points at. Done when the report lists the top 10 files by
seconds and the suite median drops by at least 15% with every test passing.
Then *`game_case_shared.gd` for read-only files* (5 pt): `test/helpers/` plus the converted files.

## Per file (T-184)

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit -gjunit_xml_file=/tmp/j.xml
godot --headless -s tools/profile_tests_by_file.gd -- xml=/tmp/j.xml top=10 methods=4
```

`tools/profile_tests_by_file.gd` reads GUT's JUnit XML and lists the slowest files and methods.
Before the trim (131.6 s of test time, 158 files), the top 10:

| # | File | Time | Share |
|---|---|---|---|
| 1 | test_all_staff.gd | 38.7 s | 29.4% |
| 2 | test_game.gd | 5.9 s | 4.5% |
| 3 | test_staff.gd | 4.5 s | 3.4% |
| 4 | test_peg_feelings.gd | 4.2 s | 3.2% |
| 5 | test_game_paying.gd | 4.1 s | 3.1% |
| 6 | test_game_seat_effects.gd | 3.7 s | 2.8% |
| 7 | test_game_tickets.gd | 2.9 s | 2.2% |
| 8 | test_game_render_cost.gd | 2.9 s | 2.2% |
| 9 | test_game_screens.gd | 2.7 s | 2.1% |
| 10 | test_kitchen_storage.gd | 2.2 s | 1.7% |

One file is 29%; the rest is a long flat tail (no other file is over 5%).

What was tried in `test_all_staff.gd`:

- Step 0.2 s instead of 0.1: halves it, but the combined-table test and some days fail. Not safe.
- Looking at tickets/chores once a second instead of each step: no gain (37 vs 38.7 s). The
  simulation is the cost, not the checks.
- Fewer seeds in the no-chef days: each seed orders a kind the others do not (4242: ice cream,
  2026: soda, orange juice, wine, lemonade). Kept all three.
- Busy day with one seed per theme instead of two (7 only, dropped 99): saves about 10 s. Done.

Suite wall time went from 139.1 s to 131.4 s (about 6%, single runs on a noisy box). The 15% goal
is **not** met by trimming test bodies alone: the remaining cost is the simulation and the
per-test scene boot (699 x 44 ms). See the Fix 1 and Fix 2 sections above.

## The crew sim (T-185)

Timing `game.step` alone over the diner seed-11 day (1,962 steps) with a scratch test, stage by
stage: crew 1.98 s (48%), table cards 0.86 s (21%), guests 0.60 s (14%), the rest under 0.2 s
each; 2.13 ms a step. The cards were slow because `GamePaying.dining_tables()` (allocate, filter
every station, sort) is called many times a step by `table_cards`, `tables` and the crew.

Done: `dining_tables()` keeps its order until the station count changes or `world._register` /
`_unregister` calls `stations_changed()`. Cards fell from 0.86 s to 0.15 s and a day's steps from
4.18 s to 3.11 s (-26%). Every test still passes.

Not done: the 15% goal. One run of the full suite: 151 s wall of GUT time (noisy box), with
`test_all_staff.gd` at 33.8 s, so this saves only a few seconds. The crew tick (1.8 s a day, 48%
of what is left) is the next target: `room_view.gd` walks `stations.values()` about a dozen times
per rebuild, and `find_path` runs per candidate cell in `task_run.gd:288`. Fix 1/2 above are the
only other large savings.

## The crew sim, part 2 (T-186)

Done: `TaskRun._nearest_stand` (`game/crew/task_run.gd`) used to path-find every open cell that
beat the best distance so far in iteration order, so a far cell met early was searched before a
near one. It now collects the open cells, sorts them by distance (ties in the order met, so the
same cell is chosen) and path-finds from the nearest, stopping at the first reachable one.
All 1,545 tests pass; the suite took 151 s of GUT time on a noisy box, no measurable change.

Not done: the `test_all_staff.gd` -10 s and the suite 15% goals are **not** met. The
`room_view.gd` `stations.values()` walks were left as they are: each walk is cheap next to the
rest of `world()`, and a cached list would need the same invalidation as `dining_tables()`.

## The crew sim, part 3 (T-187)

Done: `room_view.gd` read `stations.values()` a dozen times per `world()`. It now reads
`GamePaying.station_list()`, kept like `dining_tables()` until the station count changes or
`stations_changed()` is called (`world._register` / `_unregister`). Callers only read it.

Re-timed: one full-suite run, 105 s wall on this box (GUT JUnit XML), no failures;
`test_all_staff.gd` 20.4 s (was 33.8 s after T-185, 38.7 s before any trim). One run on a noisy
box, so read it as a trend, not a precise gain.
