// II. The fermenter is intended to be loaded with food items and returns medium-strength alcohol items, sucha s wine and beer.
/obj/machinery/distillery/fermenter
	name = "fermenter"
	desc = "It is a machine that ferments produce into alcoholic drinks."

	power_usage = alist(
		USE_POWER_IDLE = 10,
		USE_POWER_ACTIVE = 500
	)

	recipes = alist(
		/obj/item/reagent_holder/food/snacks/flour = /obj/item/reagent_holder/food/drinks/cans/beer
	)
	max_progress = FERMENTER_MAX_PROGRESS

	var/water_level = 0

/obj/machinery/distillery/fermenter/can_progress()
	if(!water_level)
		return FALSE
	water_level--
	return TRUE