extends "res://test/helpers/kitchen_case.gd"


# ---------- Tree data ----------

func test_every_parent_exists_and_trees_have_no_loops():
	for id: String in Kitchen.NODES:
		if not Kitchen.is_root(id):
			assert_true(Kitchen.has_node(Kitchen.parent_of(id)), id + " has a real parent")
			assert_true(Kitchen.step_of(id) in [Kitchen.EFFICIENT, Kitchen.SPECIALIST_STEP], id + " step")
		assert_true(Kitchen.is_root(Kitchen.root_of(id)), id + " reaches a root")
		assert_true(Kitchen.FITS.has(Kitchen.fit_of(id)), id + " fit")



func test_child_keeps_its_parents_fit_except_the_mop_bucket():
	for id: String in Kitchen.NODES:
		if Kitchen.is_root(id):
			continue
		var same := Kitchen.fit_of(id) == Kitchen.fit_of(Kitchen.parent_of(id))
		assert_true(same or id in ["mop_bucket"], id + " fits where its parent did (the sponge's bucket stands on the floor)")



func test_roots_are_the_shop_pieces():
	for id in ["board", "stove", "fountain", "wine_barrel", "counter", "shelf", "cabinet", "hood"]:
		assert_true(Kitchen.is_root(id), id)
	for id in ["slicer", "fryer", "pot", "range"]:
		assert_false(Kitchen.is_root(id), id + " is only bought in a tree")



func test_step_price_is_new_less_old():
	assert_eq(Kitchen.step_price("board"), 25)
	assert_eq(Kitchen.step_price("sharp_knife"), 15)
	assert_eq(Kitchen.step_price("butcher_block"), 25)
	assert_eq(Kitchen.step_price("range"), 30)
	for id: String in Kitchen.NODES:
		if id == "crate":
			continue   # a supply block is never bought: it is a box set down
		assert_gt(Kitchen.step_price(id), 0, id + " costs something to reach")



func test_children_and_upgrades_only_from_the_parent():
	var kids := Kitchen.children_of("stove")
	for id in ["range", "char_grill", "pot", "fryer"]:
		assert_true(kids.has(id), id)
	assert_true(Kitchen.can_upgrade("board", "slicer"))
	assert_true(Kitchen.can_upgrade("slicer", "auto_slicer"))
	assert_false(Kitchen.can_upgrade("board", "auto_slicer"), "no skipping steps")
	assert_false(Kitchen.can_upgrade("stove", "two_hob_range"))
	assert_eq(Kitchen.root_of("two_hob_range"), "stove")



func test_base_tools_and_stand_ins():
	assert_eq(Kitchen.quality("board", "chop"), Kitchen.BASE)
	assert_eq(Kitchen.quality("board", "slice"), Kitchen.STAND_IN)
	assert_eq(Kitchen.quality("stove", "boil"), Kitchen.BASE, "a hob boils at base")
	assert_eq(Kitchen.quality("board", "grill"), 0.0, "cannot do it at all")



func test_efficient_step_lifts_every_job_including_stand_ins():
	for id: String in Kitchen.NODES:
		if Kitchen.step_of(id) != Kitchen.EFFICIENT or Kitchen.NODES[id].has("jobs"):
			continue
		var up := Kitchen.jobs_of(Kitchen.parent_of(id))
		var mine := Kitchen.jobs_of(id)
		assert_eq(mine.keys().size(), up.keys().size(), id + " keeps the same jobs")
		for job: String in up:
			assert_almost_eq(mine[job], up[job] + Kitchen.EFFICIENT_STEP, 0.0001, id + " " + job)
	assert_almost_eq(Kitchen.quality("butcher_block", "chop"), 1.3, 0.0001)
	assert_almost_eq(Kitchen.quality("butcher_block", "slice"), 0.9, 0.0001)



func test_specialist_is_much_better_at_one_job_and_loses_stand_ins():
	for id in ["slicer", "char_grill", "pot", "fryer"]:
		var jobs := Kitchen.jobs_of(id)
		var parent := Kitchen.jobs_of(Kitchen.parent_of(id))
		var best := 0.0
		for job: String in jobs:
			best = maxf(best, jobs[job])
		assert_eq(best, Kitchen.SPECIALIST, id)
		for job: String in parent:
			assert_true(jobs.get(job, 0.0) <= parent[job] or jobs[job] == Kitchen.SPECIALIST,
				id + " is no better at its stand-ins")
	assert_eq(Kitchen.quality("char_grill", "boil"), 0.0)
	assert_eq(Kitchen.quality("auto_slicer", "chop"), 0.0, "no chop")
	assert_true(Kitchen.NODES.auto_slicer.auto)



func test_mess_factor_defaults_to_one():
	for id: String in Kitchen.NODES:
		assert_eq(Kitchen.mess_of(id), 1.0, id)



func test_existing_jobs_each_have_a_root_tool():
	for job in ["chop", "slice", "grill", "boil", "fry", "pour"]:
		var found := false
		for id: String in Kitchen.NODES:
			if Kitchen.quality(id, job) > 0.0:
				found = true
		assert_true(found, job)



# ---------- Cells and layers ----------

func test_tool_only_goes_on_a_counter():
	var k := _kitchen()
	assert_false(k.can_place(C, "board"), "no counter yet")
	assert_eq(k.place(C, "counter"), "base")
	assert_eq(k.place(C, "board"), "top")
	assert_false(k.can_place(C, "stove"), "one tool per counter")
	assert_false(k.can_place(C, "counter"), "base is taken")



func test_a_counter_has_no_upgrades_and_fridges_are_gone():
	assert_true(Kitchen.children_of("counter").is_empty(), "nothing grows from a counter")
	for id in ["double_counter", "long_counter", "fridge", "tall_fridge", "glass_fridge", "freezer"]:
		assert_false(Kitchen.has_node(id), id)
	assert_true(Kitchen.is_root("stove"), "the hob is sold in the shop")
	assert_true(Kitchen.is_top("stove"), "and stands on a counter like any tool")



func test_shelf_has_no_top_and_goes_high_on_a_wall():
	var k := _kitchen()
	assert_false(k.can_place(C, "board"))
	assert_eq(k.layer_for(C, "shelf"), "", "never on the floor: no wall, no shelf")
	assert_eq(k.layer_for(C, "wide_shelf"), "")
	assert_false(k.can_place(C, "shelf"), "no high layer away from a wall")
	assert_eq(k.layer_for(W, "shelf"), "high", "a wall cell with free floor below still hangs it")
	assert_eq(k.place(W, "shelf"), "high")
	assert_eq(k.layer_for(W, "wide_shelf"), "", "one high piece a cell")
	assert_eq(k.get_piece(W, "base"), "")



func test_high_layer_only_on_wall_cells():
	var k := _kitchen()
	assert_false(k.can_place(C, "cabinet"))
	assert_false(k.can_place(C, "hood"))
	assert_eq(k.place(W, "hood"), "high")
	assert_true(k.has_hood(W))
	assert_false(k.has_hood(C))



func test_a_supply_block_takes_a_cell_and_a_second_box_stacks_on_it():
	var k := _kitchen()
	assert_true(k.set_down(W, "patty"))
	assert_eq(k.get_piece(W, "base"), "crate")
	assert_true(k.can_place(W, "cabinet"), "a cabinet may hang over one box")
	assert_true(k.set_down(W, "bun"), "a second box stacks")
	assert_eq(k.stock(W), ["patty", "bun"], "the lower first")
	assert_false(k.can_place(W, "cabinet"), "nothing hangs over a stack of two")
	assert_false(k.set_down(W, "cheese"), "two to a stack")
	assert_false(k.can_place(W, "board"), "no tool on a supply block")
	var k2 := _kitchen()
	k2.place(W, "cabinet")
	assert_true(k2.set_down(W, "patty"), "one box stands under a cabinet")
	assert_false(k2.set_down(W, "bun"), "but no stack")
	assert_eq(k2.store_refusal(W, "bun"), "No room to stack under the wall cabinet")



func test_remove_takes_the_tool_before_the_counter():
	var k := _kitchen()
	k.place(C, "counter")
	k.place(C, "board")
	assert_eq(k.remove(C, "base"), {}, "tool still on it")
	assert_eq(k.remove(C, "top").id, "board")
	assert_eq(k.remove(C, "base").id, "counter")
	assert_eq(k.remove(C, "base"), {})



# ---------- Storage ----------

func test_slot_counts_per_piece():
	var expect := {"counter": 2, "shelf": 1, "cabinet": 1}
	for id: String in expect:
		var k := _kitchen()
		k.place(W, id)
		assert_eq(k.slots(W), expect[id], id)
	var k := _kitchen()
	k.place(W, "counter")
	k.place(W, "cabinet")
	k.place(W, "board")
	assert_eq(k.slots(W), 3, "low and high both count; a tool adds none")



func test_chilled_flag_on_pantry():
	for id in ["patty", "cheese", "fish", "calamari"]:
		assert_true(Kitchen.is_chilled(id), id)
	for id in ["bun", "lettuce", "roll", "wine", "soda"]:
		assert_false(Kitchen.is_chilled(id), id)



func test_food_stands_in_its_own_block_and_never_in_a_counter():
	var k := _kitchen()
	k.place(C, "counter")
	assert_false(k.store(C, "bun"), "a counter keeps no food")
	assert_eq(k.store_refusal(C, "bun"), "Food stands in its own block. Set it on the floor")
	assert_true(k.store(C, "box_cleaner"), "it keeps chemicals")
	assert_true(k.set_down(W, "patty"), "a chilled kind needs no fridge: its block keeps it cold")
	assert_true(Kitchen.chills("crate") and Kitchen.freezes("crate"))



func test_a_kind_is_stored_once_per_stack():
	var k := _kitchen()
	assert_true(k.set_down(C, "bun"))
	assert_false(k.set_down(C, "bun"))
	assert_eq(k.store_refusal(C, "box_bun"), "One of each a stack")



func test_unstore_and_stocked_and_remove_returns_stock():
	var k := _kitchen()
	k.set_down(C, "bun")
	k.set_down(C, "onion")
	k.set_down(W, "patty")
	var all := k.stocked()
	all.sort()
	assert_eq(all, ["bun", "onion", "patty"])
	assert_true(k.unstore(C, "onion"))
	assert_false(k.unstore(C, "onion"))
	var off := k.remove(C, "base")
	assert_eq(off.stock, ["bun"])
	assert_eq(k.stocked(), ["patty"])



func test_best_quality_reads_tools_on_counters():
	var k := _kitchen()
	assert_eq(k.best_quality("chop"), 0.0)
	k.place(C, "counter")
	k.place(C, "slicer")
	k.place(W, "counter")
	k.place(W, "board")
	assert_eq(k.best_quality("slice"), Kitchen.SPECIALIST)
	assert_eq(k.best_quality("chop"), Kitchen.BASE)



# ---------- Counters and tops (8.2) ----------

func test_a_counter_cannot_go_on_a_counter():
	var k := _kitchen()
	k.place(C, "counter")
	assert_false(k.can_place(C, "counter"))
	assert_eq(k.place(C, "counter"), "")
	assert_eq(k.get_piece(C, "base"), "counter")
	assert_eq(k.slots(C), 2)



func test_catalog_pieces_map_to_tops_and_counters():
	for id in ["stove", "fryer", "pot", "board", "slicer", "fountain", "wine_barrel"]:
		assert_true(Kitchen.is_top(id), id + " is a top")
		assert_true(Catalog.ITEMS.has(id), id + " is sold")
	assert_eq(Kitchen.node_of("fountain"), "fountain")
	assert_eq(Kitchen.node_of("wine_barrel"), "wine_barrel")
	assert_eq(Kitchen.node_of("box_bun"), "", "a box of stock is not a kitchen piece")
	assert_false(Kitchen.is_top("counter"))
	assert_true(Kitchen.is_counter("counter"))
	assert_false(Kitchen.is_counter("sink"))



func test_set_cell_keeps_stock_and_clears():
	var k := _kitchen()
	k.set_cell(C, "counter", "stove")
	k.store(C, "box_cleaner")
	k.set_cell(C, "counter")
	assert_eq(k.get_piece(C, "top"), "")
	assert_eq(k.stock(C), ["box_cleaner"])
	k.set_cell(C, "")
	assert_false(k.cells.has(C))


func test_a_hob_does_every_heat_job_at_base():
	for job in ["grill", "fry", "boil"]:
		assert_eq(Kitchen.quality("stove", job), Kitchen.BASE)
	assert_eq(Kitchen.quality("range", "fry"), Kitchen.BASE + Kitchen.EFFICIENT_STEP)
	assert_eq(Kitchen.NODES.stove.name, "Hob")


func test_specialists_do_only_their_one_job():
	assert_eq(Kitchen.jobs_of("char_grill"), {"grill": Kitchen.SPECIALIST})
	assert_eq(Kitchen.jobs_of("fryer"), {"fry": Kitchen.SPECIALIST})
	assert_eq(Kitchen.jobs_of("pot"), {"boil": Kitchen.SPECIALIST})


func test_fit_of_is_empty_for_a_piece_with_no_node():
	assert_eq(Kitchen.fit_of(""), "")
	assert_eq(Kitchen.fit_of("not_a_node"), "")
	assert_eq(Kitchen.fit_of("board"), "top")
