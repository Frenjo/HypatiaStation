/*
 * Boxes
 */
/datum/storage/box
	foldable = /obj/item/stack/sheet/cardboard	//BubbleWrap

/datum/storage/box/monkey_cubes
	can_hold = list(/obj/item/reagent_holder/food/snacks/monkeycube)

/datum/storage/box/snap_pops
	storage_slots = 8
	can_hold = list(/obj/item/toy/snappop)

/datum/storage/box/matches
	storage_slots = 10
	can_hold = list(/obj/item/match)

/datum/storage/box/lights
	storage_slots = 21
	can_hold = list(/obj/item/light/tube, /obj/item/light/bulb)
	max_combined_w_class = 42	//holds 21 items of w_class 2
	use_to_pickup = 1 // for picking up broken bulbs, not that most people will try

/datum/storage/box/circuits
	storage_slots = 5
	can_hold = list(/obj/item/circuitboard, /obj/item/module)

/datum/storage/box/excavation
	can_hold = list(
		/obj/item/pickaxe/brush,
		/obj/item/pickaxe/one_pick,
		/obj/item/pickaxe/two_pick,
		/obj/item/pickaxe/three_pick,
		/obj/item/pickaxe/four_pick,
		/obj/item/pickaxe/five_pick,
		/obj/item/pickaxe/six_pick
	)
	max_combined_w_class = 17
	max_w_class = WEIGHT_CLASS_BULKY
	use_to_pickup = 1 // for picking up broken bulbs, not that most people will try