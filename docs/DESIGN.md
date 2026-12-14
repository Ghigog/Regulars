# Regulars: design notes

Working title. A restaurant survival game: PlateUp's round-by-round kitchen, the Sims'
building and people, RollerCoaster Tycoon's obsessive guest tracking.

This file records everything that is **not** in the current vertical slice, so nothing is
lost while the core loop is polished. Sections are ordered roughly by when to build them.

## 1. The vertical slice (what is in the game now)

An endless run. Each night you build the kitchen and write the menu; each day guests
arrive, read the menu, order, and you prep, assemble, plate and serve their orders, then write
their bill at the till and take the money.
Win by earning five stars from the critic, then choose to stop (Play again) or keep running the same restaurant in endless mode (a later five stars wins nothing more); lose when the reputation meter hits 0. The town's mean opinion grades the run S, A, B, C, D, E or F.

- Direct control of one chef (WASD, E/Space).
- **Practice.** The build-phase pause menu's Practice button saves the night, then opens
  the player's own kitchen in service with no guests: no stock paid, no day, money or
  reputation touched, no "Close early". It never ends by itself; the pause menu's "End
  practice" reloads the night as saved, so nothing done in practice is kept.
- **Ingredients** (PRD 1, `sim/pantry.gd`). Two themes of nine each. Diner: bun,
  patty, lettuce, tomato, onion, cheese, fries, corn cob, soda. Seaside: bread roll,
  fish fillet, calamari, lemon, courgette, pepper, new potatoes, green beans, white
  wine. Each has a tool, tags (meat, vegetable, bread, fish, fried, drink...), a worth
  (what it adds to a price) and a fee (what stocking it costs a night).
- **Wall layer (PRD 8.5).** A cell against a full-height back wall (no window, door or
  archway in it; windows are bought in the shop's Build tab, $15 a wall length, and none are generated) has a high layer over whatever stands below, even bare floor. Wall
  pieces in the shop's Kitchen tab: a wall shelf ($10, one kind, hangs only like a
  hook; its efficient step the wide shelf, two kinds; for something low use a counter), a
  wall cabinet ($20, one kind, hangs only) and a hood ($30, hangs only; over a stove it
  cuts that stove's grease, PRD 9's `FloorMess.HOOD`). The counter's tree goes on from the under-counter fridge to
  the tall fridge (two kinds, fills both wall layers, no top), then the glass-door tall
  fridge (three kinds) or the freezer (two kinds; takes frozen kinds, of which there are
  ice cream since 8.6). The first room starts with no hood (the player buys one from the Kitchen tab), two
  cabinets by the back door and the jar shelf over the sink, each sellable; the kitchen
  sconce is gone. At night E opens the card of what hangs on the wall first,
  then of what stands below (a tool on a counter before the counter). High slots are storage like any other; a cabinet hung over bare
  floor is reached from below or beside it. Floor laid behind a wall, or a door or
  archway through it, is refused while a piece hangs on it alone.
- **Supply blocks (owner's request, Dec 2026; supersedes the fridge, counter-upgrade and
  dish-storage parts of the two bullets below and of 8.3).** A food box bought in the shop
  is set down on a free floor cell as a block of its own (`Kitchen` node "crate", drawn by
  its boxes: `BuildStations.supply_block`); it keeps itself cold or frozen, so there are no
  fridges or freezers. A second kind stacks on it (two to a stack, one kind each): E takes
  the lower kind, Reach (RT) looks up and takes the upper, as the tall fridge did. A block
  under a hung piece holds one box, and nothing hangs over a stack of two. Lifting a block
  takes its top box; the last box takes the block with it. Counters, shelves and cabinets
  keep only chemicals and cleaning tools, never food, and the counter has no tree (two
  slots). The dish rack and cup stack only stand on the floor. The stove is sold in the
  shop's Kitchen tab and stands on a counter like any tool; its tree (range, fryer, ...)
  grows from there, and it has one burner. Old saves: fridges and counter upgrades load as
  plain counters, and food or dishes kept in them are set out on the nearest free cell.
- **Storage (PRD 8.4) and lifting a piece.** Ingredients live in storage the player
  builds. At night (owner's review of night zero, which replaced review item 4's card),
  E (or a click) **lifts** a piece: the till off its counter first, a tool off its
  counter, then what hangs on the wall (its boxes first, last in first, then the piece),
  then what stands under it (its boxes, then the piece): move the bread before the
  counter, as in real life (owner's request). Only the shop-close re-lift takes a piece
  whole, boxes with it. While a piece is lifted a **strip along the bottom** shows the
  upgrades it can take at this level (Z and X choose, Space buys; LB, RB and Y on a pad)
  and then the boxes it carries (Space takes one out, stopping its fee). R turns it, C
  sells it (X on a pad), E puts it down, Esc puts it back. A lifted counter can grow a
  stove in hand. Boxes are bought in the shop's Ingredients tab (free; their kind's fee
  is paid each night) and put into a counter or fridge with E; a chilled box needs a
  fridge, made by lifting a counter and upgrading it. The shop's tabs are Furniture,
  Tools, Ingredients, Build and Extras, listing only base pieces that can be bought at
  this level (tree steps are bought on the lifted piece). The old card code
  (`open_card`, `card_act`) remains for the storage demos only. Every piece sells, the start's pieces and the last sink, bin, dish rack and
  till too; while the kitchen has none of one of those four the shop sells it at any
  level and the door card stays shut (`ESSENTIALS`). The till is its own piece: it
  stands on a counter (or a tool on one), and there is one at a time.
  A stove and everything up its tree is the counter upgraded (`Kitchen.TOP_LINKS`,
  `Kitchen.grows_from_counter`): its card is a counter's (its boxes, its own tree), it
  moves and sells as one piece with its counter (worth both), and goes on open floor,
  never onto another counter (held over one, it is refused with the red cross; on E or a click the cross
  wobbles, "fail" sounds and a toast says why). Tools (board, fountain, wine barrel) stand on a counter and come off it. A
  full fridge says so ("The fridge is full").
  The shop sells every tree node outright, priced as the whole way there: "buy a Twin
  fryer" stands one up, on its own counter for the stove line (`Catalog.tree_blueprint`;
  cleaning homes are bought as their root and upgraded). There is no Favourites tab.
  The Kitchen tab runs in kitchen order: storage, cooking tools, drinks, the hood,
  washing up, cleaning, the desk (`Catalog.KITCHEN_GROUPS`). Pieces and tree nodes above
  the player's level show as dimmed silhouettes marked "Level N" in the shop and on the
  trees (review, item 10), and cannot be bought; a day
  that ends on a new level says "LEVEL N: NEW IN THE SHOP" on the receipt. There is a box per food kind of the run's theme (free to take; its kind costs
  its nightly fee) and each box has its own upgrade tree (bought in the box's tree
  with the box in hand, from level 2): the plain box at the root, then two branches.
  *Prepared* (chopped kinds and cheese; `Pantry.PREPARED_PRICE`, $30) hands the kind out
  already prepped, so it skips its prep tool, always plain, at 1.5x the fee
  (`READY_FEE`). *Marinated* (every kind; `Pantry.MARINATE_PRICE`, $40) makes it more
  delicious: each ingredient from it adds `MARINATE_BONUS` (0.1) to its quality, so every
  dish it goes into scores slightly higher, at 1.3x the fee (`MARINATE_FEE`). A box is
  one or the other, not both, and the tree shows each step's price and nightly fee. The
  shop no longer sells ready-made tubs. Shoot `REGULARS_DEMO=tree_food_box` to see the tree. A box goes into a free slot: a
  counter holds one kind, a double counter two, a long counter three (`Kitchen.NODES`
  "slots"); chilled kinds (patty, cheese, fish, calamari, and ready cheese) only in a
  fridge slot, the under-counter fridge reached through the counter's tree. One box of a
  kind a cell. A kind in any slot is stocked and charged once a night; picking its box
  up stops it, and selling it (for nothing) stops the fee. A drink dispenser (the soda
  fountain, the wine barrel) holds its own drink, no slot needed. At night, E at a cell
  lifts the tool first, then the boxes (last in first), then the counter; a tool goes
  on a counter with boxes and they stay below. In service, E with empty hands takes what
  is on the top first, else the cell's first kind; holding a kind as it came out, each
  tap swaps it for the next kind there, or with one kind puts it back. A tool wins for
  what it can use (a raw patty on a stove over a fridge is grilled). A row of tags over
  the cell names its kinds. The menu greys an item whose kind has no box ("Patty: needs
  a fridge" when there is no fridge, "Patty: needs a box" otherwise); the restock note
  and `kitchen_stock()` read the slots. The crate stations are gone. Night zero: a stove
  on a pass counter, a pass counter upgraded to a fridge, two boxes and a menu leave
  money for the stock (tested for both themes).
- **Tools.** Each prep tool stands on a counter: stove (grill, $50), chopping board
  ($25), the fryer, stock pot and slicer reached in their trees (PRD 8.3). Pour happens
  at the drink's own dispenser. Every piece can be sold, the last stove included.
- **Washing up.** Dirty dishes soak in the sink, which holds ten (`SINK_HOLDS`): a part load leaves the rest in hand, and a full sink refuses more ("The sink is full. Wash some up") until a dish is washed out. Helpers with a full sink put dishes down on a free counter. With empty hands, holding Use at the sink (`WASH_HOLD`, 1.5 s, fill bar, scrubbing arm, bubbles) washes one dish into the hands; letting go or walking off loses the progress. The dish rack is the plate store: it comes with eight plates (each rack bought adds eight), and a clean plate goes back on it ('Put back'; 'The rack is full' at eight) and is taken from it to be plated. Cups go on the cup stack, and the rack refuses one ('Cups go on the cup stack'). Dirty dishes can be put down on a counter ('Put down') and picked up again. Hired washers put a washed plate on the nearest rack with room and a washed cup on the cup stack. A dish rack or cup stack can also be kept in a storage slot (counter, fridge, wall shelf or cabinet) like an ingredient box: dropped on a cell with a free slot it goes in with its count (food rules: no chemicals with food, one of each a cell, never chilled, a plain slot before a fridge one), and dropped on an empty floor cell it stands on its own as before. A stored piece is used with the same verbs and words ('Take plate', 'Take cup', 'Put back', 'Plate it'), shows its load on a bare worktop at crate size or a plate/cup tag in a cabinet, fridge or shelf, is found by helpers, the night tidy and the essentials check (`World.dish_home`), lifts with E with its count, and saves with the cell's stock. With a box and a stored rack in one cell, Use takes the box first.
- **Tickets, plates and cups** (`sim/tray.gd`, `sim/dish.gd`). Taking a table's order
  puts a ticket for each guest who ordered on the rail along the top of the screen
  (oldest on the left, five shown, more counted on a last tab; each in the guest's shirt
  colour). Each menu item goes out on its own plate, or in a cup for a drink. Made food
  combines on a worktop: a bun put on a cooked patty makes a loose burger, in any order,
  but only into something the menu makes ("Nothing on the menu has patty with fries",
  "One bun is enough", "Patty needs grilling first"). A plate from the dish rack then
  goes down under it on the worktop ("Plate it") and is picked up from there, and a loose stack already in hand is plated at the stack too (no extra hand slot), or food goes onto a plate already put down. A drink station
  fills the cup in hand (a cup from the cup stack; "Bring a cup"); a two-tap station
  turns with empty hands or Turn. The hands hold two plates or cups; a tray from the
  tray stack (bought, optional) holds four. At a table, every dish in hand that a
  waiting guest there ordered is set down in front of them ("Needs patty", "Put it on a
  plate first", "Nobody here ordered that"); the ticket ticks off each item served, and
  a guest starts eating once their whole order is there. The bill is the sum of the item
  prices. After the meal each plate and cup is left dirty on the table, cleared two at a
  time (four on a tray), soaks in the sink, and is washed one press each back onto its
  own home (plates on the dish rack, cups on the cup stack). An empty plate or cup in hand goes back with Use. A guest who
  leaves tears their ticket off and leaves what was served dirty on the table. The
  kitchen needs a dish rack to open, and a cup stack once a drink is on the menu (the
  start has the dish rack; the cup stack is bought). There is no plate stack: saves from
  before load their plate (once tray) stack as a dish rack in the same cell, and an old
  rack's cups move to the cup stack.
- **Prep minigames** (`sim/prep.gd`, gauges in `game/prep_widget.gd`). One per tool,
  each ending good, plain or bad: *grill* (the doneness dial: take it off in the green
  window), *fry* (the same, then two seconds draining on the rack before it can be
  picked up), *boil* (start it and leave it; done after five seconds, it waits and
  never burns, always plain), *chop* (a marker sweeps a bar three times: press in the
  notch; three hits good, two plain), *slice* (mash to six presses in 2.6 s and stop:
  exact is good, one to three over plain), *pour* (hold to fill, let go between 85%
  and full; overflowing is bad). Good, plain and bad give the ingredient a quality of
  1.0, 0.75 and 0.45; a pop over the tool says which by shape (star, dot, cross). A
  good result gives the chef a one-second burst of speed (1.5x, speed lines and a
  spinning star), a bad one a one-second penalty (half speed, a sweat drop and a
  wobble). Boil and no-prep ingredients give neither.
- **Quality.** An order's quality is the average of its ingredients'; the guest's
  savour is that, raised by 0.1 for each ingredient they like, up to +0.3
  (`Menu.savour`). It sets the tip as before.
- **The menu screen** (`game/menu_screen.gd`, `sim/menu.gd`; at night, N, Back on a
  pad, or a click on the board by the door). A tent card with three columns: mains, sides and drinks.
  Each item is a named list of up to six ingredients (stacked in the order given; that
  only changes the look), with a live picture of the stack, a made-up name the player
  can replace (keys, the touch keyboard or a letter grid on a pad), a price level
  (cheap 0.8x, fair, dear 1.25x the summed worth; cheap is ordered more often), an
  "off tonight" switch and delete. A drink holds only drink ingredients. An item
  missing a stocked station or a tool is greyed with the reason ("No fryer", "Onion
  not stocked"). Below, tomorrow's stock: a switch per kind of ingredient station and
  the night's cost.
- **Stocking.** Each stocked ingredient station costs its fee every night, paid when
  the door card flips; an unstocked one costs nothing and gives nothing. A taped
  restock note on the build slip lists tomorrow's cost by station. The door will not
  flip with no makeable main or when the stock cannot be paid. Tonight's item names are
  chalked on the A-frame board by the door (`game/menu_board.gd`).
- **The starter kitchen.** A run opens on night zero with $150 and a kitchen holding
  the sink, the dish rack (beside the sink), the bin, the counters and a starter set (review, item 7):
  the first main's stove under the hood, a corner fridge with its chilled kind, its
  bread's box on a counter and a cup stack (`_starter_kitchen`). The hints lead on from
  there ("Write a menu: N, or the board by the door.", "Flip the door card to open.");
  a kitchen sold bare is told the main needs a stove and a fridge, both a counter
  upgraded. Tests and most demos start from `test_kitchen()`: the theme's fixed main
  (diner Burger: bun and patty; seaside Fish roll: roll and fish) with its stations.
- **Seaside food.** Its own stations (a sea-blue icebox for fish and calamari, a
  wicker bread basket, a wine barrel, crates and sacks) and food models (salmon
  fillet, calamari rings, lemon wheels, courgette rounds, pepper strips, new potatoes,
  green beans, a stemmed wine glass). A dish in a bread roll shows as a side-on roll
  with its filling, a fish as a fish, so it never reads as a burger.
- **A dirty kitchen.** Six or more dishes soaking pile up in suds (ten with a dish rack). Every patty thrown
  away or burger scraped off goes in the bin; at four it overflows (it still takes more).
  "Empty bin" hands the chef a bag, which is carried out to the bin on the back tile of the three-tile pavement outside (the two open rows are walkable by the chef) ("Take out rubbish", offered only beside it), in service and at night. Helpers walk it out too;
  carried, it counts as rubbish. Both are disgust sources (table below). A dirty plate, on a table or
  carried to the sink, is only mild clutter (`Game.GROSS.plate`: flat 0.0002 a second, a level-1 floor
  cell's rate, under `GuestMood.NOTICE`); burnt food and the bag stay on the harsh rubbish curve. A guest's
  time-in-view for rubbish and the bin starts again once it leaves their view, and floor dirt is
  recorded against the cell that contributes most.
- **Night cleaning.** Mess carries over: plates on tables, the sink and the bin open the
  next day as they closed, and so does how old the mess is, so guests notice it at once.
  Mess does not age at night. In the build phase, with empty hands, E at a messy piece
  cleans it with the service actions ("Clear table", "Put in sink", "Wash up", "Take
  the bag out"); cleaning comes before "Pick up". At nightfall the kitchen tidies itself
  (`game/main/tidy.gd`): clean plates, cups and trays, on stations or in hands, go back to
  their stack, and every piece of food, plated or carried, goes into the nearest bin as one
  scrap (it may overflow); with no bin it is just cleared. Dirty plates stay as mess; clean plates stay on the dish rack, and clean dishes elsewhere go back to it or the cup stack.
  The state changes in `_end_day`; opening the build phase plays it (plates slide to the
  rack 0.15 s apart, food hops into the bin and its lid bounces). There is no "Clear food". A messy piece cannot be picked up to
  move or sell ("Clean it first."); the mouse cannot clean ("Walk over and press Use").
  While a dirty plate or the bag is carried, the shop stays shut and nothing is picked
  up; whatever is carried when the door card flips goes into service. A taped note over
  the build slip, with a stink cloud, lists what is left ("Still dirty: 2 tables, the
  sink, the bin."). Rules and tunables in `sim/cleaning.gd`.
- **Taking orders.** A seated guest first waits to order (a notepad in their thought
  bubble, "Waiting to order" on their card). With empty hands, E at the table takes
  the order ("Take order", or "Take 2 orders" for a group: one press takes the whole
  table). Only then do they wait for food, and their bubble shows what they ordered.
  Patience drains while they wait to order, 1.25x as fast as while waiting for food
  (`ORDER_PATIENCE_SCALE` 0.8 in `game/main.gd`); taking the order gives back 0.1
  (`ORDER_RELIEF`). Holding a plate at a table that has not ordered shows "Take order
  first" and E only says why (`ORDER_HANDS_FREE`; set it false to let the chef take
  orders with full hands). Taking an order comes before half price and the free meal at
  the same table. An order is data on the guest (`Guest.order`: `{main, side, drink,
  ticket}`, each an item or empty), chosen at the door by `Menu.group_order` (or by
  `order_for` in `game/main/serving.gd` for a guest who came in another way), and serving
  matches each plate against its ticket. `REGULARS_DEMO=order`.
- **What guests order.** Each townsperson has hidden tastes: liked and disliked
  ingredient tags. A guest orders a main with nothing they dislike, plus a side and a
  drink only when one has something they like, all on one ticket. Items with liked
  ingredients and cheap ones are picked more often. In a group, someone with no main
  orders a drink they do not mind, or nothing; the group walks on only if nobody finds
  a main. A guest who walks on stops at the board, thinks "Nothing I liked on the menu"
  and leaves: no strike, a small drop in their own opinion (friends do not hear); the receipt
  counts them. Tastes are never listed: the guest card shows how often they ordered
  each item ("Orders:"), a guest reading a menu with three or more items of a kind they
  like says so ("So many things with vegetables. I love vegetables!"), a liked
  ingredient in the order gives "Just how I like it", and gossip names what they
  praised. `REGULARS_DEMO=walkon`, `orders_card`.
- Grilled and fried food has doneness: the stove's radial dial has a green "perfect"
  window; pull it late and it is dry (plain, falling toward bad), leave it and it burns
  (thrown away). The patty and the fish change look as they go.
- Guests are named townsfolk with patience, disgust, joy and savour. These set the tip.
- Each day is busier and guests are less patient. Money carries across days.
- **Word of mouth is visible.** A visit that moves a guest's opinion says who they will
  tell or warn. The end-of-day clipboard has a town book (T): every townsperson's standing
  (five pips, from "Staying away" to "Loves you") and whether today moved it.
- **Half price.** With empty hands at the table of a guest whose patience is under half,
  E offers half price, once per visit: +0.35 patience, a little joy, +0.2 affinity, and
  they pay half the bill (the tip is worked out on the halved bill).
- **Free meal (comp).** The bigger apology, for a guest who is very unhappy: patience
  under 0.25 (`GuestMood.COMP_BELOW`) or Disgusted. The same E at their table offers it
  once half price is used up or not on offer, so a fed-up guest gets half price first and
  the free meal if they sink again; a disgusted but patient guest gets it straight away.
  +0.6 patience, +0.25 joy, -0.2 disgust (often enough to drop a stage, so they do not tell
  friends how dirty it was), +0.4 affinity, and each friend gets half that. They pay
  nothing, so no tip either. `REGULARS_DEMO=comp`.
- **Expecting a deal.** `Town` counts deals per person (`deals`: +1 half price, +2 free
  meal). At 3 they expect one: their card says "Expects a deal", they walk in thinking
  "They usually knock something off", a deal earns them only half the goodwill, and a
  full-price meal costs them 0.15 joy ("Full price this time? Hm"). Each full-price visit
  takes one off the count, so the habit wears off. Constants are at the top of
  `sim/town.gd`.
- **Night 0.** The game opens in the build phase, on the night before day 1, with the door
  card on CLOSED and the starting $150 to spend. Tests and `REGULARS_DEMO` shots skip it
  (`first_night` in `game/main.gd`).
- **Build phase, between days only, played from the keyboard.** Receipt, then Enter. The
  chef walks the room (WASD or arrows). E picks up the nearest piece within reach (a partition
  on a nearby edge included), the one the chef faces winning a near tie, and puts it down
  again in front; aiming (Shift, LT, touch Aim) picks exactly; holding Reach (Left Alt or Cmd, RT, touch Reach) takes the wall layer (shelf, cabinet, hook) instead of what stands below; R turns it, X
  sells it, Esc puts it back. Tab opens the shop: a tray along the bottom holds one row of
  every piece in the category. The row slides so the selected piece is always in the
  middle, much bigger than the small ones either side (about five show each way), on a
  soft white disc, lifted, tipped and spinning slowly, with its price underneath and its
  name and a few words on what it does on the line below. Left and right browse (wrapping), LB and RB (Z and X on the keyboard) change
  category (Kitchen, Dining, Decor, Build, Extras, centred under the row; there is no
  "All"), E buys, F or / types in the search box at the bottom left. A search looks
  through every category, and picking a category ends it. A bought piece goes into the chef's hands
  and is paid for when it is put down; it stays in hand for another while there is money.
  The mouse works too: moving it over the room aims the piece in hand at the floor
  under the pointer (walking hands aim back to the chef), a left click puts it down or
  picks a piece up, and a right click drops it.
- **Building the room** (Build tab). Tiled floor and plank floor ($5 a tile), wall ($5 a
  length), door ($20) and archway ($15) are tools: they stay in hand while there is money.
  - *Floors* grow the room. New floor must touch floor already laid (a dragged
    rectangle is laid outward from the room) and stay on the lot (`Game.lot`, a `Lot` of 5x5-tile
    blocks; the default is 3 deep by 2 along the street, x -5..9, y -3..6, and bought blocks
    add to it): the street is on the right and the near edge stays put. The pavement
    and the guests' spawn and exit follow the lot's ends along the street; the door and board stay.
    Laying one kind over the other swaps it. The outer walls are never placed: any
    edge with floor on one side is a wall, so they move out as the floor grows, and
    the wall between the old room and the new floor comes down.
  - *Walls* divide the room: they go on an edge between two floors and are refused if
    they would cut a seat, a station or the chef off from the door.
  - *Doors and archways* go in any wall, outer ones included, so a door can be cut
    before the room behind it is floored. A door lets people through but blocks sight;
    an archway lets both through. One that nobody can use (bare ground or a piece of
    furniture on a side, or not reachable from the front door) is drawn grey under a
    yellow warning sign. Laying floor past a door in an outer wall merges the rooms and
    pays the door back.
  - *Placing:* E builds at the spot in front of the chef; holding E with a floor tool
    and walking keeps laying, so the chef can pave their way out. With the mouse, a left
    drag lays a rectangle of floor or a straight row of wall (the prompt shows the count
    and the cost), and a click adds a door or archway. Removing: X at the spot in front,
    or a right drag. Everything taken away is paid back in full. The floor inside the
    front door, floor under furniture or seats, and floor that would strand someone
    cannot be lifted.
  - The first room's fixtures (wall cabinets, jar shelf, kitchen sconce)
    stay only while the wall or floor they hang on does.
  - *Finishes:* two nicer floors (parquet $10 a tile, level 2; marble $20, level 3) and
    three wall finishes laid with the same drag as walls (sage paint $5 a length,
    level 1; striped paper $10, level 2; rose paper $20, level 3). One finish per wall
    edge, showing on both faces of a knee-high wall; papering over paint, laying floor
    that takes a wall down, or cutting a door through it pays the old finish back.
    Doorways cannot be papered. Plank, parquet and marble rooms all count as dining
    rooms (wainscot, windows, sconces).
  - *Rugs:* a woven rug ($25, Decor) covers 3 x 2 cells and is placed, turned, moved and
    sold like a fern. It lies flat, so anyone walks over it and a table can stand on
    it; picking up on a cell takes what stands there first, then the rug. Floor under a
    rug cannot be lifted. The first room starts with one under the middle table.
  - *Decor* (`sim/decor.gd`, `cheer_with_decor` in `game/main/decor.gd`) works like
    RollerCoaster Tycoon scenery: a flat joy bonus when a guest sits down, not joy per
    second. Each piece's "joy" in `Catalog.ITEMS` is scaled by how close it is to the
    seat: on it (the floor or rug under the seat) 100%, beside it (within a cell) 50%,
    in view (further, in sight, within 3 cells; a fern 2 + tier) 20%. Nobody sits on a
    wall or a fern, so a finish or fern gives at most half. Each kind counts once, at
    its best; kinds add up to a cap of 0.35. Values: parquet 0.1, marble 0.2, rug 0.15,
    paint 0.08, striped 0.14, rose 0.2, fern 0.2 (+0.1 a tier). A table on a rug on
    parquet with a fern beside it gets 0.35, about what a fern gave over a sitting
    before (0.015 a second). The guest thinks of the piece that gave most ("Such a cosy
    rug"). If the room changes while they sit they get the difference; building is only
    between days, so that cannot happen yet.
  - *More pieces and themed shops* (PRD 7, 13 November 2026): every catalog entry may
    carry a `"theme"` (`diner` or `seaside`; none: sold in both), and the shop and
    `pick_catalog` only offer the run's theme (`Catalog.sold_in`, `Catalog.search`).
    Twelve one-cell pieces: floor lamp ($30, level 2, joy 0.12, reach 1, lit at night),
    flower stand ($15, 0.1, reach 1), coat stand ($20, 0.06, reach 1, "Somewhere for my
    coat"), and for the diner a jukebox ($120, level 4, 0.25, reach 4, three tiers) and a
    gumball machine ($45, level 2, 0.15, reach 2); for the seaside an aquarium (as the
    jukebox), a potted palm (the seaside's fern; the fern is now diner only, and each
    theme's room starts with its own) and a ship's lantern (as the gumball machine). A
    decor piece's reach is data (`"reach"` in `Catalog.ITEMS`, one more a tier) read by
    `Decor.reach`; the fern is no longer a special case (3 + tier - 1). Each has a thought
    line and shows reach marks while carried. Dining (EPIC-85-T4): the shop sells single
    pieces, not sets: a Table ($20, one tile, one tier) and a Chair ($10, three tiers, with the booth seat as
    its upgrade). Tiles that touch edge to edge make one table of any shape; the chairs and booth seats beside
    it and facing it are its seats (`TableJoins.tables`, rebuilt by `GameTables.rebuild`, which sets each tile's
    `Station.seats`). A chair is not blocked (guests walk onto it) but its cell is reserved. A seat that faces no table tile can still be placed but is never used, and shows a red disc on the floor (also under a carried seat's ghost). The old sets
    (table for two, booth, table for four, counter stool) are gone from the shop; a lone guest sits at a
    chair at a one-tile table. An old save loads with each set turned into its pieces in the same place. Kitchen: a bin
    ($30, level 2) and a sink ($70, level 3), which are now catalog pieces like any other
    (every one can be sold; while there is none the shop sells one at any level), and a dish rack ($50, level 3, and now an essential, one stands in the kitchen at the start): it is where the clean plates are kept, eight at most; a sink with one
    beside it piles at 10 dishes, not 6. Each sink and bin has its own mess and sightline,
    and the "still dirty" note counts them ("2 sinks").
- **Keyboard, controller or touch** (`game/controls.gd`, `game/player_input.gd`). Each
  device is a source ("keys" for keyboard and mouse, "pad:<id>" per controller, "touch")
  seated to a player; with one chef every source is player one's. Whichever device a
  player used last is their mode, so they can switch at any moment; every hint (the corner line, the
  prompt's keycap, the build slip, the shop's key line, the receipt buttons) is reworded
  for it. Controller: left stick or d-pad walk, A use (and confirm the receipt and the end
  screen), B back, X sell or remove, Y shop (town book on the receipt), LB/RB turn,
  Start options; in the shop the stick and d-pad browse; on the desk the d-pad or right stick steps the highlight (a flick once, held repeats). Touch: a joystick bottom left;
  down the right a big Use button that names the action, and above it, by night, Shop,
  Drop or Done, Turn, Sell, or Erase (with a build tool, Erase makes drags take things
  away); a small Menu button for options. **Aiming** (asked for after the first
  playtest, 17 November 2026): Shift, LT, or the touch Aim button beside Use,
  held, plants the chef (RT is **Reach**, below); the move input only turns them. At night they may face a
  diagonal too (`Player.aim_dir`, a 45 degree slice each), so W alone faces the cell
  straight up the screen and all eight cells around can be picked up or built on without
  a step; in service the station turned to wins over a nearer one. **Reach** (held: Left Alt, Cmd on a Mac, RT, or
  the touch Reach button) is the high layer: E alone is always what stands below (till, tool, counter,
  bin, sink), Reach+E always what hangs above (wall shelf, cabinet); a second keycap chip
  "Alt + E: Take cheese" shows while something hangs there, and the Reach button on touch only then.
  Reach and Aim are followed from key events, not polled: a lost key-up (the Mac screenshot shortcut takes Cmd's) is cleared by the next event that says the modifier is up, or by the window losing focus. In service, Esc (or touch Back) opens the pause card even with a cup or plate in hand (it stays there); it still cancels a prep minigame or throws away a held bill slip first. A controller's B never opens it, in service or build; Start does.
  A tall fridge (tall fridge, freezer, glass fridge) has two levels: E takes the lower kind (the
  first box), Reach+E the upper (the second), each putting back or swapping per level; the chip
  and the touch button show only when it holds two kinds, and a third kind on a glass fridge still
  comes by the swap. Taps on the room work as clicks (pick a guest,
  place a piece, drag floors), and a touch on a control never reaches the room. Keys,
  pad buttons and touch buttons all become the same actions (use, back, turn, sell,
  shop, town, options, confirm, search and the four browse directions), sent to the
  game as `act(player, action)`, so there is one set of rules; held actions (hold Use to
  keep laying floor) and movement are read per player. The options screen works from the keys and the pad: up and down (d-pad,
  arrows or the stick) choose a row (the tabs, each slider, the switch, Done), left and
  right turn a slider a tenth or switch tabs, A, E or Enter presses, B, Esc or Start
  closes. The chosen row gets an ink frame with a coral pointer, for keys and pad only.
  On touch the frame and key line go, buttons and slider grabbers grow to thumb size, and
  only the Menu button stays over the card. The chef cannot walk while it is open.
- **Reach marks.** While a piece with a reach is carried (a decor piece: its own reach, a fern 2 + tier cells; the bin:
  5; a fine floor, paint, wallpaper or a rug: `Decor.VIEW_RANGE`, 3), every seat gets a
  mark for the share of the piece's joy it would get, worked out by the same sight rule
  the decor bonus uses (`Decor.nearest` and `Decor.share`), so the marks are always true:
  a white-rimmed green square on it (all its joy: the seat is on this floor or rug), a
  big green disc beside it (half), a small pale green disc in view (a fifth), red if not
  reached (out of range or behind a partition). A seat whose decor joy is already at
  `Decor.CAP` gets a white "full" tick: more decor adds nothing there. The fern and the
  bin wash the floor with a pale square for their reach and a brighter 3 x 3 for the
  cells beside; a rug washes `VIEW_RANGE` round its six cells. Floors and finishes have
  no square, only the seat marks. A floor drag marks the whole rectangle; a paint or
  paper drag the whole wall run, each face cheering only its own side. Green means
  "reached", so for the bin green is the bad news. One gap: a floor dragged out past the
  room's edge takes that outer wall down once laid, but the marks are worked out with the
  wall still up, so a seat that would then see the new floor shows red.
  Stoves (seen from 7 cells) are not marked.
- **The door card.** An OPEN / CLOSED card hangs on a string in the doorway. In the build
  phase, E at the doorway flips it to OPEN and starts the day (there is no button). From
  halfway through the day (`CLOSE_EARLY_FROM`), E at the doorway flips it to CLOSED: no
  more arrivals, and guests already here (queue included) are served as usual. The halfway
  rule stops a day being skipped outright; it is a guess and easy to change.
- **Move, turn, sell.** With nothing in hand, clicking a piece in the room picks it up
  (it keeps whatever is on it). Click to put it down for free, R to turn it a quarter
  turn (a turned chair faces another table tile and seats there), right-click or Esc to put it
  back; a piece still carried when the day opens goes back too. Sell (button or X)
  refunds half the catalog price, except same-night returns: whatever was paid for a
  piece since the last day ended (buying it, or an upgrade step) comes back in full if
  it is sold before the door opens (`spent_tonight` in `game/main/placing.gd`). Every piece can be moved and
  sold, the start's fixtures and the last of anything included.
  Player-built partitions move and sell the same way; the entrance wall does not.
- **Upgrade trees (PRD 8.3).** Nothing is upgraded in the shop. At night, pick a piece
  up and open the shop (Tab, Y, the Shop button): with a piece in hand the shop shows its
  upgrade tree instead, on blue blueprint paper (`game/tree_screen.gd`; rules in
  `sim/upgrades.gd`, data in `Kitchen.NODES`). The held piece sits on the left; an
  efficient step runs straight on along its row, a specialist forks to a new row below.
  Branches off the paper end in an arrow and the view scrolls to the choice (stick,
  arrows, wheel or drag). Each node shows its piece, its jobs as tool icons with a
  quality pip (ring: stand-in, dot: own job, dot and plus: better, star: specialist,
  star in a ring: plays itself), storage slots, and the step's price (the new price less
  the old). Only a child of the held piece can be bought; it is paid at once and the
  piece turns into it, still in hand. A piece with no tree (sink, bin) says so and the
  shop stays shut; a new, unpaid piece in hand opens the shop as before. Trees: the
  board, stove, soda fountain, wine barrel and the counter (double, long counter;
  under-counter fridge, tall fridge, glass fridge; storage, 8.4, is above). Tiered
  catalog pieces (fern, palm, jukebox, aquarium, chair) get a short tree of
  their tiers, priced and levelled as before. The shop sells tier 1 and tree roots only:
  the fryer, pot and slicer are reached from the stove and board. Selling pays half the
  piece's whole price, as before. A counter bought into a double in its tree lifts off
  whole. A counter can no longer be put on a counter (refused as taken); the tree is the only way to a double counter. Only a double counter stacked by hand in an old save still comes apart one at a time.
  A fridge already owned, carried whole and put down on a bare under-counter fridge (wall above clear, no tool on it) merges with it into a tall fridge, free, in the target's place and facing; undo is cleared and the tall fridge never comes apart: it can only be sold. A fridge new from the shop still cannot go on a fridge.
- **Quality is difficulty (PRD 8.3).** The tools' three tiers are gone; each tool does
  its jobs at a quality from its tree node, and the minigames read it (`Prep`): 1.0
  plays as before; a stand-in (0.6) has a narrower chop notch and faster marker, less
  time to slice and less slack, a narrower pour band and a faster cup, and a grill or
  fry window and slide to burnt 0.6 as long; a specialist (1.6) the reverse; a pot boils
  in `BOIL_TIME / q`. Stand-ins work: a board slices, a slicer chops, and the
  hob (the starting stove, T-117) grills, fries and boils at base in its own pan, never
  turning into a fryer or pot, though each job keeps its own minigame there (fried food is
  taken off in the window and drains before pick-up, as from a fryer; boiling uses the pot's ring); its upgrades each keep one job (char grill, fryer, stock
  pot) at the specialist's quality and refuse the others. The menu counts them as tools. The auto slicer plays itself: always good, no burst.
  `REGULARS_DEMO=tree`, `tree_stove`, `tree_counter`, `tree_fern`, `upgraded`.
- **New jobs (PRD 8.6).** Five more jobs, each a specialist branch of an existing tree
  with a short press minigame (`Prep`, `PrepWidget`): grate (grater off the slicer, then
  the rotary grater; hold to rub, keep the speed in the green), saw (bread knife off the
  board; press at the end of each stroke), juice (juicer off the bread knife; hold to
  press a half, let go in the green, three halves), blend (blender off the juicer; pulse
  without rocking the lid off) and steam (steamer off the stock pot; lift the lid while
  the gauge is green). Two more dispensers: the coffee machine off the soda fountain and
  the beer tap off the wine barrel; the two-tap fountain adds cola, the wine rack red
  wine. New kinds, diner: grated cheese (id `shredded_cheese`, from the cheese box), sourdough, steamed corn (from the corn box),
  ice cream (frozen: freezer only), orange juice, milkshake (from the ice cream box),
  cola, coffee. Seaside: breadcrumbs (a coating: bread to taste, never wraps; makes a
  breaded fillet), crusty loaf, mussels (chilled), lemonade (from the lemon box), fruit
  smoothie, red wine, ale. A made-from kind needs no box of its own. Stand-ins: a grater
  slices, a bread knife chops, a blender juices. `REGULARS_DEMO=jobs`, `tree_cut`,
  `prep_grate`, `prep_saw`, `prep_juice`, `prep_blend`, `prep_steam`.
- **Art pass (PRD 8.7).** Every PRD 8 visual checked in both themes (`counters`,
  `storage`, `pantry`, `wall`, `wall_build`, the tree demos, `upgraded`, `jobs`, the new
  prep demos). Changes: a juiced or blended drink's box is a crate of its fruit, not a
  dispenser; the rotary grater's crank is bigger; a tool's tree card is framed closer;
  `jobs` shows all eight new tools with the chef stood clear. Details in the style
  guide's "As built".
- **Floor dirt (PRD 9).** Dirt on the floor, apart from the plates, sink and bin. Each
  floor cell holds a level from 0 to 4 (a few drops, a puddle, a big puddle, the whole
  cell); a level landing on a full cell overflows to a neighbour, under furniture too.
  Rules in `sim/floor_mess.gd`, the room side in `game/floor_dirt.gd`; all tunable.
  - *Where it comes from.* Each prep may drop grease on the chef's cell or one beside
    the station (a chance per tool, x2 for a bad play, x0.5 for a good one, x the tool's
    tree `mess`, x0.3 under a hood, x0.15 under an extractor). A guest finishing a meal
    may drop mess within two cells of the seat (0.15, x2 for a messy townsperson, x1.5 for
    a fried or meat dish, more when fed up).
  - *Feet.* Stepping off a level 3 or 4 cell sometimes (about one step in ten) carries a level onto the next one, with footprints; lighter dirt stays put.
    Speed on a cell by level: 1, 0.9, 0.8, 0.65, 0.5. Guests see dirty cells (sight
    disgust by level: levels 1 and 2 are nearly harmless, level 3 bites (sight 0.075 plus smell
    0.015 a second, so about 5 s to Disgusted for an average guest), level 4 0.12 + 0.03; through `GuestMood`'s sightlines) and smell level 3 and 4 within
    two cells, seen or not; the critic notices it in their thoughts.
  - *Slipping (9.3).* Stepping onto a level 4 cell: a 25% chance for a guest, 15% for a
    chef. A guest down loses patience and joy and every guest within a cell who saw it
    a little. A chef pressing E beside them helps them up in 1 s; a free guest nearby
    walks over and takes 6 s; alone they get up after 20 s (a chef after 4), angrier.
    On getting up a guest may walk out: 90% for one who hates the place, 10% for one
    who loves it.
  - *Cleaning tools (9.4).* A mop bucket comes with a mop (a level a press, dirty after
    4); a sponge is a hand tool bought in the Tools tab, kept on a wall shelf or in a wall cabinet or set on a counter, pass or sink, drawn centred (fast, dirty after 2); a stored tool makes its cell count as holding cleaning things (no food there). Hold E on a dirty cell
    with the tool in hand; with bare hands, hold E to scrub (a level every 1.8 s, slower
    than any tool; owner's review). Every dirty cell sends dusty motes up to about 1.8 m,
    more the dirtier it is, so dirt behind a counter or under a table shows from above.
    A dirty tool spreads dirt to a cell beside instead of clearing
    it; rinse it at its bucket or a sink. Tools left lying about, and the robot sweeper,
    count as level 2 underfoot. Dirt under furniture can't be reached until the piece is
    moved at night. The robot sweeper (a dock) drifts to the nearest dirt at 0.7 m/s and
    clears a level every 3 s. Rules in `sim/clean_tools.gd`, the scene in
    `game/clean_kit.gd`.
  - *One cleaning tree (owner's review of night zero).* Night zero sets a sponge on the
    starter sink. The shelf or cabinet that keeps a small tool offers its tools and the **mop bucket** ($20
    step): the tool comes off the shelf and a bucket with its mop is in hand. The bucket
    branches into the mops below or a **liquid in its pail**: Floor cleaner (a whole cell
    a press, dirty after 4) and then Strong cleaner (never dirty). The mop bucket is no
    longer sold on its own. *Parked:* the tile-laid treatments below
    (`Treatments.ON_SALE` is false), so no treatment box is sold.
  - *Trees (9.5).* Mop bucket: sponge-head mop (dirty after 6), flat mop (a whole cell a
    press, dirty after 8), floor scrubber (push it: clears every cell walked over, never
    dirty, slow to walk); or the wringer bucket (never dirty), then the robot's dock.
    Sponge: scourer (dirty after 4); or the grease scraper (kitchen grease only, a whole
    cell, never dirty); or the spill kit (a covered cell to a puddle, three times a day,
    faster help up). Hood: extractor (less grease, and kitchen grease smells a cell less
    far).
  - *Treatments (9.5).* Boxes from a storage card's Ingredients tab, kept in storage (never with food, never
    in a fridge), laid a cell at a time with the floor drag at night and re-laid every
    night for their price a cell, paid at the door with the stock. Floor cleaner ($3:
    dirt mops off in one press), strong cleaner ($5: and feet don't track it off), primer
    ($6: 40% of spills don't land), sealing primer ($10: 60%), floor finish ($8: x1.1
    speed, a little joy, dirt shows x1.25), high gloss ($15: x1.2, more joy, x1.5). The
    turn key with a laying tool in hand switches one off. Rules in `sim/treatments.gd`.
  - *Demos:* `dirt`, `slip`, `mop`, `robot`, `mop_night`, `mop_line`, `treat`,
    `treat_day`, `tree_box`, `tree_food_box`, `tree_bucket`, `tree_sponge` (see `CLAUDE.md`).
- **Art pass (PRD 9.6).** Every PRD 9 visual checked in both themes. Changes: each mop
  on the bucket's tree has its own head (it all drew as the plain mop before), a mop
  stands head up in its bucket so its kind and dirt show, the wringer bucket has a coral
  press, the extractor its own fan box, and every tool on the trees draws in the chef's
  hands. Details in the style guide's "As built".
- **Staff (PRD 10).** Townspeople hired to work in the restaurant. Rules in
  `sim/staff.gd` (posts, CVs, wages, satisfaction, the week), `sim/jobs.gd` (`JobBoard`,
  the task board) and `sim/helper_work.gd` (how a helper does each task); the room side
  is `game/crew.gd` (with `game/crew/`) and `game/helper.gd`, the screen `game/desk_screen.gd` (with `game/desk/`). All numbers
  are named constants, all tunable.
  - *Tolerances (10.1).* Everyone has a tolerance for food, service and clean, 1 to 5
    (two dice averaged, so middling is common; low means they care). It scales the
    topic's effect on a guest from x1.6 at 1 to x0.4 at 5 (3 is today's guest): food the
    joy from the food, service how fast patience drains, clean how fast disgust rises.
    After a strong reaction the guest card shows a hint ("Hates to wait", "Doesn't mind a
    mess"), never a number. Skill in a kind of duty is 6 minus the tolerance.
  - *Dishes already made.* A finished or part-built plate or cup nobody has claimed (made
    early by the chef) goes to the oldest order whose line it fits: a finished one is simply
    carried, a part-built one is only topped up with what it lacks. One that fits no order
    stays where it is and is never cleared away as a leftover. Plates in someone's hands are
    left alone.
  - *Dishes made ahead.* With no real order's food to make, cooks build whole dishes from
    tonight's menu (the one with the fewest finished plates waiting) through the usual fetch,
    prep and plating steps, as orders of no guest (`CrewAhead`); they rank below every real
    order's task (`JobBoard.URGENCY.ahead`). Started only while free counters minus two
    exceed the dishes started and not yet set down, so two counters stay bare. A finished one
    is untagged (-1), and the next guest who orders it is given it.
  - *The desk (10.3).* $40 in the shop's Kitchen tab. Each desk holds one open post or
    one hire. A post has a name, its duties (ticked under Cooking, Serving and Cleaning:
    one duty per tool line in the room: Hob, Chopping board, Soda fountain, Till, Bin, Sink,
    Mop bucket and so on, where a line covers its efficient steps, so the Hob covers the
    range; plus the fixed take orders, serve tables and clear tables. No duty offers a
    discount, and a hire given a tool works out the rest from the menu and the orders), breaks a day (0 to 3) and days off
    a week (0 to 2). Each night everyone not employed and not staying away may apply:
    chance 0.6 x fit x how much they like the place, at most four new CVs a night. Fit
    is their skill over the post's kinds, less a penalty per duty in a kind they are
    weak at (1 or 2 stars). Applicants wait in a line outside the door; their CVs (face,
    three skills, overall rating, ask, post) go on the desk as a list to scroll, every
    CV at once (owner's review). On a pad the d-pad or right stick walks the pile
    CV by CV and reaches Dismiss, Haggle and Hire only after the last; A on a CV
    chooses it and jumps to its Hire button. Swipe any one right (or Hire the chosen one) at the ask,
    left to dismiss; an unread CV waits. Haggle offers less: the
    chance they accept falls 0.3 for every 10% under the ask, less with low
    satisfaction; after two refused counters they take the last offer (satisfaction 0.5
    or more) or walk.
  - *Pay and satisfaction (10.4).* Ask = $5 x rating + each duty's weight (mop 4,
    sponge 2, hob 4, board 2 ...). Wages are paid as the door opens, days off
    included, as a STAFF line on the restock note and the receipt. When the money cannot
    cover every wage, the owner is asked who goes unpaid (a card on Open up, pre-ticked
    in hiring order, which is only the default); Open up works once the unticked wages
    fit. An unpaid wage is not owed later: they lose 0.4 satisfaction
    instead. Satisfaction (0 to 1) closes 35% of the gap to its target each night: 0.6
    when paid what the duties are worth to them (a duty in a weak kind counts double),
    +0.05 a break, +0.1 a day off. In the day it drops with their own tolerances at work
    (a clean-sensitive helper near dirt) and 0.05 a slip. Below 0.5 they are slower (up
    to x1.6) and make mistakes (up to 30% of tasks, 30% of those on purpose): burnt
    food, a dropped tray, dirt left behind. Three nights at the bottom fifth and they
    quit. Words on the list: Happy, Content, So-so, Unhappy, Fed up. A satisfied hire
    (above 0.6) may come in to eat on a day off; otherwise staff stop coming as guests.
  - *Managing (10.4).* The staff list shows each hire's face, post, wage, duties, the
    five-day week (days off crossed, chosen at the start of each week), satisfaction and
    skills. Ticking a new duty: they accept with a chance from their satisfaction after
    it, or name a raise (approve, haggle, withdraw the duty, or deny and they quit).
    Removing a duty, adding a break or a day off is free and pleases them. No pay cuts.
    Firing pays a day's wage as severance (their opinion -0.1) or nothing (-0.3, and
    their friends hear half of it). Skill grows 0.02 per task done in its kind.
  - *In service (10.5, 10.6).* Hires walk in as the door opens and leave as it closes;
    the build phase is the chefs' alone. Five times a second the board is rebuilt from
    the room: an ingredient a ticket lacks (fetch, then prep at its tool), food to plate up
    once an order's food is all made, plates to carry, leftover plates to tidy, a table to order or clear, any dirt (level 1 last),
    someone fallen, dishes in the sink, a full bin, burnt food to scrap. Each
    free helper takes the task their duties allow (a fetch goes to the line of the tool it
    delivers to, and to any cook when it needs none; tidy and scrap are open to any cooking
    duty; plate up needs the Plate up duty (below); bill needs the till, carry serve tables, wash the sink, bin the
    bin; help up is open to everyone) that is most urgent for the walk (an
    urgency point is worth four cells; help up 6,
    carry 5, plate up 4, scrap 3.8, prep 3.5, fetch and order 3, clear 2, wash
    and bin 1.5, dirt 1 plus 0.5 a level; waiting adds urgency) and reserves it. A chef
    doing a task takes it over, and the helper moves on. No minigames: a prep rolls
    good, plain or bad from skill, the tool's tree quality and satisfaction; a bad roll
    drops grease. They walk at 3 m/s plus 0.3 a star (a chef walks 4.4) and work slower
    at fewer stars. Breaks (8 s each, at even points through the day, so equal counts
    break together) and idle time are spent by a desk; two free helpers within two
    cells chat (speech bubbles) and their satisfaction moves 5% of the gap a second
    toward each other's. They slip and are helped up like anyone. Nothing is steered in
    service: everything is set at the desks.
  - *The all-staff run (10.7).* A busy day 8 run by five helpers with no chef, in a
    kitchen with every tool, the cleaning trees and the floor treated, in both themes
    (`staff_only` and `test_all_staff.gd`, which fails if any ticket, table or chore
    sits unchanged for 120 s). What it changed: kinds made from another's stock
    (lemonade, milkshake, steamed corn) are fetched as their source and worked at their
    tool, and Prepared boxes go straight to the ticket; food is
    made and combined loose on the worktops (a bun on a cooked patty), never for more
    tickets than there are free worktops (the oldest waiting ticket always goes ahead), and
    plated at the end: *Plate up* is its own duty (stored id `assemble`), tied to the dish
    rack and cup stack and listed under both Cooking and Serving, so a chef or a server can
    be given it. Once an order's food is all made, a *plate_up* task puts a plate from the
    rack under each loose dish (as the player's "Plate it"); a jam of loose food that fills
    every worktop is plated early to free room. With nobody on Plate up nothing is plated:
    the food waits loose for the player's "Plate it". A drink is cupped at pour time (a
    drink cannot stand loose): it is poured into a cup from the cup stack at its dispenser,
    under the dispenser's own duty, and the filled cup is a finished dish; a drinks-only
    order needs no plater; finished
    plates for the same table are carried two at a time (helpers do not use trays); a
    plate set out for an order served from elsewhere goes to another ticket's same item,
    else a *tidy* task scrapes it and puts it back on its stack; a new *scrap* task bins burnt food on a tool, done by
    whoever works that tool, and a cook finishes what is on the heat before a break;
    fetchers leave raw food on the press tool itself; for dirt, the scraper takes grease
    only and the spill kit level 4 only, helpers wipe with the room's tool (the flat mop
    a whole cell a press) and floor cleaner's one press counts; the cleaning trees bring
    their line's duty to the desk (flat mop and wringer bucket: mop; scourer: sponge;
    tools kept on shelves counted); food is never set down on treatment boxes or a tall fridge.
  - *Demos:* `tolerance`, `desk_line`, `desk_post`, `desk_cvs`, `desk_haggle`,
    `desk_staff`, `desk_raise`, `desk_fire`, `desk_restock`, `desk_wages`, `helpers`,
    `helpers_break`, `helpers_slip`, `helpers_home`, `staff_only` (see `CLAUDE.md`).
  - *Going home (T-123).* At nightfall nobody takes a new task and breaks end. A helper on a
    cleaning task (dirt, wash, bin) or clearing a table finishes it; any other task is let go.
    Then they stand at an open cell beside the nearest desk for about a second, pick up a small
    bag, and walk through the door and down the pavement to the exit at their normal pace, and are
    removed there (with no desk they walk straight out). Opening the door, closing down or
    restarting removes anyone still on the way out.
- **Art pass (PRD 10.8).** Every PRD 10 visual checked in both themes; nothing needed
  redrawing. Two demos added: `desk_fire` and `helpers_slip`. Hires keep their own look
  with a white apron rather than sheet 5's role uniforms. Details in the style guide's
  "As built".
- **Tier effects:** a fern that gives more and is seen from further, a tier 2+ chair gives seated guests
  +0.05 joy per tier (a booth seat adds `BOOTH_DELIGHT`). Counters and partitions gain nothing but looks.
- **Seating branches (`sim/seating.gd`).** A chair or table is on the Fast or Comfortable branch (Booth seat is
  Comfortable step 3). Per step, Fast: eating x0.9, ordering x0.9, tips x0.95, anger and disgust x1.1 (no joy).
  Comfortable: eating x1.1, ordering x1.1, tips x1.05, anger and disgust x0.9, +0.05 joy (the chair's only). A chair and its table
  multiply, then are capped: eating 0.6-1.5, ordering 0.5-1.6, tips 0.8-1.3, tolerance 0.7-1.4. The tolerance
  factor is `GuestMood.seat_tolerance` (service and clean only), the tip factor `seat_tip`.
- **Menu reading.** Before calling the chef a guest reads the menu: `clamp(1 + 0.5 x items, 0, 6)` seconds, times
  an order scale (the product of ordering modifiers from any upgrade tree, held to 0.5-1.6). Patience does not
  drain while reading.
- **Guest card.** Click a guest during service to see their standing, visit number, the
  four meters and their last six thoughts. It follows them live and closes when they go.
- **Sightlines.** A guest is disgusted only by what they can see; a partition hides it.
  Every source follows one rule (`GuestMood.gross_rate`): it starts small, doubles on a
  fixed beat and tops out. Rates per second, in `GROSS` in `game/main.gd`:

  | Source | Starts | Doubles every | Tops out | Ages from |
  | --- | --- | --- | --- | --- |
  | Used plate on a table | 0.002 | 20 s | 0.06 | when the plate was left |
  | Burning food on a stove | 0.01 | 5 s | 0.06 | when it burnt |
  | The bin (within 5 cells) | 0.004 | 25 s | 0.02 | when this guest first saw it |
  | Overflowing bin (any distance) | 0.008 | 8 s | 0.06 | when it overflowed (replaces the line above) |
  | Sink piled with 3+ plates | 0.003 | 20 s | 0.04 | when it piled up |
  | Chef carrying rubbish | 0.05 | 1.5 s | 0.4 | when this guest first saw it |

  Below 0.005 a second a guest has not noticed: no thought, and it does not spoil the
  view. A guest who can see a working stove and nothing they have noticed gains joy
  (0.01 a second).
- **Groups.** Guests arrive in groups of friends, never with strangers. The biggest
  group is the most seats any one table has, up to `Town.MAX_PARTY` (12; the starting room: 2). Small
  groups (up to `Town.SMALL_PARTY`, 4) are the norm; bigger ones are rare, grow with the days, and wait
  longer (`PARTY_PATIENCE_STEP`, 8% more patience per guest beyond 4). A group queues together, takes
  a whole empty table (the smallest that fits, then the fewest tiles) and shares it with nobody, so a lone
  guest has a table to themselves. If one of a group runs out of patience, those still
  waiting leave with them and it counts as one walkout; each of them holds a grudge.
- **The line at the door.** Guests walk down the street from beyond the end of the
  line and wait in single file along the wall, 0.8 m apart, starting a step up from
  the doorway so people leaving can pass; a long line runs on up the street. Each has
  their own place and the line steps up as the front goes in. Friends arrive in single
  file. Walkers stay on the grid but stop for someone just ahead going their way (for a
  second at most) and step round anyone else, so nobody walks through anybody. Guests
  walking out of the line go one after another, onto the outer half of the pavement.
- **Reaching stations.** E uses the nearest station within 1.3 m that has something to
  do, with a small preference for the one the chef faces and for serving over putting
  down. A table also counts as near when one of its seated guests is.
- **Regulars.** Three good visits in a row (satisfaction above 0.3) make someone a
  regular: they arrive with +0.1 joy and tip 25% more. A poor visit resets the streak.
  The town book shows "Regular, N in a row".
- **Grudges.** A guest who walks out stays away for the next two days (the town book
  counts them down), then returns sore: 0.75 patience, -0.1 joy. A good visit forgives
  (+0.1 affinity on top of the usual). Each further walkout adds two more days away.
  Guests holding a grudge are not used to top up a thin crowd.
- **Flyers.** In the shop's Extras tab, $15 buys +25% visit chance for everyone tomorrow. One
  batch a night. 
- **The line decides.** There is no cap on the line. A party reaching its end rolls once to join:
  `QueueChoice.join_chance` = clamp(1 - groups_ahead x `PER_GROUP_DROP` x (1 - `AFFINITY_WEIGHT` x like),
  `FLOOR`, 1), where groups_ahead counts parties, and like is the party's mean affinity plus the
  critic's visit boost, -1..1. An empty line always joins; strangers are put off well before
  regulars. A party that declines reads the line, says "Line's too long" and walks on, like
  "No table": no affinity change, no grudge, no warning to friends. The critic always joins.
- **Mood drives pay and stay.** When the food reaches the table the guest's comfort is
  read once and kept: `0.6 joy + 0.4 patience - felt disgust`, 0 to 1 (savour is left
  out: comfort is about the room and the service). It scales the bill from x0.90 to
  x1.25 ("they ordered extras"), rounded, at least $1, and the eating time from x0.80 to
  x1.50 (5 s base). So a cosy room earns more per guest but turns tables slower. Order on
  the bill: base price, mood scale, then half price or a free meal; the tip is on the
  final bill, XP is unchanged. A guest who expects a deal is let down whenever they had
  no deal, whatever the scaled bill. At 0.75 and up they think "I could stay here all
  day" (or a variant); at 0.3 and under, "Let's eat and go". The guest card shows
  "Paying $N" once served, with "ordered extras" or "in a hurry". All in `GuestMood`
  (`comfort`, `bill_scale`, `stay_scale`, `pay_for`). `REGULARS_DEMO=mood`. Comfort does
  not change how much mess a guest leaves.
- **Paying the bill** (PRD 11, `sim/bill.gd`). Every table is three trips: order, serve,
  pay. The last bite leaves the dirty plates and cups on the table and the guest sits back to chat
  for 3 s (`Guest.CHAT_TIME`; speech bubbles with company, none alone), then waits for
  the bill (`to_pay`). When everyone at the table who ordered has finished chatting, the
  table is ready to pay: one bill per table, paid by the whole party. Their patience runs
  again, at 1.5x the table's (`GuestMood.PAY_PATIENCE_SCALE`) at the till, and 3.5x slower again while still seated (`GuestMood.PAY_TABLE_SLOWER`), with a grace: on the first (seated) wait, patience is raised so that they wait at least `GuestMood.PAY_GRACE` (35 s) whatever was left from waiting for food. Every payer's bar shows the party's lowest patience
  (`GamePaying.pay_patience`), so no bar reads full while someone is about to give up; the
  corner line names the guest who did. While a chef, or a helper
  with the `till` duty, can see the table (`Grid.has_los`, checked every half
  second), one guest waves with the bill bubble (a torn-edged slip with a coin) and a soft
  bell rings once. After 42 s ready with no slip printed for them (`TILL_AFTER`), the one
  who called (else the first) stands and queues at the till, on the room side of the
  pass, bubble always up; the line follows the till if the pass moves. A chef facing the
  till with empty hands (and nothing on that counter top) gets "Write the bill" (holding a slip with nobody queued at the till, "Write a new bill": the screen opens filled in from the slip, Print replaces it, Esc keeps it): the
  bill screen, a small paper slip at the top right that leaves the room undimmed (the other chef keeps playing), with a read-only line of the waiting tables by number and party
  size (at the till marked; there is no table to pick, the slip is for the table it is
  handed to), then tonight's menu by course with a count beside each (E or click adds, Backspace, X
  or right click takes off), then Print. The slip itself never shows what the table had;
  the order column does: once a guest's whole order is served their ticket leaves the open
  rail and their table's order is kept on the side, below the open tickets, as one card
  per table ("Table N", Served, the faces of who sat there, then "2 x Burger" per item)
  until the party leaves (`GamePaying.served_at`). `REGULARS_DEMO=served`. The slip is held like a plate; Esc (B)
  or the bin throws it away, and a slip is thrown away once nobody is waiting to pay. At the
  till a slip goes to the first queued guest whose order it matches, else the front one. At the
  table (or at the till, for the guest queued there) the chef holds E for 1 s
  (`HAND_TIME`) with a fill bar over the table, cancelled by letting go or walking off.
  Exactly right (`Bill.check`), each guest who ordered pays what `finish_meal` paid
  before (mood scale, half price or free meal, tip, sale, visit, gossip, coin) and the
  party leaves, the company with them. Wrong, they refuse it and say why in the thought
  log and the corner line ("We never had the fries", "You forgot my soda"), each loses 0.1 joy and they keep waiting. A party whose patience runs out
  waiting to pay leaves without paying: no money, an opinion drop half a walkout's
  (`Town.left_unpaid`, filed under speed, friends hear it), `Ledger.today.unpaid_bills`,
  and an open-purse stamp on the receipt's LEFT UNPAID line. Not a strike. Tables can be
  cleared while the party chats or waits; the seat frees only when they go. Helpers
  (11.4): a `bill` task per ready table with no slip out (urgency 3.5, just above an
  order), duty `till` (service, on the Server post in the demos). The helper
  writes it at the till (always right, 2 s at five stars, slower with fewer), carries it
  and hands it over with the same bar; a chef can still write it first, and the helper
  lets it go. The guest card says "Waiting for the bill, Ns" (or "at the till").
  Decided defaults from the PRD: one bill per table, leaving unpaid is no strike, a
  wrong bill is refused (an undercharge too), a quick payment adds nothing to the tip.
  Departures: the PRD's "Q drops it" is Esc/B (there is no Q action); the eaten plates are
  not left in front of each guest, they are the table's dirty dishes. `REGULARS_DEMO=pay_call`,
  `pay_till`, `pay_bill`, `pay_hand`, `pay_wrong`, `pay_server`.
- **The critic** (PRD 2, `sim/critic.gd`). One townsperson, picked with the run's seed
  (`critic_idx`), eats as a critic every fifth day (5, 10, 15 ...). They always come,
  alone, at a time in the middle half of the day: no visit roll, no grudge, and the menu
  never turns them away (they order the best match). Closing the door before they arrive
  puts them off to the next day. They are served like anyone. Ratings, 1 to 5: speed
  from their patience as the last plate lands (5 at 0.85 and up, then 0.7, 0.5, 0.3), cleanliness
  from their disgust as they leave (5 if they noticed nothing, 4 below Ick, then 3, 2, 1
  at Ick, Disgusted, Revolted), food from the order's average quality mapped evenly onto
  1 to 5, variety from tonight's menu (a point per course with an item, one for a course
  of three or more, one for eight or more ingredients). Stars are the rounded mean; a
  walkout (out of patience or revolted) rates speed 1 and caps stars at 2 (food 1 if they
  never ate). Opinions by topic (`Town`): each person's affinity is the sum of five parts,
  `speed`, `clean`, `quality`, `variety` (each -0.25 to 0.25, the rest spilling into
  `other`) and `other`. Every change is filed after the usual clamp, so nothing moves
  until a review: disgust is `clean`, a visit is split by the satisfaction terms
  (patience `speed`, savour up to the order's quality `quality`, savour from liked
  ingredients `variety`, joy and the baseline `other`), finding nothing on the menu is
  `variety`, kindness, walkouts and forgiving are `other`; friends hear it under the
  same topic, but bad news only from walkouts, unpaid exits and disgust (disgusted or worse): finding nothing and so-so visits stay with the guest, and only those really bad visits make the receipt say "is warning people off" (cleared by a good visit). Good visits and praise still spread. The review, printed at the end of the day, replaces everyone's four topics
  with (rating - 3) x 0.1, leaves `other`, grudges and "never coming back" alone, and
  gives `roll_guests` an extra -0.25 to +0.25 for the next four days (stacks with flyers, which add a fixed `Town.FLYER_GUESTS` extra guests,
  replaced by the next review). The clipping (headline by stars, the four ratings with
  icons and pips, stars, a line confirming or contradicting the town's average on the
  topic with the biggest gap, the critic's name and peg) comes with the receipt. The
  first review names them; after that a quill marks them in the town book and on their
  guest card, and the town book can show the last clipping again. Before the reveal
  nothing marks them, but their own thoughts ("Making a note of that sink") are on the
  guest card. Written lines, picked by the simulation. `REGULARS_DEMO=critic`,
  `critic_bad`, `critic_known`, `critic_town`.
- End-of-day summary (with the TOWN RATING row), game-over screen (CLOSED DOWN, or FIVE STARS when the critic's review wins the run, offering Keep playing (endless mode: the same kitchen, staff and town, saved as `endless`) above Play again, which ends the run), both showing the town grade; best run and best won run saved to `user://regulars_best.json`.
- **Local co-op, chef 2** (PRD 4): two chefs, one restaurant, one wallet, on one screen.
  Everything a chef has is theirs (`Player`): position and what they carry, the build
  hand and its drag, mouse aim (the keyboard-and-mouse player only), the ghost and its
  no-go cross, the reach marks, the station cursor and prompt bubble. Every function that
  read `player` or `hand` takes a chef (chef 1 when none is named, for tests and demos).
  *Joining*: the first device used is player one's; Start on another controller (Enter
  on the keyboard while player one is on a pad) seats it as the next player and a chef
  walks in at the door with a bell, stars and "Chef 2 joined." Day, night or title;
  touch never joins. *Leaving*: hold Start a second, or unplug the controller. What
  they carry goes on the nearest free counter (or is lost), a moved piece goes back, a
  piece picked from the shop costs nothing since it was never paid for; if player one
  leaves, the other becomes player one and is dressed in coral. Seats last over a
  restart within a launch, not between runs. The last chef cannot leave: their controller, unplugged and plugged back in (same device id or a new one), resumes as Chef 1 with "Controller reconnected." and no join offer. *Together*: `act(1, ...)` is chef 2 only;
  two chefs at one station, the first Use wins. Chefs pass through each other. Two
  build hands and ghosts; a spot taken by one shows the other's cross; nobody can wall
  the other chef in (every chef's cell must stay reachable). *Shared*: the shop is
  whoever opened it (their chef stands still and what is bought goes into their hands;
  the other keeps moving and building, and their Shop says "Chef 1 is shopping"; a
  "Chef N is shopping" tag sits over the shop); Options, the guest card, the town book
  and flyers are anyone's. The receipt waits for every player's Confirm (Back takes it
  back), with a numbered tag per player ticked when ready; the door card, opening up or
  closing early, turns half way for the first chef (their tag ticked under the card,
  their bubble now says "Not ready") and all the way for the second. With one chef all
  of this is one press, as before. *Look*: each chef wears their trim; in co-op each
  station cursor is in its chef's trim with one corner tab per player number, and each
  prompt bubble starts with the player's numbered disc and shows their own device's
  button (a second bubble that would cover the first sits above it). *Hints*: one corner
  line per player (player one bottom left, two bottom right), numbered, in their own
  device's words, up through the first day and for 25 seconds after a join; a line too
  long for half the screen drops to its buttons. At night the build slip has a numbered
  row per chef. Answers to the PRD's open questions: chefs do not block each other; the
  day does not get harder with two; the other chef keeps building while the shop is
  open (the shop tray covers only the bottom of the room). *Paused*: the pause card has a Chefs section above Resume, one row per seat up to `MAX_CHEFS`: a filled row shows the chef's numbered disc, their device in words and (on a pad, with more than one chef) "Hold Start to leave"; an empty row shows a hollow ring and "Press Start on a controller to join", or "Controller ready: press Start to join as Chef N" once a stranger pad is plugged in or pressed. Controllers join and leave while paused as they do in play (the game stays paused, a leaver's chef walks out when play resumes); holding Start fills a ring round the disc over one second. `REGULARS_DEMO=pause_coop` (shoot at 3), `REGULARS_DEMO=coop`,
  `coop_build`, `coop_door`, `coop_ready`; add `REGULARS_INPUT=pad`.
  *Pad to pad*: once player one is on a pad, a different unseated pad no longer steers
  chef one or changes their device; only its Start does anything (joins). Pressing or
  pushing it shows "Press Start to join as Chef N" (once per few seconds per pad, never when
  the diner is full), as does plugging one in; the Options controls list on a pad says
  "Start on another controller: join". Keyboard and touch still switch player one freely.

Code map: `sim/` is pure logic with no scene dependencies (unit-tested with GUT).
`game/` is the scene layer. `tools/make_sfx.py` regenerates the placeholder sounds.

### Outside design review (18 November 2026)

The owner went through an outside review and decided each finding; these are now built.
Where an older paragraph above disagrees, this list wins.

- **Crowd** (`sim/town.gd`): each theme's town is forty named people (the fourteen drawn
  ones and a seeded pool, `Town.MORE_NAMES`; looks from the peg kit, `Peg.look_for`).
  Visit chance is 0.1 + 0.45 x affinity; flyers add `Town.FLYER_GUESTS` (2) extra guests after the floor top-up, never anyone with a grudge or gone, and a review +-0.1 at most.
  A thin day is topped up to `crowd_floor` = 2 + day / 2. The day is 75 s every day
  (95 and 85 s on days 1 and 2); later days are harder for the crowd, shorter patience,
  and bigger parties (more bring every friend; from day 8 a friend brings a friend).
  Repeat visits in a day were not needed with forty people.
- **Critic**: the same critic every fifth day. A review moves each topic 30% toward
  it (`Town.blend_topics`, `Critic.BLEND`) instead of replacing it, each review raises
  their speed steps a little (to +0.1), the food counts twice in the stars, and the
  variety rule is written on the review and the menu screen ("The critic likes a full
  menu"). Stars also move the reputation meter.
- **Wealth**: everyone has a means, 1 (poor) to 5 (rich), read like a tolerance. Each
  Dear item a guest orders costs happiness, 0.08 at middling means, x1.6 to x0.4; the
  card hints "Watches the pennies" / "Money's no object". Dear is no longer simply best.
- **One happiness score**: `GuestMood.satisfaction()` (savour, joy, patience, disgust,
  prices) is the one score; comfort is it out of its best (`HAPPY_FULL`), read after the
  first taste, and sets the bill scale and eating time; the same score sets the tip and
  the opinion. The town keeps its per-topic opinions, because the critic's review
  blends into each topic: one affinity plus a "known for" tag would lose that.
- **Prep pays**: perfect trays in a row make a streak ("Perfect! xN"): +10% tip a step
  (to +50%), and from three in a row the guest and friends think better of the cooking
  and the meter rises. The receipt counts perfect plates. The minigames are unchanged.
- **Cleaning**: the sponge is a counter tool: it is never put on the floor (E there says "The sponge goes on a counter."), but sits on a counter, pass or sink, and a helper's wash at a sink with a sponge on it or on a counter beside it takes half as long (`CleanTools.SPONGE_WASH`). A chef's Wash is a hold that brings one dish clean at a time, and is also twice as quick with a sponge there. Other hook tools still lie on the floor. A slip costs mood, never a strike. A dirty mop or sponge cleans at half
  pace with a red wear pip, never spreading dirt. Laying a floor treatment is free; its box is
  restocked each night for a flat fee like a food box, whatever the tiles (cleaner $2,
  strong cleaner $3, primer $3, sealing primer $5, finish $4, high gloss $6; switched
  off, not restocked), on the restock note with the food. Cleaning help comes only from hired
  staff; the shop's Extras sell Flyers alone. One Wash
  clears the whole sink.
- **Reputation** (`Ledger.reputation`): 0 to 100, starting at 50, carried over the
  nights. Walkouts -8, unpaid bills -3, unhappy guests -1.5, found nothing -0.5; happy
  guests +1, perfect streaks +0.5, reviews +-4 a star. The board's card shows it; the
  receipt shows it and the day's change. A bad day costs a good run about a third.
- **Paying**: a guest pays what the slip says, less any deal; how happy they are adds
  "extras" to the tip (or, in a hurry, takes from it). Half price and a free meal take a
  0.6 s hold at the table, so a stray E gives nothing away. Every hold shows the one
  bar (`Player.show_hold`).
- **Small fixes**: the door refusing for money names the dearest box, a dish off the
  menu or selling something; the receipt names a side or drink nobody ordered; staff
  CVs say Pace (not Overall); the staff list gives two or three reasons for a mood; staff
  chat no longer moves satisfaction and no mistake is on purpose; a co-op press that
  loses a tool says "Chef N has it".

## 2. Parked systems that already have code

These were built in the first prototype and then unhooked from the game to keep the slice
focused. The logic and tests still exist.

| System | Where | State |
| --- | --- | --- |
| Blueprint catalog | `sim/catalog.gd` | **Built**, see section 1. |
| Nightly crate, shelf upgrades | `Catalog.offer`, `shelve`, `collect_ready` | **Parked again by decision** (no blueprints from the sky, at least for now). Was hooked up briefly on this branch; logic and tests kept, nothing in the game calls them. |
| Walls on cell edges, line of sight, placement pathing | `sim/grid.gd` | **Built**, see section 1. Placement rules are `Grid.can_place_block` and `can_place_wall`. |
| Word of mouth between friends | `sim/town.gd` | **Built**, see section 1. |
| Kindness / discounts | `GuestMood.offer_discount` / `offer_comp`, `Town.record_kindness` / `paid_full_price` | **Built**, see section 1: half price, free meals, and guests who come to expect them. |
| Flyers (ad boost) | `Town.roll_guests(day, boost, extra)` | **Built**, see section 1. |

- **Bill screen**: consider filling the slip from the tickets if testers find writing
  the bill tedious.

Everything else in this table is back in the game. Not built: upgrading a piece already
placed. (Floors, walls and doors are built; ceilings are not planned.)

## 3. Guests (RollerCoaster Tycoon layer)

- **Four meters** per guest: patience, disgust, joy, savour. Final satisfaction =
  `0.35 savour + 0.3 joy + 0.2 patience - 0.5 disgust`. Tip = bill x satisfaction x 0.6.
- **Disgust stages** (built): disgust builds unseen and does nothing until a stage is
  reached. Ick (0.2): they wince, enjoy the visit less and tip less. Disgusted (0.45): they
  also tell their friends and think less of the place. Revolted (0.75): they also never
  come back. Each stage has its own icon over the head.
- **Thoughts**: short lines triggered by what they experience ("I just watched the chef
  carry rubbish past me"). The click-to-inspect guest card is built (section 1); it shows
  the last six thoughts, not the full history.
- **Sightlines**: built (section 1), including a dirty kitchen (piled sink, overflowing
  bin), with night cleaning: mess stays overnight and is cleaned in the build phase
  (section 1).
- **Word of mouth**: each guest has an affinity (-1..1) that sets their chance to visit.
  A visit moves it; 40% of the change spreads to their friends.
- **Built**: regulars with a visit streak, grudges (section 1).
- **Built**: groups arriving together (section 1).
- **Built**: stay length and bill driven by mood (section 1). Parked: a second round
  (dessert, second drink). **Built** (PRD 1, section 1): tastes (liked and disliked
  ingredients, never shown), ordering from the player's menu, walking on when nothing
  suits, order counts on the guest card and taste hints in thoughts and gossip.
  **Built** (PRD 2, section 1): reviews from the critic.
- **Discounts and comps** (built, section 1): half price, a free meal, and guests who
  come to expect a deal.

## 4. Building (Sims layer)

- **Nightly crate** (parked by decision): after each day, pick one of two blueprints.
  Place it, or shelve it for two days and it returns one tier higher (max tier 3).
- **Catalog** (built): buy furniture with money, gated by XP level. Starting list:
  partition wall $10, counter $15, fern $20, table $20 (level 1), chair $10 (level 1), stove $80 (level 3).
  Each piece fits one cell. Seating is built from pieces (EPIC-85-T4): a table is the Table tiles that touch,
  and it seats the chairs and booth seats beside it and facing it; a guest on a booth seat gets a small joy
  bump, "A booth! How cosy", and a chair's tier adds joy as the table's did. The old table for two, booth,
  table for four and counter stool were retired. *Built* (PRD 7): twelve more one-cell pieces and a
  shop that sells by theme (section 1, *More pieces and themed shops*). To add: more
  pieces after playtesting (a booth seating four over two cells needs multi-cell
  footprints), wall-mounted pieces, pictures on the cards.
- **Floors, walls, doors, archways** (built, section 1): `sim/floorplan.gd` holds the
  plan; `Scenery.build_room` draws it. Ceilings are not planned (the camera looks down).
- **Two currencies**: money (earned per day) and XP (10 per meal plus the tip; 100 per level).
- **Built**: moving, selling and rotating furniture (section 1).
- **Built**: outdoor seating. Tables, chairs and decor (not floors, walls, rugs, paint, doors or kitchen
  pieces) may stand on the two open pavement rows. Refused: the queue line (the wall-side column from the
  doorway up the street), the doorway, the menu board's cell, the kerb tile and the road. A piece must
  leave a path between both street ends, the door and the queue ("That would shut someone in"). An
  outdoor table is counted and seated like an indoor one; guests whose outer-lane step is taken step to
  the nearest open pavement cell.
- **Built**: a station counts as reachable from a diagonal cell unless walls close the corner, so a
  piece may fill its last orthogonal side ("That would shut someone in" only when nothing reaches it);
  helpers stand on a side first, on a diagonal cell only when no side is open.
- **Built**: floor and wall finishes that cheer seated guests, and movable rugs (section 1).
- **Built** (PRD 7): themes that change the catalog. **To add**: buying more lot.

## 5. Characters (Sims layer)

- **Character creator**: very simple. Name, skin, shirt, hat. Peg-person style.
- **Roster**: created characters can be played by other players or assigned as staff NPCs.
- **Staff jobs**: *built* (PRD 10) as hires with any mix of duties rather than fixed roles;
  see "Staff" in section 1.
- **Relationships** between your characters: friends hand off faster, rivals fumble.
- **No needs** for now.

## 6. Money (Tycoon layer)

- **Ledger screen**: income, tips, wages, spending, day-by-day history chart.
- **Investments**: flyers (built, section 1), loans, supplier stakes (cheaper or
  better ingredients), equipment leases.
- **Costs**: *built* (PRD 1): a nightly stock fee per stocked ingredient station
  (Prepared at 1.5x, Marinated at 1.3x), on the restock note and the receipt's STOCK line; prices come
  from ingredient worth and a cheap/fair/dear level. **To add**: wages, rent that rises
  with the location.
- **Starting money**: $150 on night zero, enough for one simple main with change
  (`Ledger.money`).

## 7. Run structure

- **Theme** chosen at the start of a run: *built* (PRD 7). After Play, a card offers the
  diner ("Burgers, fries and soda") and the seaside ("Fish, vegetables and white wine"),
  each with a swatch of its room; keys and pad move the title's ink frame, touch taps,
  Back returns. The choice holds for the run (a different theme reloads the scene so the
  room is built for it), the last one is remembered (`user://regulars_theme.cfg`) and
  chosen to start with, and starting over after a game over shows the card again (the
  title is still skipped). `REGULARS_THEME` stays as a developer switch that skips it.
  **Location** (the town's size and tastes) is not chosen: Dylan decided the picker
  chooses the theme only.
- **Menu growth**: *built* (PRD 1): the player writes the menu each night from the
  stations they own; new dishes need new ingredient and tool stations (grill, fry,
  boil, chop, slice, pour). Two themes have their content (diner, seaside); the theme
  is picked on the theme card at the start of a run (PRD 7).
- **Night zero**: *built*: the run opens with $150 and a starter kitchen (the first
  main's stove, fridge and boxes, and cups); the menu is the player's.
- **Local co-op**: *built* for two chefs (PRD 4, section 1); chefs 3 and 4 and online play are later.
- **Difficulty and goals**: *built*: a run starts with Easy, Medium or Hard (picked on a
  card after Play, remembered), and the difficulty sets the goals that win it (`Goals`).
  Easy: five stars from the critic. Medium: also serve 10 guests in one day
  ("Served today"). Hard: all of those and a reputation above 90%. A ticked goal
  stays ticked; build mode shows a goals card and the receipt stamps goals met that night.
  The won sheet names the difficulty (EASY, MEDIUM, HARD), lists the goals met, and
  reports DAYS TO WIN. The best win is kept per difficulty in `user://regulars_best.json`
  (`won_by`: points, tier, days; an old file's `won` counts as Easy), so a record is
  compared only with wins of the same difficulty.
- **Price pressure**: higher menu prices make every guest slightly less tolerant, richer
  guests most of all, so dear dishes need better standards.
- **Lose condition**: *built* (review, item 9): a rolling reputation meter, 0 to 100,
  that ends the run when it hits 0 (`Ledger.reputation`). Rent you must make each week
  is still an idea.

## 8. Art and audio

- **Art direction is settled.** See `docs/STYLE_GUIDE.md` (rules, resolved conflicts,
  palette) and the 27 images in `docs/art/`. Toy diorama: legless peg-people with floating
  mitten hands, bevelled painted-wood props, soft warm shadows, paper-and-wood interface.
- **The game now follows it.** The first art pass is done, all of it built in code:
  1. Palette roles, plum-warm soft shadows and 3 cm bevels on every box (`game/build.gd` and `game/build/`).
  2. Peg-people: one shared body, the eight faces, mitten hands with poses, and the kit
     (5 skins, 8 hair shapes, 6 hats, glasses, beard, 10 outfit colours, 4 patterns). All
     fourteen townsfolk have a look; the chef has the toque and player trim (`game/peg.gd`).
  3. Radial doneness dial, five patty looks, pan, tall burger, bitten burger, dirty plate.
  4. Every station rebuilt (sheets 8 and 10); room kit with full far walls, the 0.55 m
     cutaway, windows, wall art, sconces and table lamps (`game/scenery.gd`).
  5. Thought bubbles and four-frame cut-out effects (`game/icons.gd`, `game/fx.gd`).
  6. Paper-and-wood HUD: day plaque with sun dial, money tag, walkout punch-card, keycap
     prompt, end-of-day receipt on a clipboard, game-over menu card, icon tokens.
  7. Floating slab, plot, paved street with kerb furniture; the seaside pier theme as a
     re-skin (`REGULARS_THEME=seaside`).
- **Where it departs from the sheets** is listed in the style guide under "As built".
- **Still to do**
  - A Blender-built kit. Everything is generated in GDScript (bevelled boxes, lathed
    shapes, flat cut-out cards). `concept/concept_scene.py` shows the Blender toolchain
    works; swap pieces in where a sculpted model would beat the generated one (hair, hats,
    the fridge, the tree are the best candidates).
  - *Built* (PRD 7): a theme picker in the game, after Play on the title.
  - *Built* (PRD 10): hired staff, as townspeople in a work apron.
  - Co-op chefs 3 and 4 (trim colours exist),
    future dishes, awning and photo view (the floor lamp is built, PRD 7).
  - A bundled hand-lettered font (the HUD uses a rounded system font).
  - The open items: the real title screen composition, colour-blind support, the "Town
    Diner" subtitle.
- Sound effects are synthesised placeholders (`tools/make_sfx.py`). Later: real foley.
- Music is real: `Daytime` during service, `Nighttime` on the receipt and in the build
  phase, `Closed` once at game over, cross-faded. `Intro` loops on the title screen. The old synthesised `assets/sfx/music.wav` is no longer played. Later: music per theme.

## 9. Decisions (13 November 2026)

Not built yet, except where marked; this is the agreed direction for future sessions.

- **Order-taking is a step.** *Built (section 1)*, now with the menu. The chef walks to
  the table to take the order before cooking. For the menu below, `order_for(guest)` in
  `game/main/serving.gd` is the one place that picks a dish from the player's menu; the guest
  stores it (`Guest.order`), the bubble draws its icon and serving checks the dish in
  hand against it. A guest whose order is a dish not yet cooked just keeps waiting.
- **Recipes, ingredients and a menu the player designs.** Every dish is data: a recipe
  is a list of ingredients (burger: bun, patty, salad, cheese; salad: lettuce, tomato,
  onion). Each ingredient comes from a station in the room dedicated to it, so a
  bigger menu needs a bigger kitchen. Some ingredients can be upgraded to a Prepared box
  (prefab salad) that saves prep, or a Marinated one that lifts quality. The player picks which ingredient
  stations to stock and writes their own menu from what they can make (only
  cheeseburgers, say), and guests order from it. Every restaurant type has mains, a
  sides system and a drinks system: the diner is burgers, fries and soda; the seaside
  is fish, vegetables and white wine. This replaces the hard-coded burger flow
  (fridge, stove, plates). *Built (section 1, PRD 1)*: tickets and trays, a station
  per ingredient and per tool, prep minigames with a burst and a penalty, the menu
  screen, nightly stock, tastes and walking on. Agreed details:
  - *Ingredients are restocked each night* and cost money. The build phase shows a
    note with what tomorrow's restock will cost, so the player can plan, or take a
    dish off the menu for a night to save on it.
  - *The menu is set each night.* The player may change the menu or the ingredients
    they stock, or just carry on with what they had.
  - *The player names each dish*, and guests order it by that name ("Stupid Burger").
  - *No limit on menu size* for now (a dish that is one slice of cheese is allowed).
  - *Ingredient order only sets how a dish looks stacked*; it never refuses one.
  - *At most one prep step per ingredient*, and some need none (used as they are).
  - *Each townsperson likes and dislikes ingredients*, so a varied menu pays off.
  - *Decided while building (13 November 2026)*: each tool is its own station; the
    Prepared boxes (since EPIC-132 an upgrade, not a shop tub) are of the chopped kinds plus cheese; an empty tray put down
    takes the oldest ticket without one; boiling never gives the burst; a group walks
    on only if nobody has a main; every station can be sold, the last stove included.
- **The critic**: built (PRD 2), see section 1.
- **Co-op: built (PRD 4), see section 1.** Three answers recorded there: chefs do not
  block each other; the day does not get harder with two chefs; the other chef keeps
  building while the shop is open.
- **Title screen: a placeholder** with Play, Settings and Quit. Accessibility comes
  later; meanwhile new interface should say things by shape as well as colour.
  *Built* (`game/title.gd`): shown once a launch, before the night before day 1 (starting
  over after a game over skips it). The peg-doll logo over the room, dimmed; Play,
  Settings (the options screen) and Quit on a paper card. Keys and pad move an ink frame
  with a pointer tab (shape, not only colour); touch taps the buttons, which grow. Quit
  is left off on phones and the web.
- **Decor works like RollerCoaster Tycoon scenery:** a flat bonus by proximity, not
  joy per second. A guest seated on a rug or a fine floor gets the most, one seated
  beside nice walls or a fern less, and one who can only see them least. Built: see
  *Decor* in section 1.
- **Free meals** (built): the proposed numbers are accepted.
- **No language model for townspeople** (dropped): a small local model is too heavy for
  phones. Thoughts, gossip and reviews stay written lines chosen by the simulation.
- **Banked:** the size of the lot is for the metagame (between runs); staff waits
  until after co-op; the name ("Regulars" is a working title) and the "Town Diner"
  subtitle are still open.
- Building happens between days only. Live building during service is not planned.

## Beauty and prices

Tonight's menu price is `Menu.price_of(item, mult)`: the ingredients' worth times the level
(cheap 0.8, fair 1.0, dear 1.25), rounded, then times the beauty multiplier (`Beauty.mult_for`
of `game.decor.beauty_points()`), rounded to whole dollars, at least $1. Plain and Pleasant both charge x1 (the starting
room rates Pleasant, so opening prices are plain); the raise starts at Smart (x2.5), Grand x4.
`GameDay.start_day` fixes
`game.price_mult` / `game.price_grade` when the door opens; decor sold or added during service
changes them only for the next day. The menu, the written bill, the guest's bill and the
receipt ("Prices set at Smart (x2.5)") all read `game.price_mult`. The raise is never "pricey" to
guests: `GuestMood.read_prices` still counts only the player's Dear items. The menu screen's
note shows the grade the next day will open at at night, and tonight's fixed one in service.
