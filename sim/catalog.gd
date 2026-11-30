class_name Catalog
extends RefCounted
## Everything you can buy for the restaurant. A blueprint is {"id": String, "tier": int}.
## The shop sells tier 1 and roots only; higher tiers and tree nodes are bought in a
## piece's upgrade tree (Upgrades). The nightly crate and the shelf
## (offer, shelve, collect_ready) are parked: tested, but nothing in the game calls them.

const MAX_TIER := 3
const SHELF_DAYS := 2
const CATEGORIES: Array[String] = ["Kitchen", "Pantry", "Dining", "Decor", "Build"]
## The shop's tabs (owner's review of night zero): what the categories are shopped under.
## Furniture is what stands in the room; Tools are what sits on a counter, the cleaning
## kit and the service stacks; Ingredients are the boxes, food and chemicals alike.
const TABS: Array[String] = ["Furniture", "Tools", "Ingredients", "Build"]
const TOOLS_TAB: Array[String] = ["mop_bucket", "sponge", "robot_dock", "dish_rack", "cups", "tray_stack", "till"]
const TIER_PRICE: Array[int] = [1, 2, 4]   # price multiplier for tiers 1 to 3
## PRD 10: the desk was kept out of the shop until helpers could work; since 10.6 it is
## on sale. The one switch that puts every "staff" piece on sale.
const STAFF_ON_SALE := true
## EPIC-85: the single seat pieces (chair, booth seat) are on sale since the sets were
## retired. The one switch that puts every "seat" piece on sale.
const SEAT_PIECES_ON_SALE := true
## What the two seating branches do, in plain words (EPIC-87).
const FAST_WORDS := "Guests order and eat faster, tip less, and mind mess and waiting more"
const COMFY_WORDS := "Guests order and eat more slowly, tip more, and mind mess and waiting less"
const BEAUTY_TIER := 0.5   # share of its beauty a decor piece gains for each tier above the first
const TIER_JOY := 0.1   # joy a decor piece gains for each tier above the first
## "tiers" is how many tiers are sold; "up" says what a higher tier does.
## A "tool" builds the room itself and is priced per tile or per wall; a "finish"
## tool paints or papers walls. "joy" is the flat joy a guest gets on sitting down
## with this piece under their seat; beside it or only in view they get less (see Decor).
## A tiered piece gains TIER_JOY a tier. "reach" (decor that stands on a cell) is how
## many cells off it is seen at its first tier; each tier above sees one further.
## "theme" limits a piece to one theme's shop (none: sold in every theme).
const BASE_ITEMS := {
	"floor_tile": {"beauty": 1, "name": "Tiled floor", "price": 5, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"blurb": "Grows the room  $5 a tile"},
	"floor_planks": {"beauty": 1, "name": "Plank floor", "price": 5, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"blurb": "Grows the room  $5 a tile"},
	"floor_parquet": {"beauty": 3, "name": "Parquet floor", "price": 10, "level": 2, "category": "Build", "tiers": 1, "tool": true,
		"joy": 0.1, "blurb": "Cheers guests seated on it, a little those near  $10 a tile"},
	"floor_marble": {"beauty": 8, "name": "Marble floor", "price": 20, "level": 3, "category": "Build", "tiers": 1, "tool": true,
		"joy": 0.2, "blurb": "Delights guests seated on it, cheers those near  $20 a tile"},
	"paint": {"beauty": 1, "name": "Sage paint", "price": 5, "level": 1, "category": "Build", "tiers": 1, "tool": true, "finish": true,
		"joy": 0.08, "blurb": "Cheers guests seated beside the wall  $5 a length"},
	"paper_stripe": {"beauty": 2, "name": "Striped wallpaper", "price": 10, "level": 2, "category": "Build", "tiers": 1, "tool": true, "finish": true,
		"joy": 0.14, "blurb": "Cheers guests seated beside the wall  $10 a length"},
	"paper_rose": {"beauty": 4, "name": "Rose wallpaper", "price": 20, "level": 3, "category": "Build", "tiers": 1, "tool": true, "finish": true,
		"joy": 0.2, "blurb": "Delights guests seated beside the wall  $20 a length"},
	"wall": {"name": "Wall", "price": 5, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"blurb": "Divides the room  $5 a length"},
	"door": {"name": "Door", "price": 20, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"blurb": "A way through that hides the view"},
	"arch": {"name": "Archway", "price": 15, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"blurb": "An open way through"},
	"window": {"name": "Window", "price": 15, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"blurb": "Lets the light in  $15 a length"},
	"screen": {"name": "Partition wall", "price": 10, "level": 1, "category": "Build", "tiers": 1,
		"blurb": "Blocks guests' view"},
	"counter": {"name": "Counter", "price": 15, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Extra worktop"},
	# The wall layer (PRD 8.5): a shelf stands low, or hangs high over another piece on a
	# wall; a cabinet and a hood only hang. Prices match Kitchen.NODES.
	"shelf": {"name": "Wall shelf", "price": 10, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Stores one kind. Low, or high on a wall over another piece"},
	"cabinet": {"name": "Wall cabinet", "price": 20, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Hangs on a wall over another piece. Stores one kind"},
	"hood": {"name": "Hood", "price": 30, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Hangs on the wall over a stove and cuts its grease"},
	# Cleaning (PRD 9.4): homes for the hand tools, and the robot sweeper's dock. The
	# robot is the wringer bucket line's top in the PRD's tree; until those trees (9.5)
	# its dock is sold here.
	"mop_bucket": {"name": "Mop bucket", "price": 35, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Holds the mop and rinses it. Mop floor dirt a level a press"},
	"sponge": {"name": "Sponge", "price": 15, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "A hand tool for quick spot cleaning, dirty after two. Keep it on a shelf"},
	"robot_dock": {"name": "Robot sweeper", "price": 315, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Drifts to the nearest dirt and slowly cleans it, then docks. Anyone can trip on it"},
	"plant": {"beauty": 4, "name": "Potted fern", "price": 20, "level": 1, "category": "Decor", "tiers": 3, "theme": "diner",
		"joy": 0.2, "reach": 3, "blurb": "Cheers guests seated beside it, a little those who see it",
		"up": "Cheers guests more, and further away"},
	"flower_stand": {"beauty": 3, "name": "Flower stand", "price": 15, "level": 1, "category": "Decor", "tiers": 1,
		"joy": 0.1, "reach": 1, "blurb": "Cheers guests seated right beside it"},
	"coat_stand": {"beauty": 2, "name": "Coat stand", "price": 20, "level": 1, "category": "Decor", "tiers": 1,
		"joy": 0.06, "reach": 1, "blurb": "Somewhere for the coats of guests beside it"},
	"floor_lamp": {"beauty": 5, "name": "Floor lamp", "price": 30, "level": 2, "category": "Decor", "tiers": 1,
		"joy": 0.12, "reach": 1, "blurb": "A warm light at night. Cheers guests beside it"},
	"gumball": {"beauty": 8, "name": "Gumball machine", "price": 45, "level": 2, "category": "Decor", "tiers": 1, "theme": "diner",
		"joy": 0.15, "reach": 2, "blurb": "Cheers guests beside it, a little those near"},
	"jukebox": {"beauty": 25, "name": "Jukebox", "price": 120, "level": 4, "category": "Decor", "tiers": 3, "theme": "diner",
		"joy": 0.25, "reach": 4, "blurb": "The diner's showpiece. Cheers guests across the room",
		"up": "Cheers guests more, and further away"},
	"palm": {"beauty": 4, "name": "Potted palm", "price": 20, "level": 1, "category": "Decor", "tiers": 3, "theme": "seaside",
		"joy": 0.2, "reach": 3, "blurb": "Cheers guests seated beside it, a little those who see it",
		"up": "Cheers guests more, and further away"},
	"lantern": {"beauty": 8, "name": "Ship's lantern", "price": 45, "level": 2, "category": "Decor", "tiers": 1, "theme": "seaside",
		"joy": 0.15, "reach": 2, "blurb": "Cheers guests beside it, a little those near"},
	"aquarium": {"beauty": 25, "name": "Aquarium", "price": 120, "level": 4, "category": "Decor", "tiers": 3, "theme": "seaside",
		"joy": 0.25, "reach": 4, "blurb": "The seaside's showpiece. Cheers guests across the room",
		"up": "Cheers guests more, and further away"},
	"rug": {"beauty": 4, "name": "Woven rug", "price": 25, "level": 1, "category": "Decor", "tiers": 1,
		"joy": 0.15, "blurb": "Cheers guests seated on it, a little those near"},
	"table": {"name": "Table", "price": 20, "level": 1, "category": "Dining", "tiers": 1,
		"blurb": "One tile of table. Tiles that touch make one table; chairs beside it seat guests"},
	"chair": {"name": "Chair", "price": 10, "level": 1, "category": "Dining", "tiers": 3, "seat": true,
		"blurb": "One seat, for a table beside it", "up": "A comfier seat. " + COMFY_WORDS},
	"chair_fast": {"name": "Fast seat", "price": 20, "level": 1, "category": "Dining", "tiers": 2,
		"seat": true, "tree_only": true, "blurb": FAST_WORDS, "up": "Harder seats still. " + FAST_WORDS},
	"booth_seat": {"name": "Booth seat", "price": 60, "level": 3, "category": "Dining", "tiers": 1,
		"seat": true, "tree_only": true,
		"blurb": "The cosiest seat. " + COMFY_WORDS},
	"table_fast": {"name": "Fast table", "price": 30, "level": 1, "category": "Dining", "tiers": 1,
		"tree_only": true, "blurb": FAST_WORDS},
	"table_comfy": {"name": "Comfortable table", "price": 30, "level": 1, "category": "Dining", "tiers": 1,
		"tree_only": true, "blurb": COMFY_WORDS},
	"desk": {"name": "Desk", "price": 40, "level": 1, "category": "Kitchen", "tiers": 1, "staff": true,
		"blurb": "Write job posts and read CVs. One desk per employee"},
	"bin": {"name": "Bin", "price": 30, "level": 2, "category": "Kitchen", "tiers": 1,
		"blurb": "Another bin. The chef uses the nearest"},
	"dish_rack": {"name": "Dish rack", "price": 50, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Where clean plates are kept, 8 to a rack. Food goes out on them. Beside a sink, more soak before it looks piled. The kitchen needs one to open"},
	"sink": {"name": "Sink", "price": 70, "level": 3, "category": "Kitchen", "tiers": 1,
		"blurb": "Another place to wash up. Holds ten dirty dishes"},
	"till": {"name": "Till", "price": 40, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Where guests pay. Stands on a counter. The kitchen needs one to open"},
	"cups": {"name": "Cup stack", "price": 20, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Where clean cups are kept. Fill one at a drink station. The kitchen needs one to open"},
	"tray_stack": {"name": "Tray stack", "price": 40, "level": 1, "category": "Kitchen", "tiers": 1,
		"blurb": "Take a tray: it holds two more plates or cups"},
	"stove": {"name": "Hob", "price": 50, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "grill",
		"blurb": "Grills, fries and boils in its one pan. Upgrade it in hand to focus on one job"},
	"fryer": {"name": "Fryer", "price": 70, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "fry",
		"blurb": "Fries cut potatoes and calamari"},
	"pot": {"name": "Stock pot", "price": 60, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "boil",
		"blurb": "Boils corn, potatoes and beans"},
	"board": {"name": "Chopping board", "price": 25, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "chop",
		"blurb": "Chops vegetables. Slices at a pinch. Upgrade it in hand"},
	"slicer": {"name": "Slicer", "price": 60, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "slice",
		"blurb": "Slices cheese and lemons"},
	"box_bun": {"name": "Bun box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "bun", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_patty": {"name": "Patty box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "patty", "box": true, "blurb": "Stocks it every night. A fridge slot only"},
	"box_lettuce": {"name": "Lettuce box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "lettuce", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_tomato": {"name": "Tomato box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "tomato", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_onion": {"name": "Onion sack", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "onion", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_cheese": {"name": "Cheese box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "cheese", "box": true, "blurb": "Stocks it every night. A fridge slot only"},
	"box_potato": {"name": "Potato sack", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "potato", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_corn": {"name": "Corn box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "corn", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_roll": {"name": "Bread basket", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "roll", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_fish": {"name": "Fish box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "fish", "box": true, "blurb": "Stocks it every night. A fridge slot only"},
	"box_calamari": {"name": "Calamari box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "calamari", "box": true, "blurb": "Stocks it every night. A fridge slot only"},
	"box_lemon": {"name": "Lemon box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "lemon", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_courgette": {"name": "Courgette box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "courgette", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_pepper": {"name": "Pepper box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "pepper", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_new_potato": {"name": "New potato sack", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "new_potato", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	"box_beans": {"name": "Bean box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "beans", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge"},
	# PRD 8.6: boxes of the new kinds. Derived kinds (grated cheese, lemonade, milkshake, steamed corn) and
	# dispenser drinks have none.
	"box_sourdough": {"name": "Sourdough loaves", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "sourdough", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge. Saw it"},
	"box_orange_juice": {"name": "Orange crate", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "orange_juice", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge. Juice it"},
	"box_ice_cream": {"name": "Ice cream tub", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "diner",
		"ingredient": "ice_cream", "box": true, "blurb": "Stocks it every night. A freezer slot only. Blend it for milkshakes"},
	"box_breadcrumbs": {"name": "Stale bread bag", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "breadcrumbs", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge. Grate it to coat fish"},
	"box_crusty_loaf": {"name": "Loaf basket", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "crusty_loaf", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge. Saw it"},
	"box_mussels": {"name": "Mussel net", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "mussels", "box": true, "blurb": "Stocks it every night. A fridge slot only. Steam them"},
	"box_fruit_smoothie": {"name": "Berry box", "price": 0, "level": 1, "category": "Pantry", "tiers": 1, "theme": "seaside",
		"ingredient": "fruit_smoothie", "box": true, "blurb": "Stocks it every night. A counter slot, or a fridge. Blend it"},
	# PRD 8.6: the new jobs' tools. Reached only through their trees, so never in the shop.
	"grater": {"name": "Grater", "price": 70, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "grate",
		"blurb": "Grates cheese and breadcrumbs"},
	"bread_knife": {"name": "Bread knife", "price": 45, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "saw",
		"blurb": "Saws loaves"},
	"juicer": {"name": "Juicer", "price": 90, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "juice",
		"blurb": "Juices oranges and lemons"},
	"blender": {"name": "Blender", "price": 150, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "blend",
		"blurb": "Blends milkshakes and smoothies"},
	"steamer": {"name": "Steamer", "price": 100, "level": 1, "category": "Kitchen", "tiers": 1, "tool_of": "steam",
		"blurb": "Steams corn and mussels"},
	"coffee_machine": {"name": "Coffee machine", "price": 90, "level": 1, "category": "Kitchen", "tiers": 1, "theme": "diner",
		"ingredient": "coffee", "blurb": "Pours coffee. Goes on a counter, no slot needed"},
	"beer_tap": {"name": "Beer tap", "price": 90, "level": 1, "category": "Kitchen", "tiers": 1, "theme": "seaside",
		"ingredient": "ale", "blurb": "Pours ale. Goes on a counter, no slot needed"},
	"fountain": {"name": "Soda fountain", "price": 40, "level": 1, "category": "Kitchen", "tiers": 1, "theme": "diner",
		"ingredient": "soda", "blurb": "Pours soda. Goes on a counter, no slot needed"},
	"wine_barrel": {"name": "Wine barrel", "price": 45, "level": 1, "category": "Kitchen", "tiers": 1, "theme": "seaside",
		"ingredient": "wine", "blurb": "Pours white wine. Goes on a counter, no slot needed"},
	# Floor treatments (PRD 9.5). A box of each is kept in storage, never with food and
	# never in a fridge; only the cleaner's is sold, the rest are steps in its tree. While
	# a box is stored its laying tool is in the Build tab: free to lay, paid at the door each
	# night ("treatment" names the Treatments key; prices a cell are Treatments').
	"box_cleaner": {"name": "Floor cleaner", "price": 0, "level": 1, "category": "Pantry", "tiers": 1,
		"box": true, "treatment": "cleaner", "blurb": "Chemicals: a shelf away from food. Lay it on the floor at night"},
	"box_strong_cleaner": {"name": "Strong cleaner", "price": 0, "level": 1, "category": "Pantry", "tiers": 1,
		"box": true, "treatment": "strong_cleaner", "blurb": "Chemicals: a shelf away from food. Lay it on the floor at night"},
	"box_primer": {"name": "Primer", "price": 0, "level": 1, "category": "Pantry", "tiers": 1,
		"box": true, "treatment": "primer", "blurb": "Chemicals: a shelf away from food. Lay it on the floor at night"},
	"box_sealing_primer": {"name": "Sealing primer", "price": 0, "level": 1, "category": "Pantry", "tiers": 1,
		"box": true, "treatment": "sealing_primer", "blurb": "Chemicals: a shelf away from food. Lay it on the floor at night"},
	"box_finish": {"name": "Floor finish", "price": 0, "level": 1, "category": "Pantry", "tiers": 1,
		"box": true, "treatment": "finish", "blurb": "Chemicals: a shelf away from food. Lay it on the floor at night"},
	"box_high_gloss": {"name": "High gloss", "price": 0, "level": 1, "category": "Pantry", "tiers": 1,
		"box": true, "treatment": "high_gloss", "blurb": "Chemicals: a shelf away from food. Lay it on the floor at night"},
	"treat_cleaner": {"name": "Floor cleaner", "price": 0, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"treatment": "cleaner", "blurb": "Dirt mops off in one press, whatever the level"},
	"treat_strong_cleaner": {"name": "Strong cleaner", "price": 0, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"treatment": "strong_cleaner", "blurb": "Mops off in one press, and feet do not track dirt off it"},
	"treat_primer": {"name": "Primer", "price": 0, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"treatment": "primer", "blurb": "Two in five spills do not land on it"},
	"treat_sealing_primer": {"name": "Sealing primer", "price": 0, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"treatment": "sealing_primer", "blurb": "Three in five spills do not land on it"},
	"treat_finish": {"name": "Floor finish", "price": 0, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"treatment": "finish", "joy": 0.05, "blurb": "Everyone a little faster on it, and a little joy. Dirt shows more"},
	"treat_high_gloss": {"name": "High gloss", "price": 0, "level": 1, "category": "Build", "tiers": 1, "tool": true,
		"treatment": "high_gloss", "joy": 0.1, "blurb": "Faster still and more joy. Dirt shows a lot more"},
}

## Every piece: the table above plus each food box's two upgrade nodes (EPIC-132), made from
## Pantry.ITEMS so a new kind with a box and a cold prep tool gets a Prepared node, and every
## kind with a box gets a Marinated one. Both are bought in the box's tree (Upgrades).
static var ITEMS: Dictionary = _with_box_nodes()

const PREP_VERBS := {"chop": "Chopped", "slice": "Sliced", "grate": "Grated", "saw": "Sliced"}


static func _with_box_nodes() -> Dictionary:
	var out: Dictionary = BASE_ITEMS.duplicate()
	for id: String in Pantry.ITEMS:
		var plain := Pantry.box_id(id)
		if not BASE_ITEMS.has(plain) or not Pantry.has_box(id):
			continue
		var theme: String = Pantry.ITEMS[id].theme
		var lower := Pantry.name_of(id).to_lower()
		if Pantry.can_be_ready(id):
			out[Pantry.box_id(id, true)] = {"name": "%s %s" % [PREP_VERBS[Pantry.tool_of(id)], lower], "price": 0,
				"level": 2, "category": "Pantry", "tiers": 1, "theme": theme, "ingredient": id, "box": true,
				"ready": true, "blurb": "Comes out ready, no prep. Always plain"}
		if not Pantry.can_be_marinated(id):
			continue
		out[Pantry.box_id(id, false, true)] = {"name": "Marinated " + lower, "price": 0, "level": 2,
			"category": "Pantry", "tiers": 1, "theme": theme, "ingredient": id, "box": true, "marinated": true,
			"blurb": "A little tastier: every dish with it scores higher"}
	return out

var shelf: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()


func _init(seed_value := 1) -> void:
	rng.seed = seed_value


static func label(bp: Dictionary) -> String:
	if bp.get("up", "") != "":   # a tree node, built already upgraded
		return str(Kitchen.NODES[bp.up].name)
	if bp.get("base", "") != "":   # a counter sold already upgraded (a fridge)
		return str(Kitchen.NODES[bp.base].name)
	var tier: int = bp.tier
	return str(ITEMS[bp.id].name) + (" " + "+".repeat(tier - 1) if tier > 1 else "")


## The blueprint the shop shows for a counter sold already upgraded (a fridge).
static func node_blueprint(node: String) -> Dictionary:
	return {"id": Kitchen.family_of(Kitchen.root_of(node)), "tier": 1, "node": node, "base": node}


## Whether the shop sells a node of an upgrade tree outright (review, item 4): a tiered
## piece's tier, or a kitchen piece that is not a cleaning tool's home (their tools come
## with them in ways a blueprint does not carry).
static func sells_node(key: String) -> bool:
	if Upgrades.is_tiered(key):
		return true
	return Kitchen.has_node(key) and not Kitchen.fit_of(key) in ["floor", "hand"]


## The blueprint the shop sells for a tree node, upgrades and all, priced as the whole
## way there: a tiered piece at its tier; a counter at its node ("base", a fridge); a
## tool or wall piece built as its node ("up"). A tool whose tree grows from a counter
## (a stove's line, Kitchen.TOP_LINKS) comes on its own counter ("counter"), priced with it.
static func tree_blueprint(key: String) -> Dictionary:
	if is_box_node(key):
		return {"id": key, "tier": 1, "tree": key}
	if Upgrades.is_tiered(key):
		return {"id": Upgrades.catalog_id(key), "tier": Upgrades.tier_of(key), "tree": key}
	var fit := Kitchen.fit_of(key)
	if fit in ["counter", "tall"]:
		if key == "counter":
			return {"id": "counter", "tier": 1, "tree": key}
		var bp := node_blueprint(key)
		bp.tree = key
		return bp
	var id := Kitchen.family_of(key)
	if Kitchen.is_root(key) and not Kitchen.TOP_LINKS.has(key):
		return {"id": id, "tier": 1, "tree": key}
	var out := {"id": id, "tier": 1, "node": key, "up": key, "tree": key}
	if fit == "top" and Upgrades.root(key) == "counter":
		out.counter = true
	return out


## What a blueprint costs: a catalog piece at its tier, or a shop node's full price.
static func bp_price(bp: Dictionary) -> int:
	if is_box_node(bp.id):
		return Upgrades.price(bp.id)
	if bp.get("up", "") != "":
		return Kitchen.price_of(bp.up) + (Kitchen.price_of("counter") if bp.get("counter", false) else 0)
	if bp.get("base", "") != "":
		return Kitchen.price_of(bp.base)
	return price_of(bp.id, int(bp.tier))


static func bp_blurb(bp: Dictionary) -> String:
	if is_box_node(bp.id):
		return Upgrades.blurb(bp.id)
	if bp.get("up", "") != "":
		return Upgrades.blurb(bp.up)
	if bp.get("base", "") != "":
		return Upgrades.blurb(bp.base)
	return blurb_of(bp.id, int(bp.tier))


## Where a Kitchen piece sits in the tab, in kitchen order: storage, cooking tools,
## drinks, the hood, washing up, cleaning, the desk. Other tabs are one group.
const KITCHEN_GROUPS := {"counter": 0, "fridge": 0, "shelf": 0, "cabinet": 0, "hood": 3,
	"bin": 4, "sink": 4, "cups": 4, "tray_stack": 4, "till": 4, "dish_rack": 4, "mop_bucket": 5, "sponge": 5, "robot_dock": 5, "desk": 6}


static func group_of(bp: Dictionary) -> int:
	var key: String = bp.get("base", "") if bp.get("base", "") != "" else bp.id
	if ITEMS.has(bp.id) and ITEMS[bp.id].category != "Kitchen":
		return 0
	if KITCHEN_GROUPS.has(key):
		return KITCHEN_GROUPS[key]
	return 2 if tool_of(bp.id) == "pour" else (1 if tool_of(bp.id) != "" else 7)


## Two different blueprints to choose between tonight.
func offer() -> Array[Dictionary]:
	var ids: Array = ITEMS.keys()
	var a := rng.randi_range(0, ids.size() - 1)
	var b := (a + rng.randi_range(1, ids.size() - 1)) % ids.size()
	return [{"id": ids[a], "tier": 1}, {"id": ids[b], "tier": 1}]


static func price_of(id: String, tier := 1) -> int:
	return int(ITEMS[id].price) * TIER_PRICE[tier - 1]


## The ingredient a station hands out ("" if it is not an ingredient station).
static func ingredient_of(id: String) -> String:
	return str(ITEMS[id].get("ingredient", "")) if ITEMS.has(id) else ""


## The prep tool a piece is ("" if none). A drink's station is its own pour tool.
## A box of one ingredient kind, stocked by placing it in a storage slot (PRD 8.4).
static func is_box(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id].get("box", false)


## A food box's upgrade node: Prepared ("ready_lettuce") or Marinated ("marinated_lettuce").
static func is_box_node(id: String) -> bool:
	return ITEMS.has(id) and (ITEMS[id].get("ready", false) or ITEMS[id].get("marinated", false))


static func tool_of(id: String) -> String:
	if not ITEMS.has(id):
		return ""
	if ITEMS[id].has("tool_of"):
		return ITEMS[id].tool_of
	var ing := ingredient_of(id)
	if is_box(id):
		return ""
	return "pour" if ing != "" and Pantry.is_drink(ing) else ""


static func is_build_tool(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id].get("tool", false)


## A tool that paints or papers walls.
static func is_finish(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id].get("finish", false)


## Whether a theme sells this piece: an entry with no "theme" is sold in every theme,
## and an empty theme matches everything. The theme id is passed in, never looked up.
static func sold_in(id: String, theme: String) -> bool:
	if not ITEMS.has(id) or (ITEMS[id].get("staff", false) and not STAFF_ON_SALE):
		return false
	if ITEMS[id].get("tree_only", false):
		return false   # a booth seat, a fast seat or a table branch is bought only in its tree
	if ITEMS[id].get("seat", false) and not SEAT_PIECES_ON_SALE:
		return false
	return theme == "" or not ITEMS[id].has("theme") or ITEMS[id].theme == theme


## A decor piece that stands on one cell and is seen from "reach" cells (a fern,
## a jukebox); not a floor, finish or rug.
static func is_decor_piece(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id].has("reach")


## The flat joy this piece gives a guest with it under their seat; a finish or fern
## is at best beside them, so gives half (see Decor). 0 for none.
static func joy_of(id: String, tier := 1) -> float:
	if not ITEMS.has(id) or not ITEMS[id].has("joy"):
		return 0.0
	return float(ITEMS[id].joy) + TIER_JOY * (tier - 1)


## Each tier above the first needs one more level.
static func level_of(id: String, tier := 1) -> int:
	return int(ITEMS[id].level) + tier - 1


## What this piece adds to the restaurant's beauty (see Beauty): per piece for decor, per
## tile for a floor, per wall length for a finish. Each tier above the first adds half again.
static func beauty_of(id: String, tier := 1) -> int:
	if not ITEMS.has(id):
		return 0
	var base := int(ITEMS[id].get("beauty", 0))
	return base + roundi(base * BEAUTY_TIER * (tier - 1))


## The shop blurb; a decor or build piece that adds beauty ends its wording with "+N beauty",
## ahead of any price note (the "  $10 a tile" part).
static func blurb_of(id: String, tier := 1) -> String:
	var text: String = ITEMS[id].up if tier > 1 else ITEMS[id].blurb
	var n := beauty_of(id, tier)
	if n <= 0 or ITEMS[id].category not in ["Decor", "Build"]:
		return text
	var at := text.find("  $")
	var tag := ". +%d beauty" % n
	return text + tag if at < 0 else text.substr(0, at) + tag + text.substr(at)


func can_buy(id: String, money: int, level: int, tier := 1) -> bool:
	return tier >= 1 and tier <= int(ITEMS[id].tiers) and money >= price_of(id, tier) and level >= level_of(id, tier)


## Everything for sale that matches: by tab, then (in the Kitchen tab) kitchen order,
## then cheapest first. `query` is matched against the name, the category and what the
## piece does; an empty query or category matches all. `level` above 0 leaves out what
## needs a higher level (the shop hides it).
## The shop tab a catalog piece is under (TABS).
static func tab_of(id: String) -> String:
	var cat: String = ITEMS[id].category
	match cat:
		"Pantry":
			return "Ingredients"
		"Build":
			return "Build"
		"Kitchen":
			return "Tools" if Kitchen.is_top(id) or TOOLS_TAB.has(id) else "Furniture"
	return "Furniture"


static func search(query := "", category := "", theme := "", level := 0, show_locked := false) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var words := query.strip_edges().to_lower().split(" ", false)
	var offered: Array[Dictionary] = []
	for id: String in ITEMS:
		var item: Dictionary = ITEMS[id]
		if category != "" and item.category != category and tab_of(id) != category:
			continue
		if not sold_in(id, theme):
			continue
		var node := Kitchen.node_of(id)
		if node != "" and (not Kitchen.is_root(node) or Kitchen.TOP_LINKS.has(node)):
			continue   # reached only through its tree (PRD 8.3), or a counter's (a stove)
		if Treatments.is_laying_tool(id) or (Treatments.is_box(id) and (not Treatments.ON_SALE or not Treatments.is_root(Treatments.key_of(id)))):
			continue   # a laying tool is listed by the game while its box is stored (PRD 9.5)
		if is_box_node(id):
			offered.append(tree_blueprint(id))   # listed as a buy-outright tree entry, priced the whole way
			continue
		offered.append({"id": id, "tier": 1})
		# The steps up a tree are bought on the piece itself, lifted (owner's review of
		# night zero): the shop sells the roots only.
	for bp in offered:
		if level > 0 and bp_level(bp) > level:
			if not show_locked:
				continue
			bp = bp.duplicate()
			bp.locked = true   # shown dimmed, a silhouette with its level (review, item 10)
		var text := ("%s %s %s" % [label(bp), ITEMS[bp.id].category, bp_blurb(bp)]).to_lower()
		var hit := true
		for w in words:
			hit = hit and text.contains(w)
		if hit:
			found.append(bp)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ca := CATEGORIES.find(ITEMS[a.id].category)
		var cb := CATEGORIES.find(ITEMS[b.id].category)
		if ca != cb:
			return ca < cb
		var ga := group_of(a)
		var gb := group_of(b)
		if ga != gb:
			return ga < gb
		var la := bool(a.get("locked", false))
		var lb := bool(b.get("locked", false))
		if la != lb:
			return lb   # what can be bought first, the silhouettes after
		var pa := bp_price(a)
		var pb := bp_price(b)
		return pa < pb if pa != pb else label(a) < label(b))
	return found


## Every node above `root` in its upgrade tree, the root itself left out, in tree order.
## Stove lines grown from a counter (Kitchen.TOP_LINKS) are included under the counter.
static func tree_nodes(root: String) -> Array[String]:
	var out: Array[String] = []
	if root == "" or not Upgrades.has_tree(root):
		return out
	var todo: Array[String] = Upgrades.children(root)
	while not todo.is_empty():
		var k: String = todo.pop_front()
		if out.has(k):
			continue
		out.append(k)
		todo.append_array(Upgrades.children(k))
	return out


## What a theme's shop first offers at a level: pieces needing exactly that level,
## in shop order (the receipt's "new in the shop" line).
static func unlocked_at(lvl: int, theme := "") -> Array[Dictionary]:
	return search("", "", theme).filter(func(bp: Dictionary) -> bool: return bp_level(bp) == lvl)


## Names for a batch of new blueprints, in shop order. Every box node folds into one
## entry per tier ("Sliced ingredients", "Marinated ingredients"); the rest keep their name.
static func unlock_summary(bps: Array[Dictionary]) -> Array[String]:
	var out: Array[String] = []
	for bp in bps:
		var name := label(bp)
		var id := str(bp.get("id", ""))
		if is_box_node(id):
			var item: Dictionary = ITEMS[id]
			name = "Marinated ingredients" if item.get("marinated", false) \
				else "%s ingredients" % PREP_VERBS[Pantry.tool_of(str(item.ingredient))]
		if not out.has(name):
			out.append(name)
	return out


## The level a blueprint needs: a shop node needs its root piece's.
static func bp_level(bp: Dictionary) -> int:
	if bp.has("tree"):
		return maxi(level_of(bp.id, int(bp.tier)), Upgrades.level(bp.tree))
	return level_of(bp.id, int(bp.tier))


func can_shelve(bp: Dictionary) -> bool:
	return int(bp.tier) < MAX_TIER


func shelve(bp: Dictionary, day: int) -> void:
	shelf.append({"id": bp.id, "tier": int(bp.tier) + 1, "ready_day": day + SHELF_DAYS})


## Removes and returns the shelved blueprints that have finished improving.
func collect_ready(day: int) -> Array[Dictionary]:
	var ready: Array[Dictionary] = []
	var waiting: Array[Dictionary] = []
	for s in shelf:
		if int(s.ready_day) <= day:
			ready.append({"id": s.id, "tier": s.tier})
		else:
			waiting.append(s)
	shelf = waiting
	return ready
