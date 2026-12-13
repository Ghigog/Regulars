extends "res://test/helpers/game_case.gd"


func test_the_receipt_on_day_5_carries_a_clipping_and_day_4_does_not():
	assert_false(_start_day_with_only_the_critic(4), "no critic on day 4")
	_run_to_summary()
	assert_false(game.last_day.has("review"))
	assert_true(_start_day_with_only_the_critic(5), "the critic comes on day 5")
	_run(1.0)
	var c: Guest = game.critic_guest
	assert_not_null(c)
	assert_eq(c.idx, game.critic.critic_idx)
	assert_eq(c.party.size(), 1, "they come alone")
	game.paying.walk_out(c)
	_run_to_summary()
	assert_true(game.last_day.has("review"), "the review comes with the receipt")
	assert_lte(int(game.last_day.review.stars), Critic.WALKOUT_CAP, "a walkout caps the stars")
	assert_eq(int(game.last_day.review.ratings.speed), 1)
	assert_true(game.critic.known)



func test_the_critic_is_unmarked_until_the_first_review():
	game.ledger.day = 4
	var g: Guest = game.seating.spawn_guest(game.critic.critic_idx)
	game.day.inspect(g)
	assert_false(_card_says("Critic"), "nothing marks them before the reveal")
	game.day.inspect(null)
	game.critic.publish({"speed": 4, "clean": 4, "quality": 4, "variety": 4}, false, game.town, 5)
	game.ledger.day = 6
	game.day.inspect(g)
	assert_true(_card_says("Critic"), "marked after the reveal")
	game.hud.screens_ui.show_town()
	game.hud.receipt_ui.show_review()   # the last clipping can be read again from the town book



func test_closing_early_before_the_critic_comes_puts_them_off_a_day():
	game.ledger.day = 5
	game.day.start_day()
	game.day.close_early()   # before any step: the critic is still in the arrivals
	assert_false(game.critic.visits_on(5))
	assert_true(game.critic.visits_on(6), "they come tomorrow instead")



func test_the_critic_orders_even_when_nothing_suits_them():
	var p: Dictionary = game.town.people[game.critic.critic_idx]
	p.dislikes = ["patty"]
	_start_day_with_only_the_critic(5)
	_run(1.0)
	var c: Guest = game.critic_guest
	assert_not_null(c)
	assert_false(c.planned.main.is_empty(), "never turned away by the menu")
	assert_ne(c.state, "browse")



func test_a_counters_card_lists_chemicals_and_a_blocks_card_lists_food():
	_to_build()
	var c := _plain_counter()
	assert_ne(c, game.NO_CELL, "the start has a bare counter")
	assert_true(game.card.open_storage(c))
	assert_true(game.card.storing())
	assert_eq(game.hud._category, "Ingredients", "its contents come first")
	assert_eq(game.hud.shop_tabs(), ["Ingredients"], "a counter has no upgrades")
	var acts: int = game.card.card_actions().size()
	assert_gt(acts, 0, "the card's Move, Turn and Sell come before the boxes")
	var items: Array[Dictionary] = game.session.shop_items("", "Ingredients").slice(acts)
	assert_true(items.all(func(bp: Dictionary) -> bool: return Treatments.is_box(bp.id)), "only chemicals go in a counter")
	game.session.close_shop()
	var b := Vector2i(3, 5)
	game.menu_stock.stock_box("bun", b)
	assert_true(game.card.open_storage(b))
	acts = game.card.card_actions().size()
	items = game.session.shop_items("", "Ingredients").slice(acts)
	assert_true(items[0].get("stored", false), "what is stored is listed first")
	assert_true(items.slice(1).all(func(bp: Dictionary) -> bool: return Kitchen.is_food(bp.id)), "then the food that may stack on it")
	assert_true(game.placing.buy({"id": "box_lettuce", "tier": 1}))
	assert_eq(game.kitchen.stock(b), ["box_bun", "box_lettuce"], "stacked straight on, the card still open")
	assert_true(game.card.storing())
	assert_true(game.placing.buy({"id": "box_lettuce", "tier": 1, "stored": true}))
	assert_true(game.placing.buy({"id": "box_bun", "tier": 1, "stored": true}))
	assert_false(game.stations.has(b), "the last box out takes the block with it")
	assert_false(game.card.storing(), "and its card shuts")



func test_the_shop_sells_roots_only():
	_to_build()
	var items: Array[Dictionary] = game.session.shop_items("", "Furniture") + game.session.shop_items("", "Tools")
	var ids: Array = items.map(func(bp: Dictionary) -> String: return str(bp.get("base", bp.id)))
	assert_does_not_have(ids, "fridge", "fridges are gone")
	assert_does_not_have(ids, "range", "a range is the hob upgraded")
	assert_has(ids, "stove", "the hob is sold on its own")
	assert_has(ids, "counter")
	assert_eq(items.filter(func(bp: Dictionary) -> bool: return bp.has("tree")).size(), 0, "no tree steps")



func test_a_counter_has_no_upgrades_on_its_card():
	_to_build()
	game.ledger.money = 999
	var c := _plain_counter()
	game.card.open_storage(c)
	assert_eq(game.card.storage_tree(), "", "nothing grows from a counter")
	assert_false(game.upgrades.buy_upgrade("stove"))
	assert_eq(game.stations[c].type, "counter")
	assert_eq(game.ledger.money, 999)
	game.session.close_shop()



func test_a_stove_set_on_a_counter_opens_its_tree_and_upgrades_where_it_stands():
	_to_build()
	game.ledger.money = 300
	var c := _plain_counter()
	game.world.add_station("stove", c)
	game.kitchen.store(c, "box_cleaner")
	assert_true(game.card.open_storage(c), "a stove keeps its counter's storage card")
	assert_eq(game.card.storage_tree(), "stove", "with the stove's tree on it")
	game.card.storage_upgrades()
	assert_true(game.upgrades.buy_upgrade("fryer"))
	var st: Station = game.stations[c]
	assert_eq(st.type, "fryer", "made a fryer where it stands")
	assert_eq(st.base, "counter")
	assert_true(game.kitchen.stock(c).has("box_cleaner"), "what is kept below stays")
	assert_eq(game.ledger.money, 300 - Upgrades.step_price("fryer"))
	game.session.close_shop()
	assert_true(game.player.hand.is_empty())
	assert_eq(game.stations[c], st)



func test_the_shop_and_the_strip_leave_out_what_is_above_the_level():
	_to_build()
	assert_eq(game.ledger.level(), 1)
	var locked: Array = game.session.shop_items("", "").filter(func(bp: Dictionary) -> bool:
		return Catalog.ITEMS.has(bp.id) and Catalog.bp_level(bp) > 1 and not game.placing.missing(bp.id))
	assert_eq(locked, [], "nothing out of reach is listed")
	var c := Vector2i(3, 4)
	game.world.add_station("counter", c)
	assert_true(game.placing.pick_up(Grid.center(c), game.player, true))
	for ch: Dictionary in game.upgrades.strip_choices():
		if ch.kind == "up":
			assert_lte(Upgrades.level(ch.key), 1, ch.key)



func _crate_tops(st: Station) -> float:
	var top := -INF
	for cr: Node3D in st.get_node("crates").get_children():
		for mi in cr.find_children("*", "MeshInstance3D", true, false):
			top = maxf(top, (mi as MeshInstance3D).global_transform.origin.y + (mi as MeshInstance3D).get_aabb().size.y * 0.5 * cr.scale.y)
	return top


func test_chemicals_sit_inside_a_doorless_counter():
	_to_build()
	var c := _plain_counter()
	var st: Station = game.stations[c]
	var doors_before := st._vis.get_child_count()
	game.placing._store_box(c, "box_cleaner")
	assert_true(st.stocks_inside())
	assert_not_null(st.get_node_or_null("crates"), "the box stands inside the counter")
	assert_null(st.get_node_or_null("box_tags"))
	assert_lt(st.get_node("crates").get_child(0).position.y, 0.5, "below the worktop")
	assert_lt(_crate_tops(st), 0.9 + st.global_position.y, "nothing pokes above the worktop")
	assert_ne(st._vis.get_child_count(), doors_before, "the doors are off while it holds stock")
	st.set_item("raw_patty")
	assert_gt(st._item_node.position.y, st.get_node("crates").get_child(0).position.y + 0.5, "an item sits above every box")
	game.kitchen.unstore(c, "box_cleaner")
	game.world._show_boxes(c)
	assert_eq(st._vis.get_child_count(), doors_before, "the doors are back once it is empty")



func test_a_day_ending_on_a_new_level_says_what_is_new_in_the_shop():
	var l := Ledger.new()
	assert_eq(int(l.end_day().get("level", 0)), 1)
	l.xp = Ledger.XP_PER_LEVEL
	var rec := l.end_day()
	assert_eq(int(rec.level), 2)
	assert_eq(int(rec.level_was), 1)
	var fresh := Catalog.unlocked_at(2, "diner").map(func(bp: Dictionary) -> String: return str(bp.id))
	assert_true(fresh.has("bin"), "the bin opens at level 2")
	assert_false(fresh.has("table"), "tables and chairs are there from level 1")
	assert_false(fresh.has("sink"), "the sink waits for level 3")



func test_a_piece_sold_the_night_it_was_bought_comes_back_at_full_price():
	_to_build()
	game.ledger.money = 200
	assert_true(game.placing.pick_catalog("counter"))
	assert_true(game.placing.place(Vector3i(3, 4, 0)))
	game.placing.cancel_hand()
	assert_eq(game.ledger.money, 185)
	assert_true(game.placing.pick_up(Grid.center(Vector2i(3, 4))))
	assert_eq(game.placing.sell_value(), 15, "a same-night return")
	assert_true(game.placing.sell_hand())
	assert_eq(game.ledger.money, 200)



func test_an_older_piece_sells_for_half_and_tonights_upgrade_comes_back_whole():
	_to_build()
	game.ledger.money = 200
	game.world.add_station("counter", Vector2i(3, 4))
	assert_true(game.placing.pick_catalog("board"))
	assert_true(game.placing.place(Vector3i(3, 4, 0)))
	game.placing.cancel_hand()
	game.ledger.day += 1   # a night later: last night's board is second-hand now
	var c := Vector2i(3, 4)
	game.card.open_storage(c)
	game.card.storage_upgrades()
	assert_true(game.upgrades.buy_upgrade("sharp_knife"))
	game.session.close_shop()
	assert_true(game.placing.pick_up(Grid.center(c)))
	assert_eq(game.placing.sell_value(), Kitchen.price_of("board") / 2 + Upgrades.step_price("sharp_knife"),
		"half for the board, all of tonight's step")
