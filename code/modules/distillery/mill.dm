// I. The mill is intended to be loaded with produce and returns ground up items. For example: Wheat should become flour and grapes should become raisins.
/obj/machinery/distillery/mill
	name = "mill"
	desc = "It is a machine that grinds produce."

	power_usage = alist(
		USE_POWER_IDLE = 10,
		USE_POWER_ACTIVE = 1000
	)

	recipes = alist(
		/obj/item/reagent_holder/food/snacks/grown/wheat = /obj/item/reagent_holder/food/snacks/flour, // Wheat becomes flour.
		/obj/item/reagent_holder/food/snacks/flour = /obj/item/reagent_holder/food/snacks/flour // Flour is still flour.
	)
	max_progress = MILL_MAX_PROGRESS