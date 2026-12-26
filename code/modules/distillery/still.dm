// III. The still is a machine that is loaded with food items and returns hard liquor, such as vodka.
/obj/machinery/distillery/still
	name = "still"
	desc = "It is a machine that produces hard liquor from alcoholic drinks."

	recipes = alist(
		/obj/item/reagent_holder/food/drinks/cans/beer = /obj/item/reagent_holder/food/drinks/bottle/vodka
	)
	max_progress = STILL_MAX_PROGRESS